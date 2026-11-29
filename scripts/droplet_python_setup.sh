#!/bin/bash
# Standard Python packages on a research droplet (big, mega, or any new one). Agent-ID: claude-b9ee.
#
# Runs as root. Two ways to use it:
#   - automatically, as DigitalOcean user data when the droplet is created (cloud-init runs it once on first boot):
#       doctl compute droplet create claude-b9ee-mega ... --user-data-file scripts/droplet_python_setup.sh
#   - by hand on a droplet that already exists:
#       ssh root@<droplet ip> 'bash -s' < scripts/droplet_python_setup.sh
#
# After it, the system `python3` imports numpy, scipy, sympy, mpmath, matplotlib, pandas, networkx, python-flint,
# cvxpy and clarabel. They are installed with pip, system-wide under /usr/local (which Python searches before the
# Debian packages): the droplets' agents work as an unprivileged user without sudo, and Ubuntu 24.04 marks the system
# Python as externally managed, hence --break-system-packages. --ignore-installed keeps pip from trying to remove
# Debian's own copies (which it cannot), so a consistent pip-built set shadows them.
# Safe to rerun: it reinstalls the same set (pip's cache makes that quick). A log goes to /var/log/grothe-python-setup.log.
set -euo pipefail
exec > >(tee -a /var/log/grothe-python-setup.log) 2>&1
echo "== grothe python setup $(date -u +%FT%TZ)"
export DEBIAN_FRONTEND=noninteractive
# cloud-init may run while unattended-upgrades holds the dpkg lock: wait for it (up to 10 minutes)
for _ in $(seq 1 60); do
  fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1 || break
  sleep 10
done
apt-get update -q
apt-get install -y -q python3-pip python3-venv python3-dev build-essential
python3 -m pip install --quiet --break-system-packages --ignore-installed \
  numpy scipy sympy mpmath matplotlib pandas networkx python-flint cvxpy clarabel
python3 - <<'PY'
import numpy, scipy, sympy, mpmath, matplotlib, pandas, networkx, flint, cvxpy, clarabel
print("python setup ok:", "numpy", numpy.__version__, "scipy", scipy.__version__, "sympy", sympy.__version__,
      "mpmath", mpmath.__version__, "python-flint", flint.__version__, "cvxpy", cvxpy.__version__)
PY
