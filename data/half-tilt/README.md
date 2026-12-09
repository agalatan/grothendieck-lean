# Inputs for the pure cubic certificate

From the repository root, `python3 -IB tools/gen_half_tilt.py` writes the Lean
modules. Run it with `--check` to compare every byte without writing. The standard
library suffices. CI runs this check through `tools/gen_root_imports.py --check`.

The [Lean proof](../../Grothe/LowerAnalytic/HalfTiltResult.lean) checks the
inequalities for the stored numbers. Only reproducibility depends on this format.

- `radial.txt` stores the 861 Row 6 intervals in order. Each line contains
  16 integers with denominator $10^{12}$. The first two give the endpoints,
  the third a density lower bound, the next eight the signed kernel boxes at
  energies 0 and 0.098, and the final five the left heights of the interpolants.
- `fits.json` contains one pair of arrays per profile in the order six, seven,
  peak. Four radial polynomials have denominator $2^{60}$. Each of the 15
  translation panels contains three angular polynomials with denominator $2^{72}$.
  Coefficients are in increasing degree. The generator bounds the transformed
  panel endpoints by integer square roots.
- `six.json`, `seven.json` and `peak.json` store the vertices and bands. The
  entries of each vertex follow [the Lean structure](../../Grothe/LowerAnalytic/HalfTiltSectorPanelData.lean).
  Its first two fields are reduced rational strings. The next three select
  the mesh and price template. Then come three plane coefficients scaled by
  $2^{36}$ and the even and odd Schur witnesses scaled by $2^{28}$.
  Each band records a fit index, endpoints and strips. Each strip gives its
  upper height and an ordered sequence of lower and upper vertex indices.
  The first strip uses the slab estimate on the lower edge.

The [research programs](../../research/conjecture-K/code/half-tilt-codex-4db8)
explain how the proposals were obtained. The commands `radial_data.py --check`
and `ode_data.py --check` independently replay the numerical estimates.
`generate_vertices.py ROW OUTPUT_DIR` searches for a candidate JSON file with
NumPy and SciPy. Set `ROW` to 0, 1 or 2 and `OPENBLAS_NUM_THREADS` to 1.
Different numerical libraries may find different feasible witnesses.
The committed rational proposals fix the exact Lean input across machines.

Agent-ID: codex-4db8, #1245.
