import Grothe.Chaos.Fourth.SharpSOSExt2
import Grothe.Chaos.Fourth.SharpRows.Slab00
import Grothe.Chaos.Fourth.SharpRows.Slab01
import Grothe.Chaos.Fourth.SharpRows.Slab02
import Grothe.Chaos.Fourth.SharpRows.Slab03
import Grothe.Chaos.Fourth.SharpRows.Slab04
import Grothe.Chaos.Fourth.SharpRows.Slab05
import Grothe.Chaos.Fourth.SharpRows.Slab06
import Grothe.Chaos.Fourth.SharpRows.Slab07
import Grothe.Chaos.Fourth.SharpRows.Slab08
import Grothe.Chaos.Fourth.SharpRows.Slab09
import Grothe.Chaos.Fourth.SharpRows.Slab10
import Grothe.Chaos.Fourth.SharpRows.Slab11
import Grothe.Chaos.Fourth.SharpRows.Slab12
import Grothe.Chaos.Fourth.SharpRows.Slab13
import Grothe.Chaos.Fourth.SharpRows.Slab14
import Grothe.Chaos.Fourth.SharpRows.Slab15
import Grothe.Chaos.Fourth.SharpRows.Slab16
import Grothe.Chaos.Fourth.SharpRows.Slab17
import Grothe.Chaos.Fourth.SharpRows.Slab18
import Grothe.Chaos.Fourth.SharpRows.Slab19
import Grothe.Chaos.Fourth.SharpRows.Slab20
import Grothe.Chaos.Fourth.SharpRows.Slab21

/-!
# Master sharp fourth-chaos SOS BSP tree covering `s ∈ [3 / 200000, 636]`
-/

namespace Grothe.Chaos.Fourth

/-- Lower endpoint `s₀ = 3 / 200000` (`= 0.000015`) overlapping `NearGauss`. -/
def sharpS0 : ℚ := 3 / 200000

/-- Predicate that a `SharpBox` has a verified `SharpSOSCell` / `SharpSOSCellExt` /
`SharpSOSCellExt2` certificate. -/
abbrev HasValidSharpSOSCell (b : SharpBox) : Prop :=
  SharpBoxCertified b

private lemma allBoxes_certified_of_std {t : SharpSOSTree}
    (hv : t.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true)) :
    t.AllBoxes HasValidSharpSOSCell := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCell_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

private lemma allBoxes_certified_of_ext {t : SharpSOSTree}
    (hv : t.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCellExt c = true)) :
    t.AllBoxes HasValidSharpSOSCell := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCellExt_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

private lemma allBoxes_certified_of_ext2 {t : SharpSOSTree}
    (hv : t.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCellExt2,
        sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true)) :
    t.AllBoxes HasValidSharpSOSCell := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCellExt2_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Balanced top-level BSP tree covering `[3 / 200000, 636] × [0, 32] × [0, 216] × [0, 320]`. -/
def sharpMasterTree : SharpSOSTree :=
  .split .s (17 / 10)
    (
      .split .s (1 / 100)
        (
          .split .s (3 / 20000)
            (
              .split .s (3 / 50000)
                (
                  .split .s (1 / 40000)
                    (
                      sharpSlabTree00
                    )
                    (
                      sharpSlabTree01
                    )
                )
                (
                  sharpSlabTree02
                )
            )
            (
              .split .s (1 / 500)
                (
                  .split .s (1 / 2000)
                    (
                      sharpSlabTree03
                    )
                    (
                      sharpSlabTree04
                    )
                )
                (
                  sharpSlabTree05
                )
            )
        )
        (
          .split .s (1 / 2)
            (
              .split .s (1 / 5)
                (
                  .split .s (1 / 20)
                    (
                      sharpSlabTree06
                    )
                    (
                      sharpSlabTree07
                    )
                )
                (
                  sharpSlabTree08
                )
            )
            (
              .split .s (1)
                (
                  sharpSlabTree09
                )
                (
                  sharpSlabTree10
                )
            )
        )
    )
    (
      .split .s (36)
        (
          .split .s (8)
            (
              .split .s (5)
                (
                  .split .s (3)
                    (
                      sharpSlabTree11
                    )
                    (
                      sharpSlabTree12
                    )
                )
                (
                  sharpSlabTree13
                )
            )
            (
              .split .s (22)
                (
                  .split .s (13)
                    (
                      sharpSlabTree14
                    )
                    (
                      sharpSlabTree15
                    )
                )
                (
                  sharpSlabTree16
                )
            )
        )
        (
          .split .s (180)
            (
              .split .s (100)
                (
                  .split .s (60)
                    (
                      sharpSlabTree17
                    )
                    (
                      sharpSlabTree18
                    )
                )
                (
                  sharpSlabTree19
                )
            )
            (
              .split .s (330)
                (
                  sharpSlabTree20
                )
                (
                  sharpSlabTree21
                )
            )
        )
    )

set_option maxHeartbeats 2000000 in
theorem sharpMasterTree_box_ok :
    checkSharpSOSTreeBox sharpMasterTree sharpS0 636 0 32 0 216 0 320 = true :=
  by decide +kernel

theorem sharpMasterTree_allBoxes_valid :
    sharpMasterTree.AllBoxes HasValidSharpSOSCell :=
  And.intro
    (
      And.intro
        (
          And.intro
            (
              And.intro
                (
                  And.intro
                    (
                      allBoxes_certified_of_std sharpSlabTree00_valid
                    )
                    (
                      allBoxes_certified_of_std sharpSlabTree01_valid
                    )
                )
                (
                  allBoxes_certified_of_std sharpSlabTree02_valid
                )
            )
            (
              And.intro
                (
                  And.intro
                    (
                      allBoxes_certified_of_std sharpSlabTree03_valid
                    )
                    (
                      allBoxes_certified_of_std sharpSlabTree04_valid
                    )
                )
                (
                  allBoxes_certified_of_std sharpSlabTree05_valid
                )
            )
        )
        (
          And.intro
            (
              And.intro
                (
                  And.intro
                    (
                      allBoxes_certified_of_std sharpSlabTree06_valid
                    )
                    (
                      allBoxes_certified_of_ext2 sharpSlabTree07_valid
                    )
                )
                (
                  allBoxes_certified_of_ext2 sharpSlabTree08_valid
                )
            )
            (
              And.intro
                (
                  allBoxes_certified_of_ext2 sharpSlabTree09_valid
                )
                (
                  allBoxes_certified_of_ext2 sharpSlabTree10_valid
                )
            )
        )
    )
    (
      And.intro
        (
          And.intro
            (
              And.intro
                (
                  And.intro
                    (
                      allBoxes_certified_of_ext2 sharpSlabTree11_valid
                    )
                    (
                      allBoxes_certified_of_ext2 sharpSlabTree12_valid
                    )
                )
                (
                  allBoxes_certified_of_ext2 sharpSlabTree13_valid
                )
            )
            (
              And.intro
                (
                  And.intro
                    (
                      allBoxes_certified_of_ext2 sharpSlabTree14_valid
                    )
                    (
                      allBoxes_certified_of_ext sharpSlabTree15_valid
                    )
                )
                (
                  allBoxes_certified_of_std sharpSlabTree16_valid
                )
            )
        )
        (
          And.intro
            (
              And.intro
                (
                  And.intro
                    (
                      allBoxes_certified_of_std sharpSlabTree17_valid
                    )
                    (
                      allBoxes_certified_of_std sharpSlabTree18_valid
                    )
                )
                (
                  allBoxes_certified_of_std sharpSlabTree19_valid
                )
            )
            (
              And.intro
                (
                  allBoxes_certified_of_std sharpSlabTree20_valid
                )
                (
                  allBoxes_certified_of_std sharpSlabTree21_valid
                )
            )
        )
    )

end Grothe.Chaos.Fourth
