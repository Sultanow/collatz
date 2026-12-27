import CollatzBasins

-- Dependency reports for the theorems that this small project actually proves.
-- The workflow fails unless every report lists at most propext, Classical.choice
-- and Quot.sound (tests/check_axioms.py) and unless every line below is reported.
#print axioms CollatzBasins.step_two_mul
#print axioms CollatzBasins.step_of_odd
#print axioms CollatzBasins.step_eq_iff
#print axioms CollatzBasins.mem_predecessors_iff
#print axioms CollatzBasins.step_pos
#print axioms CollatzBasins.reachesWithin_succ_iff
#print axioms CollatzBasins.finite_hitting_mass

-- Finite clipping algebra.
#print axioms CollatzBasins.clipping_identity
#print axioms CollatzBasins.clipping_excess_le_quadratic

#print axioms CollatzBasins.returnPairCount_succ
#print axioms CollatzBasins.visit_square_eq_visits_add_double_pairs

#print axioms CollatzBasins.supported_event_discrepancy
#print axioms CollatzBasins.escape_mass_from_discrepancy
#print axioms CollatzBasins.survival_contraction_of_escape

#print axioms CollatzBasins.return_square_eq_odd_sum
#print axioms CollatzBasins.return_weighted_square_eq_odd_sum
#print axioms CollatzBasins.return_occupation_cannot_contract
#print axioms CollatzBasins.return_discounted_potential_sub_eigen

#print axioms CollatzBasins.return_lyapunov_path
#print axioms CollatzBasins.return_lyapunov_weighted
#print axioms CollatzBasins.return_same_residue_arithmetic
#print axioms CollatzBasins.return_same_residue_divisor
#print axioms CollatzBasins.return_same_residue_dyadic

#print axioms CollatzBasins.mod16_good_odd_class
#print axioms CollatzBasins.mod16_good_even_classes
#print axioms CollatzBasins.mod16_good_periodic

-- Auxiliary mod-16 escape lemmas (not used in the paper).
#print axioms CollatzBasins.mod16_escape_odd
#print axioms CollatzBasins.mod16_escape_residue
#print axioms CollatzBasins.mod16_escape_even_two_steps
#print axioms CollatzBasins.no_nondecreasing_return_potential
#print axioms CollatzBasins.no_nonincreasing_return_potential

-- Fixed-modulus obstruction on every sufficiently large real shell (Proposition 11).
#print axioms CollatzBasins.multiple_in_real_interval
#print axioms CollatzBasins.fixed_modulus_obstruction_all_large
#print axioms CollatzBasins.no_fixed_residue_strict_descent_all_large

-- Farrior–Sultanow, carry-potential paper: complementary mass–potential contraction.
#print axioms CollatzBasins.MassPotential.mass_potential_contraction
#print axioms CollatzBasins.MassPotential.exists_contraction_exponent
#print axioms CollatzBasins.MassPotential.raw_contraction
#print axioms CollatzBasins.MassPotential.expectation_split
#print axioms CollatzBasins.MassPotential.block_drift_constant

-- Farrior–Sultanow, carry-potential paper: algebra of the stripped carry transfer.
#print axioms CollatzBasins.StrippedCarry.step_relation
#print axioms CollatzBasins.StrippedCarry.absorbing
#print axioms CollatzBasins.StrippedCarry.lattice_step
#print axioms CollatzBasins.StrippedCarry.pot_step
#print axioms CollatzBasins.StrippedCarry.endpoint_bound
#print axioms CollatzBasins.StrippedCarry.pot_endpoint
#print axioms CollatzBasins.StrippedCarry.hellinger_lambda
#print axioms CollatzBasins.StrippedCarry.hellinger_lambda_lt_one
#print axioms CollatzBasins.StrippedCarry.hellinger_unequal_normalized
#print axioms CollatzBasins.StrippedCarry.no_closed_finite_set

-- Farrior–Sultanow, carry-potential paper, Table 1 row 1: offset spacing of words.
#print axioms CollatzBasins.OffsetSpacing.numer_snoc
#print axioms CollatzBasins.OffsetSpacing.numer_odd
#print axioms CollatzBasins.OffsetSpacing.two_pow_mul_odd_inj
#print axioms CollatzBasins.OffsetSpacing.numer_injective
#print axioms CollatzBasins.OffsetSpacing.offset_eq
#print axioms CollatzBasins.OffsetSpacing.multiplier_eq
#print axioms CollatzBasins.OffsetSpacing.normOffset_eq
#print axioms CollatzBasins.OffsetSpacing.dvd_of_dvd_mul_two_pow
#print axioms CollatzBasins.OffsetSpacing.int_spacing
#print axioms CollatzBasins.OffsetSpacing.offset_spacing

-- Farrior–Sultanow, carry-potential paper, Table 1 row 2: L² bound for families of words.
#print axioms CollatzBasins.TiltedAggregation.cube_le_two_mul_sum
#print axioms CollatzBasins.TiltedAggregation.card_cube_le
#print axioms CollatzBasins.TiltedAggregation.sq_sum_le_three_mul
#print axioms CollatzBasins.TiltedAggregation.geometric_tail
#print axioms CollatzBasins.TiltedAggregation.sum_sq_succ_le_cube
#print axioms CollatzBasins.TiltedAggregation.geometric_mult
#print axioms CollatzBasins.TiltedAggregation.tiltedProb_eq
#print axioms CollatzBasins.TiltedAggregation.dvd_of_cylinder_eq
#print axioms CollatzBasins.TiltedAggregation.spacing_of_cylinder_eq
#print axioms CollatzBasins.TiltedAggregation.tilted_aggregation_of_bound
#print axioms CollatzBasins.TiltedAggregation.partial_basel_le
#print axioms CollatzBasins.TiltedAggregation.geometric_mult_pi
#print axioms CollatzBasins.TiltedAggregation.tilted_aggregation
#print axioms CollatzBasins.TiltedAggregation.geometric_mult_sq
#print axioms CollatzBasins.TiltedAggregation.sum_sq_succ_le_spaced

-- Farrior–Sultanow, carry-potential paper, Table 1 row 4: positive energy identity.
#print axioms CollatzBasins.PositiveEnergy.res_cons
#print axioms CollatzBasins.PositiveEnergy.down_res
#print axioms CollatzBasins.PositiveEnergy.three_mul_eq_iff
#print axioms CollatzBasins.PositiveEnergy.even_of_two_pow_eq
#print axioms CollatzBasins.PositiveEnergy.cons_eq_iff
#print axioms CollatzBasins.PositiveEnergy.sum_law_mul
#print axioms CollatzBasins.PositiveEnergy.pairSum_succ
#print axioms CollatzBasins.PositiveEnergy.tsum_geom_mul
#print axioms CollatzBasins.PositiveEnergy.geom_pair_sum
#print axioms CollatzBasins.PositiveEnergy.odd_even_sum
#print axioms CollatzBasins.PositiveEnergy.positive_energy
#print axioms CollatzBasins.PositiveEnergy.tsum_geom
#print axioms CollatzBasins.PositiveEnergy.tsum_wt
#print axioms CollatzBasins.PositiveEnergy.sum_law

-- Farrior–Sultanow, carry-potential paper, Table 1 row 3: offset moments on record events.
#print axioms CollatzBasins.RecordMoments.multiplier_append
#print axioms CollatzBasins.RecordMoments.normOffset_cons
#print axioms CollatzBasins.RecordMoments.normOffset_eq_sum
#print axioms CollatzBasins.RecordMoments.ratio_le_one
#print axioms CollatzBasins.RecordMoments.pow_sum_le_weighted
#print axioms CollatzBasins.RecordMoments.record_pointwise
#print axioms CollatzBasins.RecordMoments.tsum_tgeom
#print axioms CollatzBasins.RecordMoments.tsum_suffix_prod
#print axioms CollatzBasins.RecordMoments.tsum_twt
#print axioms CollatzBasins.RecordMoments.sqrt_inv_multiplier
#print axioms CollatzBasins.RecordMoments.sqrt_bound
#print axioms CollatzBasins.RecordMoments.theta_le
#print axioms CollatzBasins.RecordMoments.tbar_le_rho_pow
#print axioms CollatzBasins.RecordMoments.sum_lam_le
#print axioms CollatzBasins.RecordMoments.record_moment_bound

-- Farrior–Sultanow, carry-potential paper, Appendix A.5 (Table 1, row 5): finite-level core.
#print axioms CollatzBasins.QuarterShift.geom_add_two
#print axioms CollatzBasins.QuarterShift.S_cons_add_two
#print axioms CollatzBasins.QuarterShift.law_succ
#print axioms CollatzBasins.QuarterShift.quarter_shift
#print axioms CollatzBasins.QuarterShift.quarter_shift_pow
#print axioms CollatzBasins.QuarterShift.law_eq_zero_of_three_dvd
#print axioms CollatzBasins.QuarterShift.orderOf_four

-- Farrior–Sultanow, carry-potential paper, Appendix A.6 (Table 1, row 9): finite cap bound.
#print axioms CollatzBasins.CapBound.offset_eq_sum
#print axioms CollatzBasins.CapBound.offset_le_of_survives
#print axioms CollatzBasins.CapBound.card_mul_le
#print axioms CollatzBasins.CapBound.cap_multiplicity
#print axioms CollatzBasins.CapBound.tsum_qgeom
#print axioms CollatzBasins.CapBound.tsum_qwt
#print axioms CollatzBasins.CapBound.qwt_eq
#print axioms CollatzBasins.CapBound.sum_three_quarters_le
#print axioms CollatzBasins.CapBound.chernoff_tail
#print axioms CollatzBasins.CapBound.cap_sup_bound

-- Farrior–Sultanow, carry-potential paper, Appendix A.7 (Table 1, row 10): first passages.
#print axioms CollatzBasins.FirstPassage.multiplier_singleton
#print axioms CollatzBasins.FirstPassage.first_passage_shape
#print axioms CollatzBasins.FirstPassage.first_passage_isRecord
#print axioms CollatzBasins.FirstPassage.first_passage_cap
#print axioms CollatzBasins.FirstPassage.first_passage_dyadic_unique
#print axioms CollatzBasins.FirstPassage.shell_iff

-- Farrior–Sultanow, carry-potential paper, Lemma 5.1: exact reverse binary coding.
#print axioms CollatzBasins.BinaryCode.odd_three_pow
#print axioms CollatzBasins.BinaryCode.step_spec
#print axioms CollatzBasins.BinaryCode.code_add
#print axioms CollatzBasins.BinaryCode.length_code
#print axioms CollatzBasins.BinaryCode.code_zero
#print axioms CollatzBasins.BinaryCode.iterate_step_zero
#print axioms CollatzBasins.BinaryCode.code_two_pow
#print axioms CollatzBasins.BinaryCode.wordCode_snoc
#print axioms CollatzBasins.BinaryCode.length_block
#print axioms CollatzBasins.BinaryCode.code_numer_aux
#print axioms CollatzBasins.BinaryCode.code_numer
#print axioms CollatzBasins.BinaryCode.weight_append
#print axioms CollatzBasins.BinaryCode.weight_block
#print axioms CollatzBasins.BinaryCode.weight_wordCode
#print axioms CollatzBasins.BinaryCode.takeWhile_block_append
#print axioms CollatzBasins.BinaryCode.head_flatten_block
#print axioms CollatzBasins.BinaryCode.decode_flatten_block
#print axioms CollatzBasins.BinaryCode.decode_wordCode
#print axioms CollatzBasins.BinaryCode.wordCode_injective
#print axioms CollatzBasins.BinaryCode.flatten_decode
#print axioms CollatzBasins.BinaryCode.wordCode_decode

-- Farrior–Sultanow, carry-potential paper, proof of Lemma 6.1(3): size of the endpoint iterates.
#print axioms CollatzBasins.CodeTail.iterate_bound
#print axioms CollatzBasins.CodeTail.iterate_mem_Icc
#print axioms CollatzBasins.CodeTail.abs_le_four_pow
#print axioms CollatzBasins.CodeTail.abs_le_four_pow_real

-- Farrior–Sultanow, carry-potential paper, Section 5.3 and Lemma 6.1(2),(3): the removed shift.
#print axioms CollatzBasins.CarryShift.padicValRat_two
#print axioms CollatzBasins.CarryShift.padicValRat_three
#print axioms CollatzBasins.CarryShift.padicValRat_four_pow_sub_one
#print axioms CollatzBasins.CarryShift.four_pow_sub_one_ne
#print axioms CollatzBasins.CarryShift.cj_natCast
#print axioms CollatzBasins.CarryShift.cj_neg_natCast
#print axioms CollatzBasins.CarryShift.cj_ne_zero
#print axioms CollatzBasins.CarryShift.padicValRat_cj
#print axioms CollatzBasins.CarryShift.code_length_pos
#print axioms CollatzBasins.CarryShift.code_length_neg
#print axioms CollatzBasins.CarryShift.abs_code_length
#print axioms CollatzBasins.CarryShift.padicValRat_shift
#print axioms CollatzBasins.CarryShift.val_shift_pos
#print axioms CollatzBasins.CarryShift.val_shift_neg
#print axioms CollatzBasins.CarryShift.shift_step
#print axioms CollatzBasins.CarryShift.val_shift_iter
#print axioms CollatzBasins.CarryShift.abs_cj_mul
#print axioms CollatzBasins.CarryShift.abs_endpoint_shift
#print axioms CollatzBasins.CarryShift.endpoint_shift_pos
#print axioms CollatzBasins.CarryShift.endpoint_shift_neg
#print axioms CollatzBasins.CarryShift.le_paper_bound
#print axioms CollatzBasins.CarryShift.count_one_wordCode
#print axioms CollatzBasins.CarryShift.count_one_take_wordCode
#print axioms CollatzBasins.CarryShift.relation_pos
#print axioms CollatzBasins.CarryShift.relation_neg

-- Farrior–Sultanow, carry-potential paper, Lemma 6.1: the stripped carry lemma.
#print axioms CollatzBasins.StrippedLemma.EvenThird.add
#print axioms CollatzBasins.StrippedLemma.EvenThird.neg
#print axioms CollatzBasins.StrippedLemma.EvenThird.sub
#print axioms CollatzBasins.StrippedLemma.EvenThird.mul_int
#print axioms CollatzBasins.StrippedLemma.EvenThird.zpow_mul
#print axioms CollatzBasins.StrippedLemma.three_pow_odd
#print axioms CollatzBasins.StrippedLemma.evenThird_zpow_sub_one
#print axioms CollatzBasins.StrippedLemma.EvenThird.even
#print axioms CollatzBasins.StrippedLemma.bit_le_one
#print axioms CollatzBasins.StrippedLemma.zpow_factor
#print axioms CollatzBasins.StrippedLemma.one_step
#print axioms CollatzBasins.StrippedLemma.ones_succ
#print axioms CollatzBasins.StrippedLemma.ones_add
#print axioms CollatzBasins.StrippedLemma.evenThird_step
#print axioms CollatzBasins.StrippedLemma.step_eq_bitStep
#print axioms CollatzBasins.StrippedLemma.evenThird_shift
#print axioms CollatzBasins.StrippedLemma.run_inv
#print axioms CollatzBasins.StrippedLemma.run_parity
#print axioms CollatzBasins.StrippedLemma.run_absorbing
#print axioms CollatzBasins.StrippedLemma.eq_zero_of_no_ones
#print axioms CollatzBasins.StrippedLemma.iterate_shifted
#print axioms CollatzBasins.StrippedLemma.state_align
#print axioms CollatzBasins.StrippedLemma.state_joint
#print axioms CollatzBasins.StrippedLemma.endpoint_sharp
#print axioms CollatzBasins.StrippedLemma.stripped_core
#print axioms CollatzBasins.StrippedLemma.shift_form
#print axioms CollatzBasins.StrippedLemma.zpow_length
#print axioms CollatzBasins.StrippedLemma.two_pow_mul_offset
#print axioms CollatzBasins.StrippedLemma.stripped_carry_pos
#print axioms CollatzBasins.StrippedLemma.stripped_carry_neg
#print axioms CollatzBasins.StrippedLemma.Stripped.potential_sharp
#print axioms CollatzBasins.StrippedLemma.Stripped.potential

-- Farrior–Sultanow, carry-potential paper, Proposition 5.2 and Lemma 5.1 on the 2-adic integers.
#print axioms CollatzBasins.Hellinger.prime_two
#print axioms CollatzBasins.Hellinger.not_two_dvd_one
#print axioms CollatzBasins.Hellinger.two_dvd_or
#print axioms CollatzBasins.Hellinger.pbit_cases
#print axioms CollatzBasins.Hellinger.two_dvd_sub_pbit
#print axioms CollatzBasins.Hellinger.half_spec
#print axioms CollatzBasins.Hellinger.T_spec
#print axioms CollatzBasins.Hellinger.pbit_congr
#print axioms CollatzBasins.Hellinger.pbit_two_mul_add
#print axioms CollatzBasins.Hellinger.T_two_mul_add
#print axioms CollatzBasins.Hellinger.not_two_dvd_three_pow_mul
#print axioms CollatzBasins.Hellinger.pbit_odd_add
#print axioms CollatzBasins.Hellinger.T_congr
#print axioms CollatzBasins.Hellinger.bits_eq_iff
#print axioms CollatzBasins.Hellinger.bitMass_pos
#print axioms CollatzBasins.Hellinger.lam_pos
#print axioms CollatzBasins.Hellinger.lam_le_one
#print axioms CollatzBasins.Hellinger.lam_eq
#print axioms CollatzBasins.Hellinger.piN_nonneg
#print axioms CollatzBasins.Hellinger.piN_succ
#print axioms CollatzBasins.Hellinger.rN_succ
#print axioms CollatzBasins.Hellinger.term_nonneg
#print axioms CollatzBasins.Hellinger.term_succ
#print axioms CollatzBasins.Hellinger.term_congr
#print axioms CollatzBasins.Hellinger.stepWeight_same
#print axioms CollatzBasins.Hellinger.stepWeight_zero_one
#print axioms CollatzBasins.Hellinger.stepWeight_one_zero
#print axioms CollatzBasins.Hellinger.stepWeight_sum
#print axioms CollatzBasins.Hellinger.sum_range_double
#print axioms CollatzBasins.Hellinger.sum_term_affine
#print axioms CollatzBasins.Hellinger.not_two_dvd_of_isUnit
#print axioms CollatzBasins.Hellinger.hellinger_identity
#print axioms CollatzBasins.Hellinger.hellinger_mass_le
#print axioms CollatzBasins.Hellinger.two_dvd_intCast
#print axioms CollatzBasins.Hellinger.pbit_of_numer
#print axioms CollatzBasins.Hellinger.T_of_numer
#print axioms CollatzBasins.Hellinger.iterate_of_numer
#print axioms CollatzBasins.Hellinger.code_of_numer
#print axioms CollatzBasins.Hellinger.piN_of_numer
#print axioms CollatzBasins.Hellinger.isUnit_three
#print axioms CollatzBasins.Hellinger.X_spec
#print axioms CollatzBasins.Hellinger.code_X
#print axioms CollatzBasins.Hellinger.iterate_X
#print axioms CollatzBasins.Hellinger.piN_X
#print axioms CollatzBasins.FixedCarry.onesN_succ
#print axioms CollatzBasins.FixedCarry.T_iter_two_pow
#print axioms CollatzBasins.FixedCarry.piN_add
#print axioms CollatzBasins.FixedCarry.bitMass_le_one
#print axioms CollatzBasins.FixedCarry.piN_le_one
#print axioms CollatzBasins.FixedCarry.piN_congr
#print axioms CollatzBasins.FixedCarry.rN_congr
#print axioms CollatzBasins.FixedCarry.dvd_of_iterate
#print axioms CollatzBasins.FixedCarry.dvd_sub_appr
#print axioms CollatzBasins.FixedCarry.term_self
#print axioms CollatzBasins.FixedCarry.sum_piN_range
#print axioms CollatzBasins.FixedCarry.sum_piN_le
#print axioms CollatzBasins.FixedCarry.sum_piN_class
#print axioms CollatzBasins.FixedCarry.matching_bound
#print axioms CollatzBasins.FixedCarry.emb_injective
#print axioms CollatzBasins.FixedCarry.emb_X
#print axioms CollatzBasins.FixedCarry.three_mul_inv3
#print axioms CollatzBasins.FixedCarry.emb_inv3
#print axioms CollatzBasins.FixedCarry.isUnit_pow3
#print axioms CollatzBasins.FixedCarry.emb_pow3
#print axioms CollatzBasins.FixedCarry.X_inj
#print axioms CollatzBasins.FixedCarry.fixed_carry_setup
#print axioms CollatzBasins.FixedCarry.fixed_carry_core
#print axioms CollatzBasins.FixedCarry.matching_total
#print axioms CollatzBasins.FixedCarry.weight_eq
#print axioms CollatzBasins.FixedCarry.rel_pos
#print axioms CollatzBasins.FixedCarry.rel_neg
#print axioms CollatzBasins.FixedCarry.weight_pair
#print axioms CollatzBasins.FixedCarry.compatible_words
#print axioms CollatzBasins.FixedCarry.fixed_carry_pos
#print axioms CollatzBasins.FixedCarry.fixed_carry_neg
#print axioms CollatzBasins.FixedCarry.fixed_carry_total
#print axioms CollatzBasins.CarryCount.muStar_pos
#print axioms CollatzBasins.CarryCount.log_le_of_scale
#print axioms CollatzBasins.CarryCount.length_le
#print axioms CollatzBasins.CarryCount.length_ge
#print axioms CollatzBasins.CarryCount.length_diff
#print axioms CollatzBasins.CarryCount.carry_core
#print axioms CollatzBasins.CarryCount.abs_one_sub_le
#print axioms CollatzBasins.CarryCount.four_zpow_le
#print axioms CollatzBasins.CarryCount.carry_bound
#print axioms CollatzBasins.CarryCount.card_le_of_abs_le
#print axioms CollatzBasins.CarryCount.carry_count
#print axioms CollatzBasins.CarryCount.compared_bits_pos
#print axioms CollatzBasins.CarryCount.compared_bits_neg
#print axioms CollatzBasins.RawContraction.tr_next
#print axioms CollatzBasins.RawContraction.V_next
#print axioms CollatzBasins.RawContraction.entry_nonneg
#print axioms CollatzBasins.RawContraction.entry_ne_zero
#print axioms CollatzBasins.RawContraction.Ek_nonneg
#print axioms CollatzBasins.RawContraction.Dk_nonneg
#print axioms CollatzBasins.RawContraction.sum_entry
#print axioms CollatzBasins.RawContraction.kapply_two
#print axioms CollatzBasins.RawContraction.kapply_zero
#print axioms CollatzBasins.RawContraction.ite_le
#print axioms CollatzBasins.RawContraction.sub_markov
#print axioms CollatzBasins.RawContraction.exclusive
#print axioms CollatzBasins.RawContraction.transition
#print axioms CollatzBasins.RawContraction.step_bound
#print axioms CollatzBasins.RawContraction.F_pos
#print axioms CollatzBasins.RawContraction.F_rpow
#print axioms CollatzBasins.RawContraction.lam_nonneg
#print axioms CollatzBasins.RawContraction.lam_lt_one
#print axioms CollatzBasins.RawContraction.T_nonneg
#print axioms CollatzBasins.RawContraction.raw_contract
#print axioms CollatzBasins.PathBridge.two_dvd_three_pow_sub_one
#print axioms CollatzBasins.PathBridge.srel_parity
#print axioms CollatzBasins.PathBridge.two_mul_next
#print axioms CollatzBasins.PathBridge.srel_step
#print axioms CollatzBasins.PathBridge.st_zero
#print axioms CollatzBasins.PathBridge.st_succ
#print axioms CollatzBasins.PathBridge.srel_st
#print axioms CollatzBasins.PathBridge.pb_spec
#print axioms CollatzBasins.PathBridge.wt_nonneg
#print axioms CollatzBasins.PathBridge.sqrt_mass_zero_one
#print axioms CollatzBasins.PathBridge.kernel_eval
#print axioms CollatzBasins.PathBridge.bridge
#print axioms CollatzBasins.PathBridge.it_add
#print axioms CollatzBasins.PathBridge.it_smul
#print axioms CollatzBasins.PathBridge.kernel_iterate
#print axioms CollatzBasins.CarryRaw.st_succ_last
#print axioms CollatzBasins.CarryRaw.st_congr
#print axioms CollatzBasins.CarryRaw.inv3_pow_mul
#print axioms CollatzBasins.CarryRaw.srel_of_mod
#print axioms CollatzBasins.CarryRaw.appr_eq_of_dvd
#print axioms CollatzBasins.CarryRaw.toLat_of_lattice
#print axioms CollatzBasins.CarryRaw.tr_toLat
#print axioms CollatzBasins.CarryRaw.toLat_ne_zero
#print axioms CollatzBasins.CarryRaw.pbit_iter
#print axioms CollatzBasins.CarryRaw.tNext_cast
#print axioms CollatzBasins.CarryRaw.st_state
#print axioms CollatzBasins.CarryRaw.srel_start
#print axioms CollatzBasins.CarryRaw.state_common
#print axioms CollatzBasins.CarryRaw.V_nonneg
#print axioms CollatzBasins.CarryRaw.g_le_one
#print axioms CollatzBasins.CarryRaw.g_endpoint
#print axioms CollatzBasins.CarryRaw.raw_core
#print axioms CollatzBasins.CarryRaw.carry_raw_pos
#print axioms CollatzBasins.CarryRaw.carry_raw_neg
#print axioms CollatzBasins.CarryRaw.carry_raw
#print axioms CollatzBasins.OverlapModel.card_filter_mod
#print axioms CollatzBasins.OverlapModel.card_fiber
#print axioms CollatzBasins.OverlapModel.cast_natCast_pow
#print axioms CollatzBasins.OverlapModel.card_fiber2
#print axioms CollatzBasins.OverlapModel.isUnit_four_pow
#print axioms CollatzBasins.OverlapModel.cast_inv_of_unit
#print axioms CollatzBasins.OverlapModel.cast_cylinder
#print axioms CollatzBasins.OverlapModel.cyl_nonneg
#print axioms CollatzBasins.OverlapModel.H_nonneg
#print axioms CollatzBasins.OverlapModel.g_cast
#print axioms CollatzBasins.OverlapModel.g_eq_iff
#print axioms CollatzBasins.OverlapModel.card_pair
#print axioms CollatzBasins.OverlapModel.sum_cyl_mul_cyl
#print axioms CollatzBasins.OverlapModel.integ_overlap
#print axioms CollatzBasins.OverlapModel.cyl_mod
#print axioms CollatzBasins.OverlapModel.H_mod
#print axioms CollatzBasins.OverlapModel.sum_g_mod
#print axioms CollatzBasins.OverlapModel.integ_overlap_le
#print axioms CollatzBasins.OverlapModel.integ_sq_single
#print axioms CollatzBasins.OverlapModel.integ_sq_le_lengths
#print axioms CollatzBasins.OverlapModel.integ_sq_le
#print axioms CollatzBasins.OverlapModel.geom_tilted
#print axioms CollatzBasins.OverlapModel.sum_geom_le_one
#print axioms CollatzBasins.OverlapModel.tiltedProb_cons
#print axioms CollatzBasins.OverlapModel.tiltedProb_nonneg
#print axioms CollatzBasins.OverlapModel.sum_tiltedProb_le
#print axioms CollatzBasins.OverlapModel.sum_tiltedProb_le_lengths
#print axioms CollatzBasins.OverlapModel.integ_sq_le_uniform
#print axioms CollatzBasins.NearShift.three_dvd_four_pow_sub_one
#print axioms CollatzBasins.NearShift.cN_cast
#print axioms CollatzBasins.NearShift.isUnit_two_pow
#print axioms CollatzBasins.NearShift.numer_cast
#print axioms CollatzBasins.NearShift.Ypos_eq
#print axioms CollatzBasins.NearShift.Ypos_zmod
#print axioms CollatzBasins.NearShift.compatible_of_compat_le
#print axioms CollatzBasins.NearShift.Yneg_eq
#print axioms CollatzBasins.NearShift.Yneg_zmod
#print axioms CollatzBasins.NearShift.compatible_of_compat_ge
#print axioms CollatzBasins.NearShift.sum_eq_of_first_passage
#print axioms CollatzBasins.NearShift.class_bound
#print axioms CollatzBasins.NearShift.nearBound_nonneg
#print axioms CollatzBasins.NearShift.near_shift_core
#print axioms CollatzBasins.NearShift.near_shift
