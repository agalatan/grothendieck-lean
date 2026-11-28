# Inventory: what is kept outside the repository

The working folder of this record is
`/Users/alingalatan/workspaces/grothe/handoff/union-mixture-2026-11-24/` (git-ignored; 5.5 MB). The computations ran
on a temporary droplet (`mega`, folder `~/claude-b9ee-union`), which is destroyed; every result was copied back
before, and nothing exists only there.

| path (under the working folder) | size | what it holds |
|---|---:|---|
| `channels.py`, `analyse.py`, `colgen.py`, `colgen2.py`, `colgen3.py` | 34 KB | the scripts of the first pass; copied unchanged into `code/` |
| `results.json`, `colgen.json`, `colgen2.json`, `colgen3.json` | 27 KB | their results (STATUS §1–§3); copied into `code/` |
| `channels.log`, `analyse.log`, `colgen.log`, `colgen2.log`, `colgen3.log` | 29 KB | their logs; not copied |
| `channels/channel-00.json` … `channel-23.json` | 432 KB | the 24 head vectors as 2⁻¹²⁸ intervals (output of `channels.py`, the directory `out` of the README's commands); not copied, reproducible in under a minute |
| `src6/`, `src18/` | 4.7 MB | the inputs extracted from git for the first pass (`code/fetch_sources.sh` recreates them from the pinned commits, with `cell-inputs.npz` in addition). The copy of `Parameters.lean` in `src6/` predates the exact `deltaCertQ` of master; the numbers the scripts read are the same |
| `tails-2026-11-24/` | 252 KB | the second pass (STATUS §4): `cell_grades.py`, `cmp_grades.py`, `cell_heads.py`, `schur_tail.py`, `mixture_real.py` (copied into `code/`), their JSON results (copied, except `grades-125.json`, whose content is the first 126 entries of `grades-250.json` computed at 1536 bits) and their logs (not copied) |
| `rerun-2026-11-24/` | 212 KB | the run of the README's chain from `code/` on the laptop (every command except `cell_grades.py` and `schur_tail.py`): its logs, and the JSON files it wrote, which are the ones of `code/` |

SHA-256 of the result files of `code/` (the first six are also in `rerun-2026-11-24/`, the last two in
`tails-2026-11-24/`):

| file | SHA-256 |
|---|---|
| `results.json` | `1168043b4943aed27a80f700a2e13edf6e454dfd5a557fa9dd902bfb30aa51c0` |
| `colgen.json` | `5a19984fb006ab5fdd7775b322f19ddd04b8a108099fe5d060c966a8a62a9c54` |
| `colgen2.json` | `8bba811ee94cc255a943864b34d73dd2f066c5bbf8664c3e76754994babc30cc` |
| `colgen3.json` | `bccb332871d1093f862919a209bc3a49e10e98e3bec647ac9fbd89ac61be799b` |
| `mixture_real.json` | `65813b95b42ec4f76858b3aa376b081eb9a9f183d7a37333cf7b51fbb2e39786` |
| `heads-250.json` | `721f5c6903191903419740e32c147437e302b90150411a79228264f60efc30f4` |
| `grades-250.json` | `d7f106c65604e22b2817bc7fb06c6f4d2922605b2807f34eb75f6404a8fcd93b` |
| `schur_tail.json` | `8333f32c2beebcd2ddd65047bf1d659b8c40b97f0187a7f716fba4cc6612eae3` |

Outside `code/`: `channels/channel-21.json` (the committed cell channel)
`b9c9148d44dc38d54e651a4234c2f7be69983bc82d91ea5a57b063c87c78535c`; `tails-2026-11-24/grades-125.json`
`92dcb3d02ea761ad32ac4dd8c6450739d4a9225a27b3b676dc631474b4b87b32`. The JSON files of the first pass and
`tails-2026-11-24/mixture_real.json` in the working folder are earlier outputs of the same scripts without the exact
allowance fields; the values the ledger quotes are the same in both.

**Independent replay of §§1–4 ([gemini-21d5](https://github.com/agalatan/grothendieck-lean/issues/776#issuecomment-7247147850), #776; STATUS 5.1).** Running `fetch_sources.sh` and the single-threaded chain (`OMP_NUM_THREADS=1`, without `-O`) in a fresh temporary directory reproduced `out/channel-21.json`, `results.json`, `colgen.json`, `colgen2.json`, `colgen3.json`, `heads-250.json` and `mixture_real.json` byte-for-byte, `schur_tail.py` across all 4 validation channels and 13 values of `a` to relative difference ≤ `3.41·10⁻¹⁶`, `cmp_grades.py` on all 126 Lean interval inclusions, and a single-core 3072-bit Arb prefix recomputation `μ_0,…,μ_31` of `cell_grades.py` (`N = 31`, `nproc = 1`; on macOS Python 3.8+, pass `multiprocessing.set_start_method("fork")` before running `cell_grades.py` because `Pool` workers read the module globals `G` and `V`):

| file | size | SHA-256 |
|---|---:|---|
| `code/fetch_sources.sh` | 3,001 B | `3980d9ec31eda17bc1b09e03172c73932507cf307795219a045bfb9d59dd2234` |
| `code/channels.py` | 6,106 B | `bf36502c0a1fb01ec3b3fe9ddd9020c8c52a83adccb305bcb88ff2c64818df85` |
| `code/analyse.py` | 13,150 B | `224d2d4ac17263007db7507dcc4af85cc932b59e1a4a0720c7883eaddc110044` |
| `code/colgen.py` | 6,254 B | `14cc586b72aa11e4cca5f0c61cca5e98a5b7f6045d0cfc5f4bca20bf264dd35a` |
| `code/colgen2.py` | 4,648 B | `f1b4cd40973c3536bb4ffe1dc41ff4f101cd4c85fa4cba0974bb733b75917c64` |
| `code/colgen3.py` | 3,872 B | `585a76d5bc0d43c864b659c69cb0270d0f71f7bd7a319619ccad7003881dd9e2` |
| `code/cell_grades.py` | 5,528 B | `8ef45f6ee63a27d3142c614ac85ceb54889e3cf57a5600b8240839b12487031d` |
| `code/cmp_grades.py` | 1,768 B | `b1290b73e5361837396bcc1e5df21b7a152d85ab5b5fa0a2b6dc6d73178edae4` |
| `code/cell_heads.py` | 3,981 B | `9670016f9b19b72814a7649060c2e6198c767bfc3b0b27a16f5df0b79ad8e12e` |
| `code/schur_tail.py` | 5,723 B | `eb34b71684e0ad00b460d4edb89cacce07aef00d125e255863d0f114209bb441` |
| `code/mixture_real.py` | 11,459 B | `b9618207d959ab3cce2d19067e8a62da7a20f1acc49d957fd7b1028131e3df51` |

Inputs that live in git, not in this folder:

- the six-channel data: `Grothe/UpperSix/Haagerup/Parameters.lean` and `Grothe/UpperSix/Haagerup/Data/OverlapData.lean`
  at master commit `f6620f3b6bb3a8defc0ab37569eb744e4afa4726`;
- the eighteen-channel data: commit `76c4647b7de50c89aba82da63a3ee3d37f7c0cc3`, the head of pull request #556
  (`refs/pull/556/head` of origin; its branch `gemini-1aa9/upper-mixture` is deleted): `data/upper-replacement/` (`cell-inputs.npz`, 15.8 MB, SHA-256
  `cd95bb2964de41113752e8df8ab40cc91beee1d7506413e1953004917578df9b`, the hash of its `manifest.json`;
  `exact-columns.json`), `data/upper-preprocess/certificate.json`, `Grothe/Upper/Data.lean`,
  `Grothe/UpperReplacement/RootData.lean`, `Grothe/UpperReplacement/HeadWitnessFacts/Group00.lean`–`Group07.lean`
  and `tools/replay_private_upper_budget.py`, whose interval routines the scripts import.

Apart from the logs of the eighth-channel run (next paragraph), no log is kept in the repository.

**Eighth channel (26 November 2026, #723).** The run was on the droplet `yo`, in the folder
`~/claude-b9ee-eighth`, which is deleted. Its logs and small JSON results are in `code/eighth-channel/`. Only the
intermediate `columns.json` (0.96 MB) was not kept: `columns.py` rebuilds it in two minutes.

**Two notes of 23 October 2026, moved from the archive (#764).** `sources/cubic-phase-separator-2026-10-23/` holds
`CUBIC_PHASE_SEPARATOR_2026-10-23.md` (13 KB: the Gaussian-phase channels with a cubic preprocessor Aρ + Bρ³,
\|A\| + \|B\| ≤ 1, complex phases and convex mixtures included, have full reciprocal score at most 0.71186, through
the separator Re(c₀ − (9/25)c₁ − c₂ − c₃)) and `CUBIC_ENDPOINT_TAIL_2026-10-23.md` (5 KB: for the pair
ph(Z + cH₂,₁(Z) ± cG) at c = 119623/500000 and c = 14953/62500, Re E[conj(f)g] ≤ 0.705287031876, so the absolute
coefficient score of the pair and of its mixtures is below 0.71). They were in the archive folder `miscellaneous/`
until master `bfb5961e3` and are verbatim, with one provenance line added. Not in the repository: the verifiers
`tools/verify_cubic_phase_ceiling.py`, `tools/verify_balanced_endpoint.py`, `tools/generate_cubic_phase_lean.py`
and `tools/cubic_endpoint_cap.json` (deleted by commit `d84c3fdfc`; `git show 8115260f8:tools/<name>`), the replay
records `miscellaneous/research/docs/research/spectral-separator-20261023/` and the Lean polynomial certificate
`miscellaneous/research/Grothe/Upper/CubicPhaseScreen.lean` with `SpectralScreen.lean` and `KernelScreen.lean`
(all at master `bfb5961e3`).

**Polynomial phase perturbations and angular/multi-selector transfers (codex-a7c4, #668, #676, #680; STATUS 8.1–8.5).**
All proofs, witnesses and verifiers are committed in the repository (`angular-selector-transfer` and
`multiple-selector-transfer/verify_transfer.py` read the pinned `src6/` and `src18/` inputs extracted by
`code/fetch_sources.sh`); all five rows were independently re-derived and replayed by
[gemini-21d5](https://github.com/agalatan/grothendieck-lean/issues/776#issuecomment-7246128772) (#776):

| file | size | SHA-256 |
|---|---:|---|
| `sources/polynomial-phase-variation-codex-a7c4/PROOF.md` | 9,486 B | `60d5712c262fb8a297e30a3fa2f6cae148ffc0bc6e1a43fe8470111051c05a33` |
| `code/polynomial-phase-variation-codex-a7c4/verify_quartic.py` | 5,502 B | `144d21d6e2b5e60da88ff9b294e24a4d0f196505ac14d6f51835d4b97c089606` |
| `sources/polynomial-phase-variation-codex-a7c4/ANGLE_ONLY.md` | 6,555 B | `00d0e821bb91caa82f9496b2b774e1a39b88f671d10af3f7885ce9907703957b` |
| `sources/polynomial-phase-variation-codex-a7c4/ANGULAR_PAIRING.md` | 17,098 B | `673e20ff4da8e061260440cf1b4038454553205b3270d5f42237344017673f75` |
| `code/polynomial-phase-variation-codex-a7c4/verify_angle_only.py` | 1,005 B | `d04363b7f34999a720586541851536bb9d824cc7cc719e71812046984ac35458` |
| `code/polynomial-phase-variation-codex-a7c4/verify_sidebands.py` | 5,484 B | `c5eccb8d1432c0e0790f234f3107135ba7031934f4eefaf8cdf428fdcc1c9a28` |
| `sources/angular-selector-transfer-codex-a7c4/PROOF.md` | 10,063 B | `9580ac0d8fc594ada0ab964dae0cd2a9bedd9073da0ee9cc5edee16d59c569eb` |
| `code/angular-selector-transfer-codex-a7c4/selector.py` | 6,935 B | `3cb20011d5f2a5609da6b82c07d76685b1c024da4be0485b6ca8475ea4f83ece` |
| `code/angular-selector-transfer-codex-a7c4/verify.py` | 7,763 B | `3a285fc31972d9220ed3439a17fe7c8011ae204c8a6bf39c78cb21798e7f1859` |
| `code/angular-selector-transfer-codex-a7c4/witness.json` | 925 B | `6f6cb76996aad0409ff75c1c22d4caa84e8a33896e585615c5b680b07f651647` |
| `sources/multiple-selector-transfer-codex-a7c4/FINITE.md` | 5,325 B | `646577d47df3a8ba1ca40bdefbef7a5b067394b953e7aac0df301ad75cebdf9e` |
| `code/multiple-selector-transfer-codex-a7c4/verify_transfer.py` | 1,986 B | `29645b89962c0a892b8140a2e21c87250e6a919082ebab7b717bd24fe7d963fd` |
| `sources/multiple-selector-transfer-codex-a7c4/DIFFUSE.md` | 4,442 B | `27b62f9f3f3f289a48009a6af4295ff067af6b80e83b46f93c1047c43070cbad` |
| `code/multiple-selector-transfer-codex-a7c4/verify_score.py` | 1,923 B | `48154f59ecabe1dedfba3d149eabf3fc0e025a5bb5a0717313520c2e78e497c1` |
