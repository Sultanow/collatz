# Editorial integration notes (v12, proposed proof)

Apply these to the current Overleaf source after uploading the new section. The available local main.tex predates Sections 13.5–13.7; do not use it to replace the live file. The proposed rate still needs independent verification of the full proof chain.

## Abstract

Use `to $I\,dx$` for the limiting angular measure (a thin space before the differential). Replace the earlier open-rate description by the following, adjusting surrounding sentences to avoid repetition:

```latex
Under the same stopped-shell and overlap inputs, a real carry-potential argument on the reverse binary affine transfer yields a finite weighted collision moment $J_p$ for some $p>1$. It gives $|E_n-I|=O_A(n^{-A})$ for every $A>0$ and $H_2(n)=In+C+O_A(n^{-A})$. An exact first-return pressure certificate gives divergence for $p\geq5419/4000$; the optimal integrability threshold remains open. The new quantitative argument, like the stopped-shell input, remains subject to independent expert verification. No deterministic Collatz conclusion is claimed.
```

This corrects the distinction between the single-loop threshold $p_*=\log 3/\log(9/4)$ (about 1.354755646) and the finite pressure root (about 1.354749428). Use the exact symbol $p_*$ for the old numerical row; it does not denote the pressure root.

## Central status table

Replace the previous higher-moment/rate row and insert the following entries (the labels are from the supplied source files):

```latex
First-return pressure obstruction ($p\geq5419/4000$) & Exact finite certificate; Proposition~\ref{prop:moment-pressure}\\
Positive collision and maximum-tail criteria & Equivalent under the stated inputs; Theorem~\ref{thm:positive-tail-criteria}\\
Reverse binary Hellinger transfer; sparse-discordance reduction & Exact identities and sufficient reduction; Section~\ref{sec:reverse-partner}\\
Real carry potential and power-saving cylinder overlaps & New proof under independent review; Theorem~\ref{thm:carry-overlap-power}\\
Higher collision integrability and superpolynomial convergence & Conditional on the stated proof inputs; Corollary~\ref{cor:carry-superpolynomial}\\
Optimal integrability threshold; sharp convergence exponent & Open\\
```

Do not label the new analytic proof externally verified or machine-checked. Keep earlier exact numerical certificates distinct.

## Earlier research programme / Problem 13.7

Change the earlier higher-collision-integrability problem to the **optimal integrability threshold** (keep its existing LaTeX label for cross-references). The existence of some p>1 is now derived, subject to the verification of Corollary `cor:carry-superpolynomial`. Finding the supremum of admissible p, explicit constants, and a sharper rate remains open.

In Section 13.7, the paragraph after Proposition `prop:sparse-discordance` should end with:

```latex
The high- and zero-discordance estimates do not themselves control the intermediate sector. The subsequent real carry-potential argument in Section~\ref{sec:carry-potential} supplies the sparse-sector estimate and completes this sufficient overlap criterion, subject to independent verification.
```

The earlier finite diagnostics still do not prove an asymptotic rate; retain all such warnings. The discussion of sparse-sector rarity in the older subsections may remain as a chronological motivation if explicitly cross-referenced to the new proof. Change any residual statement that qualitative or quantitative convergence is open to the appropriate distinction: the proposed superpolynomial theorem follows under stated proof inputs; the exact optimal rate and exponential maximal Fourier-coefficient decay remain open. `w_j=2\cdot4^{-j}` is clearer than juxtaposition in the previous formulas.

## Blueprint corrections

- At odd translation the two bits are necessarily different. Under normalized Hellinger probability it is the *choice of direction* that has weight 1/2. The correct constant is sqrt(3)/2, not sqrt(3/2).
- Equal-bit runs at nonunit slope are not bounded in length by v2(3^q−1); that valuation bounds the number of admissible residues relative to the run length.
- The correct affine translation update is (3a u' + 3^b t − 3b)/2, with a,b in {0,1}.
- Small Hamming distance does not imply a projection onto low Walsh modes. The parity coding is nonlinear as a map from 2-adic residue to real numerator. No CRT-based independence or random-candidate survival assumption is used.
