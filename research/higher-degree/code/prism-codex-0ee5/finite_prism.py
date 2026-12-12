# research/higher-degree/code/prism-codex-0ee5/finite_prism.py
"""Emit the conditional Lean certificate for the new operator and t ranges."""

import contextlib
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import certificate
from finite_bridge import BEGIN, MAIN, emit_bands, emit_tree, finite, kernel, require


def emit(low, mid, high):
    header = """-- handoff/PrismLower.lean
import Std

/-! Conditional finite arithmetic. The analytic prices and quadrature bounds are inputs. -/
set_option maxHeartbeats 96000000
set_option maxRecDepth 32000
namespace Bridge

def H : Rat := 25/31
def C : Rat := 94/1953
def pi4 : Rat := 314159265358979323847/(4*10^20)
def E : Rat := 7564/10000
def w : Rat := 464/1000
def bound : Rat := 71293866/10^8
def five : Rat := 1000/1403-1/10^5
def mix (x a b : Rat) := (1-x)*a+x*b

theorem endpoints :
    0 < bound ∧ 1402645214947/(10^12 : Rat) < 1/bound ∧
    mix w E (4/5) = 7766304/10^7 ∧ w*(341/2500) = 632896/10^7 ∧
    mix w ((34/100)^2 + E*pi4) (1000/1403-3/10^5) < bound ∧
    (34/100 : Rat)^2 + (82/100 : Rat)^2 > pi4 ∧
    mix (57/325) (35/100) 1 = w ∧
    mix (107/375) (1/4) 1 = w ∧
    mix (107/375) (71301/10^5) five < bound ∧
    mix w (71310/10^5) five < bound ∧
    (69/100 : Rat)^2 + (6/10 : Rat)^2 > pi4 ∧
    (3/4 : Rat)^2 + (54/100 : Rat)^2 > pi4 := by decide +kernel
#print axioms endpoints

"""
    # Reuse the displaced estimate and Schur checker with the new interpolation weight.
    require(MAIN.count("mix (1/5) cost") == 1)
    emit_bands(
        low,
        high,
        header + BEGIN[BEGIN.index("def v₀") :],
        MAIN.replace("mix (1/5) cost", "mix (57/325) cost"),
    )
    emit_middle(mid)


def emit_middle(mid):
    source = kernel.SOURCE
    print(source[source.index("namespace Frozen") : source.index("def w : Rat")])
    print("""def w : Rat := 1/4
def e : Rat := 4/5
def n : Rat := 341/2500
def rate : Rat := (1-w)*Bridge.E+w*e
def price : Rat := w*n
def cap : Rat := 71301/10^5""")
    # Keep the frozen trial anchored at 0.765 even though this cover ends at 0.75.
    print(source[source.index("def t₀ : Rat") : source.index("def slope : Rat")])
    emit_tree("boxes", "Tree", mid[0])
    print(
        """theorem covered : verify boxes (69/100) (3/4) 0 (6/10) = true := by decide +kernel
#print axioms covered
end Frozen"""
    )
    source = finite.PREAMBLE
    print(source[source.index("namespace TwoBounds") : source.index("def E : Rat")])
    print("def E : Rat := Bridge.E")
    print(source[source.index("def H : Rat") : source.index("def tails : Rat")])
    emit_tree("boxes", "Cover", mid[1])
    print(
        """theorem covered : verify E 0 (71310/10^5) boxes (3/4) (81/100) 0 (54/100) = true := by decide +kernel
#print axioms covered
end TwoBounds"""
    )


if __name__ == "__main__":
    with contextlib.redirect_stdout(sys.stderr):
        result = certificate.run()
    emit(*result)
