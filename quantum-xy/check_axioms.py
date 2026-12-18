#!/usr/bin/env python3
"""Check the axiom report of the quantum-xy package.

    lake env lean Axioms.lean | python3 check_axioms.py

Reads the output of `Axioms.lean` on standard input (or from the file given as the only argument) and exits with an
error unless all package modules were audited, the manuscript refers to required reports,
there is a report for every `#print axioms` line of `Axioms.lean`, and every reported theorem depends
only on Lean's standard axioms `propext`, `Classical.choice` and `Quot.sound`. Standard library only.
"""
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
# In the arXiv bundle Lean lives in anc/ and the manuscript one level up.
PAPER = (HERE.parent if HERE.name == "anc" else HERE) / "main.tex"
STANDARD = {"propext", "Classical.choice", "Quot.sound"}
REQUIRED = {
    "QuantumXY.discriminant",
    "QuantumXY.vertex_scalar",
    "QuantumXY.local_variance",
    "QuantumXY.vertex",
    "QuantumXY.negative_phase",
    "QuantumXY.excess_nonneg",
    "QuantumXY.Refined.excess_nonneg",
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
    "QuantumXY.Graph.Spin.matching_abs",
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
    "QuantumXY.Matching.net_eq",
    "QuantumXY.Matching.chosen_symm",
    "QuantumXY.Matching.pairBoost_bounds",
    "QuantumXY.price_le",
    "QuantumXY.endpoint_cap",
    "QuantumXY.pair_cap",
    "QuantumXY.Row.first_poly",
    "QuantumXY.Row.covered",
    "QuantumXY.price_roof",
    "QuantumXY.Row.price_square",
    "QuantumXY.Row.price_product",
    "QuantumXY.pay_pivot",
    "QuantumXY.pay_between",
    "QuantumXY.Matching.outerLoss_bounds",
    "QuantumXY.Matching.signed_loss",
    "QuantumXY.signed_sum",
    "QuantumXY.abs_sum",
    "QuantumXY.signed_phase",
    "QuantumXY.absolute_phase",
    "QuantumXY.Pauli.certified_score",
    "QuantumXY.Pauli.star_overlap",
    "QuantumXY.Pauli.projected_reverse",
    "QuantumXY.Pauli.recentered_sq",
    "QuantumXY.Pauli.triplet",
    "QuantumXY.Refined.credit_eq",
    "QuantumXY.Refined.singlet_mass",
    "QuantumXY.Refined.tilted_pack",
    "QuantumXY.Refined.small_row_score",
    "QuantumXY.Refined.Cert.tiltLo_le",
    "QuantumXY.Pauli.cut_pack",
    "QuantumXY.Refined.Cert.tilt_row_lower",
    "QuantumXY.Refined.Cert.gain_le_score",
    "QuantumXY.Refined.Cert.pot_bounds",
    "QuantumXY.Refined.Cert.Fits.project",
    "QuantumXY.Refined.Cert.triplet_sound",
    "QuantumXY.Refined.triplet_gain_bound",
    "QuantumXY.Refined.uniform",
    "QuantumXY.Refined.global_gain",
    "QuantumXY.Refined.score_nonneg",
    "QuantumXY.Refined.curve_le",
    "QuantumXY.Refined.lossK_bounds",
    "QuantumXY.Refined.boostK_bounds",
    "QuantumXY.Refined.bid_le",
    "QuantumXY.Pauli.singlet_profit",
    "QuantumXY.Refined.Cert.star_bounds",
    "QuantumXY.Refined.Cert.phase_bounds",
    "QuantumXY.Refined.Cert.leaf_sound",
    "QuantumXY.Refined.Cert.worked_leaf",
    "QuantumXY.Refined.Cert.Cover.valid",
    "QuantumXY.Refined.Cert.ordered",
    "QuantumXY.Refined.Cert.full_cover",
    "QuantumXY.Refined.Clears.symm",
    "QuantumXY.Matching.pairLoss_bounds",
    "QuantumXY.Matching.net_nonneg",
    "QuantumXY.Matching.firstBest_eq",
    "QuantumXY.Rational.offer_eq",
    "QuantumXY.Refined.credit_nonneg",
    "QuantumXY.Refined.Cert.debt_bound",
    "QuantumXY.Refined.Cert.Fits.bonus_le",
    "QuantumXY.Refined.Cert.Fits.capBonus_le",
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
    "QuantumXY.Matching.lower",
    "QuantumXY.Pauli.sing_energy",
    "QuantumXY.Pauli.sing_overlap",
    "QuantumXY.Pauli.sing_cross",
    "QuantumXY.Pauli.weighted_singlet",
    "QuantumXY.Pauli.spectral",
    "QuantumXY.Qubit.paired_bound",
    "QuantumXY.Pauli.spectral_profit",
    "QuantumXY.Qubit.Shape.reduce",
    "QuantumXY.Qubit.Shape.norm_amp",
    "QuantumXY.Qubit.Shape.flip_sum",
    "QuantumXY.Qubit.pair_bits",
    "QuantumXY.Qubit.Shape.state_unit",
    "QuantumXY.Qubit.Shape.pair_expectation",
    "QuantumXY.Qubit.Shape.external",
    "QuantumXY.Qubit.Shape.external_sites",
    "QuantumXY.Refined.mixRate_bounds",
    "QuantumXY.Refined.tentGain_lipschitz",
    "QuantumXY.Refined.tentGain_bounds",
    "QuantumXY.Gaussian.paired_int",
    "QuantumXY.Gaussian.wedge_lower",
    "QuantumXY.Refined.windows",
    "QuantumXY.Refined.wedges_le",
    "QuantumXY.Refined.area",
    "QuantumXY.Gaussian.tent_draw",
    "QuantumXY.Refined.Cert.bonus_bound",
    "QuantumXY.Qubit.Enhanced.choose_gain",
    "QuantumXY.Qubit.Enhanced.chooseRat_eq",
    "QuantumXY.Qubit.Enhanced.pair_unit",
    "QuantumXY.Qubit.Enhanced.pair_left",
    "QuantumXY.Qubit.Enhanced.pair_right",
    "QuantumXY.Qubit.Enhanced.pair_inner",
    "QuantumXY.Qubit.sum_blocks",
    "QuantumXY.Qubit.Tensor.unit",
    "QuantumXY.Qubit.Tensor.pair_transition",
    "QuantumXY.Qubit.Tensor.contract",
    "QuantumXY.Qubit.enhanced_blocks",
    "QuantumXY.Qubit.enhanced_unit",
    "QuantumXY.Qubit.enhanced_external",
    "QuantumXY.Qubit.enhanced_internal",
    "QuantumXY.Qubit.paired_blocks",
    "QuantumXY.Qubit.retained_bounds",
    "QuantumXY.Qubit.Shape.internal",
    "QuantumXY.Qubit.paired_energy",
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
    "QuantumXY.Refined.score_transfer",
    "QuantumXY.Qubit.for_matchings",
    "QuantumXY.Weights.edge_bound",
    "QuantumXY.Grid.quantize_error",
    "QuantumXY.Gaussian.phase_dist",
    "QuantumXY.Gaussian.phase_stability",
    "QuantumXY.Gaussian.inverse_mean",
    "QuantumXY.Gaussian.inverse_projection",
    "QuantumXY.Grid.cost_mean",
    "QuantumXY.Grid.project_error",
    "QuantumXY.Grid.size_bound",
    "QuantumXY.Grid.penalty_le",
    "QuantumXY.Grid.direction_error",
    "QuantumXY.Grid.cosine_diff",
    "QuantumXY.Grid.grid_mean",
    "QuantumXY.Dyadic.fair_mass",
    "QuantumXY.Dyadic.word_bounds",
    "QuantumXY.Dyadic.covers_exist",
    "QuantumXY.Dyadic.enough",
    "QuantumXY.Dyadic.from_counts",
    "QuantumXY.Dyadic.table",
    "QuantumXY.Dyadic.atom",
    "QuantumXY.Dyadic.dominate",
    "QuantumXY.Dyadic.compare",
    "QuantumXY.Dyadic.change_law",
    "QuantumXY.Grid.mem_slice",
    "QuantumXY.Grid.cell_mass",
    "QuantumXY.Grid.ticket_error",
    "QuantumXY.Grid.book_size",
    "QuantumXY.Grid.exists_book",
    "QuantumXY.Grid.grid_compare",
    "QuantumXY.Grid.moments",
    "QuantumXY.Dyadic.mix24",
    "QuantumXY.Qubit.run_unit",
    "QuantumXY.Qubit.split_run",
    "QuantumXY.Qubit.finite_bound",
    "QuantumXY.Weights.finite_for",
    "QuantumXY.Weights.finite_guarantee",
    "QuantumXY.Weights.finite_average",
    "QuantumXY.Weights.one_block_state",
    "QuantumXY.Weights.error_budget",
    "QuantumXY.Weights.benchmarks",
    "QuantumXY.Chord.unit",
    "QuantumXY.Chord.repair",
    "QuantumXY.Chord.stable",
    "QuantumXY.Chord.decode_eq",
    "QuantumXY.Chord.decode_unit",
    "QuantumXY.Chord.error",
    "QuantumXY.Chord.near_exists",
    "QuantumXY.Chord.primal",
    "QuantumXY.Chord.finite_primal",
    "QuantumXY.Grid.random_bits",
    "QuantumXY.Dyadic.any_assignment",
    "QuantumXY.Dyadic.covers_of_estimate",
    "QuantumXY.Chord.near_of_estimate",
    "QuantumXY.Pauli.xy_eq",
    "QuantumXY.Pauli.pair_inner",
    "QuantumXY.Pauli.star_expectation",
    "QuantumXY.base_pos",
    "QuantumXY.Chord.length",
    "QuantumXY.Graph.row_le",
    "QuantumXY.Rational.pad_eq",
    "QuantumXY.Rational.transition_eq",
    "QuantumXY.Rational.angle_eq",
    "QuantumXY.Rational.score_eq",
    "QuantumXY.Rational.chosen_eq",
    "QuantumXY.Rational.objective_eq",
    "QuantumXY.Rational.optimal",
    "QuantumXY.Weights.from_estimates",
    "QuantumXY.Weights.half_scale",
    "QuantumXY.Weights.zero_output",
    "QuantumXY.Qubit.split_prod",
    "QuantumXY.Qubit.local_one_sq",
    "QuantumXY.Qubit.local_two_sq",
    "QuantumXY.Qubit.local_prod",
    "QuantumXY.Qubit.Shape.blocks",
    "QuantumXY.Qubit.zero_blocks",
    "QuantumXY.Qubit.run_product",
    "QuantumXY.Chord.factor_error",
    "QuantumXY.Chord.repair_factor",
    "QuantumXY.Elliptope.gram",
    "QuantumXY.Elliptope.realize",
    "QuantumXY.Elliptope.outer",
    "QuantumXY.Elliptope.inner_ball",
    "QuantumXY.Elliptope.exists_solution",
    "QuantumXY.Elliptope.close_row",
    "QuantumXY.Elliptope.accurate_of_entries",
    "QuantumXY.Elliptope.accurate_of_pivots",
    "QuantumXY.Elliptope.exists_accurate",
    "QuantumXY.Elliptope.approx",
    "QuantumXY.Elliptope.feasible_rows",
    "QuantumXY.Weights.from_matrix",
}


def unique(rows, kind):
    """Fail closed if a second record would overwrite an earlier one."""
    result = {}
    for name, value in rows:
        if name in result:
            raise ValueError(f"duplicate {kind} for {name}")
        result[name] = value
    return result


def parse(text):
    """Map each reported theorem to the set of its axioms."""
    flat = " ".join(text.split())
    rows = re.findall(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)", flat)
    return unique(((name, {a.strip() for a in body.split(",") if a.strip()})
                   for name, body in rows), "axiom report")


def paper_errors(tex):
    """Check links to named proofs. This does not interpret mathematical prose."""
    errors = []
    sections = re.split(r"^\\(?:sect|proofsection)\{", tex, flags=re.M)
    refs = set()
    for i, section in enumerate(sections):
        rows = re.findall(r"^\\proofref\{([^{}]+)\}$", section, re.M)
        if not rows:
            errors.append(f"no Lean reference in article section {i}")
        for row in rows:
            for name in row.split(","):
                full_name = "QuantumXY." + name.strip()
                if full_name not in REQUIRED:
                    errors.append(f"untracked article reference {full_name}")
                refs.add(full_name)
    for name in ("Matching.signed_loss", "Rational.chosen_eq", "Rational.score_eq",
                 "Gaussian.tent_draw", "Refined.Cert.bonus_bound", "Refined.wedges_le",
                 "Qubit.enhanced_external", "Qubit.Enhanced.pair_inner", "Qubit.Enhanced.chooseRat_eq",
                 "Qubit.paired_blocks", "Qubit.paired_energy", "Matching.net_eq",
                 "Pauli.triplet", "Pauli.cut_pack", "Refined.singlet_mass", "Refined.tilted_pack",
                 "Refined.Cert.Fits.project", "Refined.Cert.triplet_sound", "Refined.triplet_gain_bound",
                 "Refined.global_gain", "Refined.uniform", "Refined.Cert.full_cover",
                 "Refined.Cert.leaf_sound", "Refined.Cert.Cover.valid", "Pauli.singlet_profit",
                 "Matching.lower", "Refined.score_transfer", "Weights.finite_guarantee", "Weights.finite_for", "Weights.zero_output",
                 "Weights.finite_average", "Weights.one_block_state",
                 "Weights.zero_energy", "Weights.from_estimates", "Rational.optimal",
                 "Weights.from_matrix", "Elliptope.feasible_rows", "Qubit.run_product",
                 "Weights.benchmarks", "Grid.cell_mass", "Grid.ticket_error", "Grid.moments",
                 "Elliptope.accurate_of_pivots", "Weights.error_budget", "Chord.primal", "Qubit.finite_bound"):
        if "QuantumXY." + name not in refs:
            errors.append(f"article omits {name}")
    return errors


def main():
    if len(sys.argv) > 2:
        sys.exit(__doc__)
    text = pathlib.Path(sys.argv[1]).read_text() if len(sys.argv) == 2 else sys.stdin.read()
    try:
        reports = parse(text)
        modules = unique(re.findall(r"Audited module (\S+) declarations (\d+)", text), "module audit")
    except ValueError as exc:
        sys.exit(str(exc))
    requested = re.findall(r"^#print axioms (\S+)", (HERE / "Axioms.lean").read_text(), re.M)
    errors = paper_errors(PAPER.read_text())
    expected_modules = {"QuantumXY"} | {
        ".".join(path.relative_to(HERE).with_suffix("").parts)
        for path in (HERE / "QuantumXY").rglob("*.lean")
    }
    for module in sorted(expected_modules - modules.keys()):
        errors.append(f"no full declaration audit for {module}")
    for module in sorted(modules.keys() - expected_modules):
        errors.append(f"unexpected module {module}")
    if re.search(r"(?:^|\s)error(?:\([^)]*\))?:", text, re.MULTILINE):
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
