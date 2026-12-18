#!/usr/bin/env python3
"""Tests of the decision rule of scripts/lean_mem_throttle.py (no processes are touched)."""
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lean_mem_throttle import decide, LOW_MB, HIGH_MB, CRIT_MB, SWAP_CRIT_MB  # noqa: E402

R, S = False, True


def procs(*states):
    """Processes 1, 2, ... from oldest to youngest."""
    return [(pid, 100 * pid, s) for pid, s in enumerate(states, 1)]


class Decide(unittest.TestCase):
    def test_plenty_of_memory_touches_nothing(self):
        self.assertEqual(decide(HIGH_MB + 1, 9000, procs(R, R, R, R)), ([], []))

    def test_low_memory_pauses_the_youngest(self):
        self.assertEqual(decide(LOW_MB - 1, 9000, procs(R, R, R, R)), ([3, 4], []))

    def test_low_memory_with_two_changes_nothing(self):
        self.assertEqual(decide(100, 9000, procs(R, R)), ([], []))

    def test_critical_keeps_one(self):
        self.assertEqual(decide(CRIT_MB - 1, SWAP_CRIT_MB - 1, procs(R, R, S, S)), ([2], []))

    def test_low_memory_but_swap_left_keeps_two(self):
        self.assertEqual(decide(CRIT_MB - 1, SWAP_CRIT_MB + 1, procs(R, R, S, S)), ([], []))

    def test_recovery_resumes_one_per_round_oldest_first(self):
        self.assertEqual(decide(HIGH_MB + 1, 9000, procs(R, R, S, S)), ([], [3]))
        self.assertEqual(decide(HIGH_MB + 1, 9000, procs(R, R, R, S)), ([], [4]))

    def test_between_thresholds_holds(self):
        mid = (LOW_MB + HIGH_MB) // 2
        self.assertEqual(decide(mid, 9000, procs(R, R, S, S)), ([], []))
        self.assertEqual(decide(mid, 9000, procs(R, R, R, R)), ([], []))

    def test_floor_runs_when_the_old_ones_finished(self):
        # the two old processes ended: the paused ones must run even though memory is still low
        self.assertEqual(decide(LOW_MB - 1, 9000, procs(S, S)), ([], [1, 2]))
        self.assertEqual(decide(LOW_MB - 1, 9000, procs(R, S, S)), ([], [2]))

    def test_a_new_process_never_displaces_a_paused_one(self):
        # 1 runs, 2 is paused, 3 is new and running: 2 resumes and 3 pauses
        self.assertEqual(decide(LOW_MB - 1, 9000, procs(R, S, R)), ([3], [2]))

    def test_critical_with_only_paused_resumes_one(self):
        self.assertEqual(decide(0, 0, procs(S, S, S)), ([], [1]))

    def test_no_processes(self):
        self.assertEqual(decide(0, 0, []), ([], []))

    def test_someone_always_runs(self):
        for avail in (0, CRIT_MB, LOW_MB, HIGH_MB, 16000):
            for swap in (0, SWAP_CRIT_MB, 30000):
                for states in ((S,), (S, S), (R, S, S, S), (S, S, S, S), (R, R, R, R)):
                    ps = procs(*states)
                    stop, cont = decide(avail, swap, ps)
                    running = {p[0] for p in ps if not p[2]} - set(stop) | set(cont)
                    self.assertTrue(running, (avail, swap, states))
                    self.assertIn(1, running, "the oldest process always runs")


if __name__ == "__main__":
    unittest.main()
