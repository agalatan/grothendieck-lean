#!/usr/bin/env python3
"""scripts/lean_mem_throttle.py: keep a hosted Lean build inside the runner's memory.

    python3 scripts/lean_mem_throttle.py &      # beside `lake build`, hosted runners only

Lake starts as many `lean` processes as LEAN_NUM_THREADS allows, whatever they need. Most modules need little, a
few need 10 GB and more, and no list of the heavy ones stays right. So this watcher reads the memory the kernel
reports and pauses the youngest `lean` processes (SIGSTOP) while it is short:

  available memory below LOW_MB      at most FLOOR (2) processes run, the oldest ones; the others are paused
  ... and swap nearly full too       at most 1 runs
  available memory above HIGH_MB     one paused process is resumed per round
  in between                         nothing changes, except that FLOOR processes always run

A paused process keeps its memory, which the kernel moves to swap without thrashing, and loses nothing: Lake waits
for it. The oldest processes are the ones kept, so every process finishes. On exit every paused process is resumed.

Never run it on a shared machine: it acts on every `lean` process of the user. Linux only (/proc).
"""
import os
import signal
import sys
import time

LOW_MB = int(os.environ.get("THROTTLE_LOW_MB", 5000))
HIGH_MB = int(os.environ.get("THROTTLE_HIGH_MB", 8000))
CRIT_MB = int(os.environ.get("THROTTLE_CRIT_MB", 1500))
SWAP_CRIT_MB = int(os.environ.get("THROTTLE_SWAP_CRIT_MB", 4000))
FLOOR = int(os.environ.get("THROTTLE_FLOOR", 2))
PERIOD = float(os.environ.get("THROTTLE_PERIOD", 5))
REPORT = float(os.environ.get("THROTTLE_REPORT", 60))
COMM = os.environ.get("THROTTLE_COMM", "lean")      # the process name to act on (tests use another)


def decide(avail_mb, swap_free_mb, procs):
    """procs: (pid, start, stopped) per lean process. Returns (pids to pause, pids to resume).

    The running set is always the oldest processes, so a paused one is resumed before any younger one runs.
    """
    order = sorted(procs, key=lambda p: (p[1], p[0]))
    running = sum(1 for p in order if not p[2])
    floor = min(FLOOR, len(order))
    if avail_mb < LOW_MB:
        target = floor
        if avail_mb < CRIT_MB and swap_free_mb < SWAP_CRIT_MB:
            target = min(1, len(order))
    elif avail_mb > HIGH_MB:
        target = min(len(order), max(running + 1, floor))
    else:
        target = max(min(running, len(order)), floor)
    stop = [p[0] for p in order[target:] if not p[2]]
    cont = [p[0] for p in order[:target] if p[2]]
    return stop, cont


def meminfo():
    out = {}
    with open("/proc/meminfo") as f:
        for line in f:
            key, value = line.split(":", 1)
            out[key] = int(value.split()[0]) // 1024
    return out["MemAvailable"], out["SwapFree"]


def lean_processes():
    """(pid, start, stopped, private MB, module) for each `lean` process of this user."""
    uid, found = os.getuid(), []
    for name in os.listdir("/proc"):
        if not name.isdigit():
            continue
        try:
            if os.stat(f"/proc/{name}").st_uid != uid:
                continue
            with open(f"/proc/{name}/stat") as f:
                stat = f.read()
            comm = stat[stat.index("(") + 1:stat.rindex(")")]
            if comm != COMM:
                continue
            fields = stat[stat.rindex(")") + 2:].split()
            anon = 0
            with open(f"/proc/{name}/status") as f:
                for line in f:
                    if line.startswith("RssAnon:"):
                        anon = int(line.split()[1]) // 1024
            with open(f"/proc/{name}/cmdline") as f:
                args = f.read().split("\0")
            module = next((a for a in reversed(args) if a.endswith(".lean")), "?")
            found.append((int(name), int(fields[19]), fields[0] in "Tt", anon, module))
        except (OSError, ValueError, IndexError):
            continue        # the process ended while we looked
    return found


def send(pids, sig):
    for pid in pids:
        try:
            os.kill(pid, sig)
        except OSError:
            pass


def main():
    def resume_all(*_):
        send([p[0] for p in lean_processes() if p[2]], signal.SIGCONT)
        sys.exit(0)
    signal.signal(signal.SIGTERM, resume_all)
    signal.signal(signal.SIGINT, resume_all)
    last = 0.0
    while True:
        avail, swap_free = meminfo()
        procs = lean_processes()
        stop, cont = decide(avail, swap_free, [p[:3] for p in procs])
        names = {p[0]: p[4] for p in procs}
        send(stop, signal.SIGSTOP)
        send(cont, signal.SIGCONT)
        for pid in stop:
            print(f"throttle: avail={avail}M swap_free={swap_free}M: paused {names[pid]}", flush=True)
        for pid in cont:
            print(f"throttle: avail={avail}M swap_free={swap_free}M: resumed {names[pid]}", flush=True)
        now = time.time()
        if procs and now - last >= REPORT:
            last = now
            parts = ", ".join(f"{p[3]}M{'(paused)' if p[2] else ''} {os.path.basename(p[4])}"
                              for p in sorted(procs, key=lambda p: -p[3]))
            print(f"throttle: avail={avail}M swap_free={swap_free}M private: {parts}", flush=True)
        time.sleep(PERIOD)


if __name__ == "__main__":
    main()
