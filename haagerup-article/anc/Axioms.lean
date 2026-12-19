/-
Copyright (c) 2026 Alin Galatan. Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alin Galatan
-/
import Haagerup
import Haagerup.ReflectedSlope

/-!
# Axioms of the public theorems

The public theorems and their finite certificates must use only Lean's
standard axioms. To inspect and check the report, run

  lake env lean Axioms.lean | python3 check_axioms.py
-/

#print axioms Haagerup.SmoothGamma.gamma_ok
#print axioms Haagerup.ChiPacked.rows_ok
#print axioms Haagerup.ChiPacked.degrees_ok
#print axioms Haagerup.Data.tcell_rows_ok
#print axioms Haagerup.Data.tig_sos_ok
#print axioms Haagerup.Data.tcell_sos_ok
#print axioms Haagerup.Data.tig_mu_ok
#print axioms Haagerup.Lag.hw
#print axioms Haagerup.isBound_cert
#print axioms Haagerup.certificate_value
#print axioms Haagerup.isBound
#print axioms Haagerup.constant_le
#print axioms Haagerup.inv_gammaDagger_gt
#print axioms Haagerup.constant_lt_inv_gammaDagger
#print axioms Haagerup.reflected_slope_lt
