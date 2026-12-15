# Formalization blueprint (not machine checked)

Goal: uniform bound on the primitive Fourier shell energy of the 3-adic Syracuse law. Keep the candidate chronological proof separate from public theorem claims. Definitions to formalize: finite residue probability vectors, Haar projections, geometric prefix laws, affine embeddings, normalized offsets, tilted probability, capped densities, historical maxima, dyadic first-crossing histories. Import Tao's quantitative L1 mixing as an explicitly named hypothesis until formalized.

| Node | Inputs | Obligation |
|---|---|---|
| Offset separation | fixed length, total and cylinder | spacing and cubic count |
| Geometric multiplicity | geometric amplitudes | weighted quadratic aggregation |
| Tilted aggregation | previous two, Haar scaling | cylinder L2 bound |
| Cap supremum | spacing, tail bound | O(m²) |
| Cap mixing | imported L1 mixing, projection, fractional moment | uniform cap approximation |
| Cap sum | cap supremum and mixing | summable primitive norms |
| Record and fractional maximum | tilted iid, Minkowski | uniform estimates |
| Late layer | tilted aggregation, fractional bound | integrate layer bound |
| Early and boundary | cap sum, record, projection | primitive L2 control |
| Late probability and density | Ville, prefix law, late layer | remaining histories |
| Main conclusion | all preceding nodes, Parseval | uniform squared norm |

An explicit upper bound in terms of the imported mixing constant K5 can be derived; K5 itself has not been numerically extracted. The Lean file supplies abstract signatures for the first three inequalities and an algebraic assembly theorem conditional on its input structure. All measure-theoretic and arithmetic proof obligations are still open in Lean. Pin a Lean/Mathlib toolchain, compile, and develop the finite definitions before extending the specification. No `sorry`-based result is presented as proved.
