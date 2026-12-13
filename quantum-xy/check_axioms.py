#!/usr/bin/env python3
"""Check the axiom report of the quantum-xy package.

    lake env lean Axioms.lean | python3 check_axioms.py

Reads the output of `Axioms.lean` on standard input (or from the file given as the only argument) and exits with an
error unless all package modules were audited, there is a report for every `#print axioms` line of `Axioms.lean`, and every reported theorem depends
only on Lean's standard axioms `propext`, `Classical.choice` and `Quot.sound`. Standard library only.
"""
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
STANDARD = {"propext", "Classical.choice", "Quot.sound"}
REQUIRED = {
    "QuantumXY.discriminant",
    "QuantumXY.vertex_scalar",
    "QuantumXY.local_variance",
    "QuantumXY.vertex",
    "QuantumXY.negative_phase",
    "QuantumXY.excess_nonneg",
    "QuantumXY.edge_scalar",
    "QuantumXY.phase_floor",
    "QuantumXY.edge_cost",
    "QuantumXY.edge_loss",
    "QuantumXY.Graph.schur",
    "QuantumXY.Graph.trace_bound",
    "QuantumXY.Graph.Dual.endpoint",
    "QuantumXY.Graph.Dual.value",
    "QuantumXY.Graph.Dual.stability",
    "QuantumXY.Graph.Spin.matching",
    "QuantumXY.Graph.Spin.vertices",
    "QuantumXY.Graph.double_count",
    "QuantumXY.Graph.Spin.edges",
    "QuantumXY.Graph.Spin.approximation",
    "QuantumXY.Graph.Spin.ideal",
    "QuantumXY.Graph.better",
    "QuantumXY.Graph.Spin.finite_precision",
    "QuantumXY.Pauli.bell",
    "QuantumXY.Pauli.star_sq",
    "QuantumXY.Pauli.variance",
    "QuantumXY.Pauli.spin",
    "QuantumXY.Pauli.gram",
    "QuantumXY.AbsPhase.lower",
    "QuantumXY.Phase.upper",
    "QuantumXY.Graph.enhanced_le_paired",
    "QuantumXY.price_le",
    "QuantumXY.endpoint_cap",
    "QuantumXY.pair_cap",
    "QuantumXY.Row.first_poly",
    "QuantumXY.Row.covered",
    "QuantumXY.Row.small_product",
    "QuantumXY.Row.large_product",
    "QuantumXY.Graph.cover_le",
    "QuantumXY.Graph.signed_loss",
    "QuantumXY.signed_sum",
    "QuantumXY.abs_sum",
    "QuantumXY.signed_phase",
    "QuantumXY.absolute_phase",
    "QuantumXY.Pauli.certified_score",
    "QuantumXY.Pauli.explicit_comparison",
    "QuantumXY.Pauli.covariance",
    "QuantumXY.Refined.K_upper",
    "QuantumXY.Refined.square",
    "QuantumXY.Refined.move_center",
    "QuantumXY.Refined.vertex",
    "QuantumXY.Refined.tangent",
    "QuantumXY.Refined.edge",
    "QuantumXY.Refined.vertices",
    "QuantumXY.Refined.edges",
    "QuantumXY.Refined.comparison",
    "QuantumXY.Refined.gain_bound",
    "QuantumXY.Refined.loss_bound",
    "QuantumXY.Refined.moment_lower",
    "QuantumXY.Refined.Pairs.plan_le",
    "QuantumXY.Refined.packing",
    "QuantumXY.Refined.schmidt",
    "QuantumXY.Refined.Plan.paired_bound",
    "QuantumXY.Refined.leaf",
    "QuantumXY.Refined.box",
    "QuantumXY.Refined.Certificate.error",
    "QuantumXY.Refined.finite",
    "QuantumXY.Pauli.covariance_comparison",
    "QuantumXY.Pauli.approximation",
    "QuantumXY.Graph.compress",
    "QuantumXY.Graph.exists_max",
    "QuantumXY.Graph.optimal_psd",
    "QuantumXY.Graph.psd_constraints",
    "QuantumXY.Graph.psd_dual",
    "QuantumXY.Graph.exists_dual",
    "QuantumXY.Graph.exists_primal",
    "QuantumXY.Graph.Spin.primal_score",
    "QuantumXY.Qubit.operators",
    "QuantumXY.Pauli.primal_score",
    "QuantumXY.Qubit.expectation",
    "QuantumXY.Qubit.simultaneous",
    "QuantumXY.Matching.maximum",
    "QuantumXY.Matching.profit_eq",
    "QuantumXY.Matching.pack",
    "QuantumXY.Matching.lower",
    "QuantumXY.Matching.deterministic",
    "QuantumXY.Pauli.sing_energy",
    "QuantumXY.Pauli.sing_overlap",
    "QuantumXY.Pauli.sing_cross",
    "QuantumXY.Pauli.weighted_singlet",
    "QuantumXY.Pauli.spectral",
    "QuantumXY.Qubit.paired_bound",
    "QuantumXY.Pauli.spectral_profit",
    "QuantumXY.Pauli.covariance_primal",
    "QuantumXY.Qubit.Shape.reduce",
    "QuantumXY.Qubit.Shape.norm_amp",
    "QuantumXY.Qubit.Shape.flip_sum",
    "QuantumXY.Qubit.pair_bits",
    "QuantumXY.Qubit.Shape.state_unit",
    "QuantumXY.Qubit.Shape.pair_expectation",
    "QuantumXY.Qubit.Shape.external",
    "QuantumXY.Qubit.Shape.internal",
    "QuantumXY.Qubit.partial_energy",
    "QuantumXY.Qubit.bell_unit",
    "QuantumXY.Qubit.bell_energy",
    "QuantumXY.Qubit.average_eq",
    "QuantumXY.Qubit.average_lower",
    "QuantumXY.Qubit.bell_expectation",
    "QuantumXY.Qubit.paired_unit",
    "QuantumXY.Qubit.partial_expectation",
    "QuantumXY.Qubit.sampled",
    "QuantumXY.Qubit.average_integrable",
    "QuantumXY.Qubit.rounded_unit",
    "QuantumXY.Qubit.rounded_integrable",
    "QuantumXY.Qubit.gaussian_expectation",
    "QuantumXY.Qubit.gaussian_bound",
    "QuantumXY.Qubit.guarantee",
    "QuantumXY.Qubit.block_state",
    "QuantumXY.Gaussian.charFunDual_gaussC",
    "QuantumXY.Gaussian.integral_gaussC_polar",
    "QuantumXY.Gaussian.integral_norm_odd_pow",
    "QuantumXY.Gaussian.integral_normSq_pow_eq",
    "QuantumXY.Gaussian.circle_eq",
    "QuantumXY.Gaussian.translate",
    "QuantumXY.Gaussian.dilate",
    "QuantumXY.Gaussian.integrable_kernel",
    "QuantumXY.Gaussian.tilt",
    "QuantumXY.Gaussian.expansion",
    "QuantumXY.Gaussian.radial_pair",
    "QuantumXY.Gaussian.raw_even",
    "QuantumXY.Gaussian.raw_odd",
    "QuantumXY.Gaussian.signed_interior",
    "QuantumXY.Gaussian.absolute_interior",
    "QuantumXY.Gaussian.signed_eq",
    "QuantumXY.Gaussian.absolute_eq",
    "QuantumXY.Gaussian.pair_law",
    "QuantumXY.Gaussian.project_map",
    "QuantumXY.Gaussian.signed_draw",
    "QuantumXY.Gaussian.absolute_draw",
    "QuantumXY.Gaussian.moments",
    "QuantumXY.Weights.normalize",
    "QuantumXY.Weights.budget",
    "QuantumXY.Weights.prepare",
    "QuantumXY.Weights.zero_energy",
    "QuantumXY.Weights.energy_sum",
    "QuantumXY.Weights.padding_error",
    "QuantumXY.Weights.planar_sum",
    "QuantumXY.Weights.integrable",
    "QuantumXY.Weights.guarantee",
    "QuantumXY.Matching.optimal",
    "QuantumXY.Qubit.for_matchings",
}


def parse(text):
    """Map each reported theorem to the set of its axioms."""
    flat = " ".join(text.split())
    reports = {}
    for name, body in re.findall(r"'([^']+)' depends on axioms: \[([^\]]*)\]", flat):
        reports[name] = {a.strip() for a in body.split(",") if a.strip()}
    for name in re.findall(r"'([^']+)' does not depend on any axioms", flat):
        reports[name] = set()
    return reports


def main():
    if len(sys.argv) > 2:
        sys.exit(__doc__)
    text = pathlib.Path(sys.argv[1]).read_text() if len(sys.argv) == 2 else sys.stdin.read()
    reports = parse(text)
    requested = re.findall(r"^#print axioms (\S+)", (HERE / "Axioms.lean").read_text(), re.M)
    errors = []
    expected_modules = {"QuantumXY"} | {
        ".".join(path.relative_to(HERE).with_suffix("").parts)
        for path in (HERE / "QuantumXY").rglob("*.lean")
    }
    modules = dict(re.findall(r"Audited module (\S+) declarations (\d+)", text))
    for module in sorted(expected_modules - modules.keys()):
        errors.append(f"no full declaration audit for {module}")
    for module in sorted(modules.keys() - expected_modules):
        errors.append(f"unexpected module {module}")
    if re.search(r"(?:^|\s)error:", text, re.MULTILINE):
        errors.append("Lean emitted an error")
    for name in sorted(REQUIRED.difference(requested)):
        errors.append(f"Axioms.lean omits required theorem {name}")
    for name in requested:
        if name not in reports:
            errors.append(f"no axiom report for {name}")
    for name in reports:
        if name not in requested:
            errors.append(f"report for {name}, which Axioms.lean does not request")
    for name, axioms in sorted(reports.items()):
        extra = sorted(axioms - STANDARD)
        if extra:
            errors.append(f"{name} depends on axioms outside propext, Classical.choice, Quot.sound: {', '.join(extra)}")
    for name in requested:
        if name in reports:
            print(f"{name}: {', '.join(sorted(reports[name])) or 'no axioms'}")
    if errors:
        print("\n".join(errors), file=sys.stderr)
        sys.exit(1)
    print(f"OK: {len(requested)} named theorems, {sum(map(int, modules.values()))} declarations in {len(modules)} modules, standard axioms only")


if __name__ == "__main__":
    main()
