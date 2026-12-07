import Schedule

set_option maxRecDepth 1000000
set_option maxHeartbeats 0
set_option exponentiation.threshold 100000

/-! The 213-coordinate eleven-cycle certificate and its exact record comparison. -/

namespace OddCycle.Certificate

/-- Exact cardinality of the previously Lean-certified S035 C11 construction. -/
def incumbent : ℕ :=
  15609441930192303078363505027526726596098546226665470139139254133641276387360497827971467647831998603482948067017717421659860346285295480547573495415910142

def num : ℕ := 5295569593663310722616297328200
def den : ℕ := 1000000000000000000000000000000
noncomputable def lower : ℝ := (num : ℝ) / den

/-- The complete strict comparison, expressed solely with natural numbers. -/
theorem integer_comparison :
    incumbent * den ^ 213 < num ^ 213 ∧ num ^ 213 < M * den ^ 213 := by decide

theorem exists_code : ∃ s, (Power 11 213).IsNIndepSet M s := by
  obtain ⟨s, hs⟩ := (Power 11 213).exists_isNIndepSet_indepNum
  obtain ⟨t, hts, ht⟩ := Finset.exists_subset_card_eq (s := s)
    (show M ≤ s.card from hs.card_eq.symm ▸ independence)
  exact ⟨t, ⟨hs.isIndepSet.mono (by simpa using hts), ht⟩⟩

theorem root_bound : (M : ℝ) ^ (1 / (213 : ℝ)) ≤ theta 11 :=
  capacity_of_card (by decide : 0 < 213) independence

private theorem interpolate {a b u v k : ℕ} (hb : 0 < b) (hk : 0 < k)
    (left : u * b ^ k < a ^ k) (right : a ^ k ≤ v * b ^ k) :
    (u : ℝ) ^ (1 / (k : ℝ)) < (a : ℝ) / b ∧
      (a : ℝ) / b ≤ (v : ℝ) ^ (1 / (k : ℝ)) := by
  have hpos : (0 : ℝ) < b := by exact_mod_cast hb
  have hkpos : (0 : ℝ) < k := by exact_mod_cast hk
  constructor
  · rw [one_div, Real.rpow_inv_lt_iff_of_pos (by positivity) (by positivity) hkpos,
      Real.rpow_natCast, div_pow, lt_div_iff₀ (pow_pos hpos _)]
    exact_mod_cast left
  · rw [one_div, Real.le_rpow_inv_iff_of_pos (by positivity) (by positivity) hkpos,
      Real.rpow_natCast, div_pow, div_le_iff₀ (pow_pos hpos _)]
    exact_mod_cast right

/-- The rational strictly exceeds the previous exact root and lower-bounds capacity. -/
theorem record_bound :
    (incumbent : ℝ) ^ (1 / (213 : ℝ)) < lower ∧ lower ≤ theta 11 := by
  have h := interpolate (by decide : 0 < den) (by decide : 0 < 213)
    integer_comparison.1 integer_comparison.2.le
  exact ⟨h.1, h.2.trans root_bound⟩

/-- Strict 30-decimal enclosure of the actual construction rate. -/
theorem integer_upper_enclosure : M * den ^ 213 < (num + 1) ^ 213 := by decide


/-- The literal cardinality matches the exact frozen S037 native certificate. -/
theorem frozen_cardinality : M = 15609924703245339893984806083857259279882332157558635066777799255021926625201087021646621462775492801573546067359710286093618411557986458485991942940970339 := by decide

theorem strict_cardinality_gain : incumbent < M := by decide

/-- A strictly larger rational below the exact root avoids the fragile
    strict rpow rewriting step in the earlier draft. -/
def midnum : ℕ := 52955695936633107226162973282001
def midden : ℕ := 10000000000000000000000000000000
noncomputable def middle : ℝ := (midnum : ℝ) / midden

theorem middle_comparison :
    incumbent * midden ^ 213 < midnum ^ 213 ∧
      midnum ^ 213 < M * midden ^ 213 := by decide

theorem strict_root_comparison : lower < (M : ℝ) ^ (1 / (213 : ℝ)) := by
  have h := interpolate (by decide : 0 < midden) (by decide : 0 < 213)
    middle_comparison.1 middle_comparison.2.le
  have hlt : lower < middle := by
    norm_num [lower, middle, num, den, midnum, midden]
  exact hlt.trans_le h.2

/-- Strict lower bound for the actual eleven-cycle, not for a surrogate. -/
theorem c11LowerBound :
    (5295569593663310722616297328200 : ℝ) / 1000000000000000000000000000000 <
      ShannonBounds.shannonCapacity (SimpleGraph.cycleGraph 11) := by
  change lower < theta 11
  exact strict_root_comparison.trans_le root_bound

end OddCycle.Certificate

#print axioms OddCycle.Certificate.frozen_cardinality
#print axioms OddCycle.Certificate.strict_cardinality_gain
#print axioms OddCycle.Certificate.integer_comparison
#print axioms OddCycle.Certificate.integer_upper_enclosure
#print axioms OddCycle.Certificate.middle_comparison
#print axioms OddCycle.Certificate.exists_code
#print axioms OddCycle.Certificate.independence
#print axioms OddCycle.Certificate.root_bound
#print axioms OddCycle.Certificate.record_bound
#print axioms OddCycle.Certificate.strict_root_comparison
#print axioms OddCycle.Certificate.c11LowerBound
