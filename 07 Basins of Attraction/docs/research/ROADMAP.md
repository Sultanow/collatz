# Schlachtplan und roter Faden (Stand 26.11.2026, nach Entwurf v4n)

Die Sammelphase ist abgeschlossen. Diese Datei ist der rote Faden für alles Weitere. Sie wird bei
jedem Schritt aktualisiert (Spalte Status). Details stehen in den `STATUS.md` der Unterordner.

## Der rote Faden

Das Paper hat **eine** zentrale offene Kette. Unser Hebel ist ihr letztes Glied.

1. Die untere Schranke für die Mittel von `a h(a)` ist bewiesen (Theorem 3). Die obere Schranke folgt
   aus (UI) des Potentials der ungeraden Ziele (Proposition 15).
2. Das Momentenfenster `1 < p < 2` für (UI) ist scharf, sobald das Syracuse-Profil für alle `p < 2` in
   `L^p` liegt (Korollar 10).
3. Das folgt aus `sup E_n < ∞` (Conjecture 3).
4. Conjecture 3 folgt aus `Cor_n(g_d)` beschränkt (Conjecture 4).
5. Der Term `g_2` trägt 97–103 % der Zuwächse von `E_n` (Run L/N).

**Pilotziel:** `Cor_n(g_2) <= C` für alle `n`.

Seit v4j (noch nicht im Paper, mit `syracuse_lp.py` bis n = 13 exakt geprüft):

- `Cor_n(g_2) = Cor_n(y -> y + 1/2)`, bewiesen mit dem Argument von Lemma 11(b) und
  `f(2y+1) = 2 f(y + 1/2) - f_T(2y+1)`.
- Das Pilotziel lautet damit: **Die Differenz `S' - S` zweier unabhängiger Syracuse-Variablen hat im
  Punkt `1/2` eine beschränkte Dichte.**
- Exakt gilt `f_n(-1/2) = f_n(-1)/2`. Der langsame Anteil ist also das Singularitätenpaar `-1`,
  `-1/2` im Abstand `1/2`. Sein Beitrag fällt heuristisch mit `3^{-1} (3/2)^2 = 3/4` pro Stufe.

## Strang A: Conjecture 3 (Priorität 1)

| ID | Aufgabe | Ergebnis | braucht | Art | Status |
|---|---|---|---|---|---|
| A0 | `Cor(g_2) = Cor(y + 1/2)` und `f(-1/2) = f(-1)/2` aufschreiben. Das Pilotziel als Dichte von `S' - S` im Punkt `1/2` formulieren. | Lemma (Note Abschnitt 8) | – | Schreibtisch, ½ Tag | **erledigt** (Note Lemma 14, Dilatationsregeln; `y ± 1/2` ist kein Intertwiner) |
| A1 | Exakte **Renewal-Identität** (Vorschlag 7, Theorieteil): `Cor_n(g_d)` nach der ersten Annäherung des Walks an die Singularmenge zerlegen, mit den Gewichten `C_{k,r}(d)` (siehe A3) und den Werten `H_2(r)`. Gegen Run L prüfen. | Proposition: legt fest, **was** gezählt werden muss | – | Theorie und kleine Numerik | **erledigt** (Note Prop. 15, Kor. 16): `Cor_N(g_d)` = Regulärteil `F_d(N,0)` + Σ `F_d(N-r,r) H_2(r)`. Bootstrap: Pilotziel folgt aus `rho* < 44/15` (Dichte der Tiefe-k-Zustände an der Identitätsklasse) und beschränktem Regulärteil. |
| A2 | **Großabweichungs-Lemma** (Vorschlag 5): Höhenschranke (Prop. 19(c)) plus Chernoff für `\|A\| - k`. Annäherungen mit Zusatzpräzision `r >= beta_0 k` haben das Gewicht `(3/2)^k binom(m+k-1, k-1) 3^{-r}` mit `m = r log_2 3`, also exponentiell klein, sobald `beta_0 ≈ 2.70` (erste Rechnung). Rigoros mit expliziten Konstanten machen. | Lemma und Karte des Restgebiets `1 <= r < 3k` | A1 (Einbau) | Schreibtisch | **erledigt** (Note Lemma 17): `beta* = 2.7022`, mit a-priori-Schranke für `H_2` `beta** = 6.4188` |
| A3 | **Run O** (Vorschläge 1 und 4): exakte gewichtete Kongruenzzählungen `C_{k,r}(d) = 3^{k+r} P(\|A\|-\|B\| = d, S(B) ≡ g_d(S(A)) mod 3^{k+r})`. Rechnung per FFT auf `Z/3^M` mit einem Fourierparameter `theta` für die Länge; er trennt die Diagonale (`d = 0`) exakt ab. Für `M <= 17–18` auf dem Cluster; Meet-in-the-Middle für kleine `k` und große `r` (bis `M ≈ 40`). Frage: Fällt `C_{k,r}` gleichmäßig in `k` wie `3^{-r}`? Gibt es eine Kontraktionsungleichung in `k`? Vorschlag 6 (`r = 1, 2, 3`) läuft hier als Diagnosespalte mit. | Tabelle `C_{k,r}(2)`, Fits, Kandidaten-Ungleichung | A1 | Cluster (Run O) | **erledigt** (Job 169344, N ≤ 17): Trefferwerte gleichmäßig in k, t-Anteil ≤ Gleichverteilung, gewichtete Anti-Konzentration `c_2 ≈ 0,33`; Längenanteil wächst mit r (bis 7) |
| A4 | **Resonanz bei −1** (Vorschlag 3): Renormierungsoperator auf dem Orbit von `2y+1` (Abbildungen `2^e y + t`, `t` in `Z[1/2]`). Die `(1,1)`-Schleife (Gewicht 3/4) und das Paar `-1`, `-1/2` abspalten, dominante Moden bestimmen. Die beobachteten Raten (0,866 bei n = 20, Fit 0,78) quantitativ erklären. | Zerlegung „Resonanz + Rest“, Rate des Rests | A0 | Numerik, ggf. Cluster | teilweise: Resonanz-Mode mit Faktor 0,750 in der Klassenverteilung bestätigt; naive Ulam-Diskretisierung ungeeignet (s. Note) |
| **E1** | **Entscheidungspunkt:** Schließen Renewal (A1), Großabweichung (A2) und Zählung (A3)? | ja: A5; nein: Plan revidieren | A1–A4 | – | **Befund (23.11.):** Struktur bestätigt; alles bis auf den Regulärteil ist numerisch mit Reserve erfüllt. Offener Kern: Regulärteil = summierbare Gleichverteilung der Klassenverteilung (Mischung vom Tao-Typ). Entscheidung steht aus (siehe unten). |
| A5 | Bedingter Satz: `Cor_n(g_2) <= C` unter einer präzise formulierten Mischungshypothese `H(k, r)` für die abgeschnittenen Syracuse-Summen modulo `3^{k+r}` im Restgebiet `r < 3k`. | Satz (bedingt) | E1 | Theorie | **erledigt** (Paper v4k, Korollar 11: Anti-Konzentration `c_d < 1` plus beschränkter Regulärteil) |
| A6 | **Mehrskalen-Kontraktion** (Vorschlag 2): Blockoperatoren exakt berechnen und Kontraktionsfaktoren mit Intervallarithmetik zertifizieren. Kontrahieren müssen die **Inkremente** bzw. die Abweichung von der Gleichverteilung, nicht `E_n` selbst (das gegen 0,475 > 0 geht). Die Norm kommt aus A1/A4; Taos Proposition 1.14/1.17 dient als Ausgangspunkt. Ziel: `H(k, r)` beweisen. | Beweis von `H` (Ziel) | A5 | Theorie, Cluster | **Bestandsaufnahme 27.11. (v4o, Anhang F „What a proof needs“):** Zertifikat mit endlicher Präzision unmöglich, weil die Intertwiner dicht liegen (bewiesen: jede Klasse mod 3^m enthält einen; `intertwiner_density.py`); für den Regulärteil braucht die Kontraktion einen Mischungssatz. Summierbare Raten genügen, aber paarweise und punktweise; Taos L¹-Aussage scheitert an den Spitzen bei −1. Fehlendes Stück: Paar-Version von Taos Feinskalen-Mischung. **Entscheidung 27.11.:** bleibt offenes Problem im Paper, kein eigenes Projekt |
| A7 | Von `g_2` auf alle `g_d`: `v_3(d/2) = 0` analog; `v_3(d/2) >= 1` bringt Nähe zur Identität, also einen `H_2(v_3)`-Term. Daraus folgen Conjecture 4 für die `g_d`, Conjecture 3 und `L^p` für `p < 2`. | Satz | A6 | Theorie | leichter Teil erledigt (v4m: Kor. 11 für alle `g_d`, Kor. 12 für `E_n` selbst, Lemma 13 exakter `H_2(s)`-Term); Rest hängt an A6 |

**Abbruchkriterium Strang A:** Fällt `C_{k,r}` in Run O nicht gleichmäßig in `k` ab, ist Conjecture 4
in Frage zu stellen. Dann gilt: Numerik und Teilresultate (A0, A2, Prop. 19) sichern und Strang A
schließen.

### Einordnung der Ideen

| Vorschlag | Einordnung | Task |
|---|---|---|
| 1. Fourier mit Längenparameter | Sehr gut. Der Parameter `theta` trennt genau die Diagonale `A = B` ab, die sonst den Beitrag O(1) pro Tiefe liefert. Erste Wahl für die Numerik. | A3 |
| 2. Mehrskalen-Mischung | Richtig als Beweisweg, aber erst nach A1/A4. Es muss der Defekt kontrahieren, nicht die Energie. | A6 |
| 3. Resonanz −1 abspalten | Gut und konkret. Mit A0 ist die Resonanz das Paar `-1`, `-1/2`. Allein schließt das den Beweis nicht, weil der Rest noch die neutrale Identität und Gewichte bis 5/3 enthält. | A4 |
| 4. Meet-in-the-Middle für `X_A - X_B` | Zählt dieselben Größen wie 1. Gehört in denselben Run; MitM nur dort, wo die FFT nicht hinreicht. | A3 |
| 5. Seltene Bewertungsfolgen | Trägt. Erste Rechnung: `r >= 2.7 k` ist rigoros erledigbar, das harte Gebiet ist `1 <= r < 3k`. | A2 |
| 6. Feste Zusatzpräzision | **Nicht schwächer**: Die Schwierigkeit ist die Gleichmäßigkeit in `k`, und schon `r = 0` ist im Wesentlichen `Cor_k(g_2)` selbst. Nur als Diagnose verwenden. | A3 (Spalten) |
| 7. Renewal-Gleichung | Der richtige Rahmen; zuerst exakt herleiten. | A1 |

### Stand nach A0–A2 (22.11.2026, spät)

- Die schwierige Stelle ist jetzt der **Regulärteil** `F_2(N, 0)`, das Gewicht der Pfade, die der Identität nie nahe
  kommen. Der Resonanzteil braucht nur die grobe Schranke `rho* < 2,93` (numerisch ≤ 1,15).
- Lokal (N ≤ 13) konvergieren Regulärteil (Faktor ≈ 0,72) und Resonanzteil (≈ 0,76) einzeln schneller als
  `Cor_N(g_2)` (≈ 0,91). Die langsame Rate aus Run L ist eine Beinahe-Auslöschung. Run O auf dem Cluster (N ≤ 17)
  soll zeigen, ob die asymptotische Rate ≈ 3/4 ist.
- ~~Nächste Schreibtisch-Aufgabe vor E1: Regulärteil verstehen. Ist er monoton? Gibt es eine Rekursion, die ihn
  durch `rho` und sich selbst schließt?~~ Ergebnis (Note, Abschnitt „regular part“): keine schließende Rekursion
  gefunden; monoton nur für d = 2. Exakt gilt `Cor_{k+1}/Cor_k - 1 = Σ_c W(c)(nu_k(c) - 1/6)` über die sechs
  Klassen mod 3. Die Klassenverteilung zeigt die Resonanz bei −1 direkt: Überschuss in der Klasse von `2y+1` mit
  Faktor **0,750** pro Stufe (k = 8..13).
- Bootstrap jetzt in gewichteter Form (`c_d = (3/2) Σ_r sup_k rho(k,r) (5/27)^r < 1`), weil die Längenkongruenz
  `rho` mit r wachsen lassen kann (gemessen: höchstens 1,4).
- A4: Die naive Ulam-Diskretisierung sieht nur die Diffusion des Exponenten e (Spektrum `1/(5 - 4 cos(2πj/L))`)
  und verfehlt die Resonanz. A4/A6 müssen auf den Korrelationen (Observablen) arbeiten.

### Entscheidungspunkt E1 (Stand 23.11.2026, nach Run O bis N = 17)

Befund:

- **Trägt:** Zerlegung `Cor_N(g_2)` = Regulärteil + Resonanzteil (Prop. 15). Großabweichungen sind für `r ≥ 2,7 k`
  rigoros erledigt (Lemma 17). Die gewichtete Anti-Konzentration hält mit Reserve (`c_2 ≈ 0,33 < 1`; der t-Anteil
  liegt nie über der Gleichverteilung).
- **Offener Kern:** Der Regulärteil bzw. die summierbare Gleichverteilung der Klassenverteilung mod 3. Das ist eine
  Mischungsaussage vom Tao-Typ; Run O reduziert sie nicht weiter.
- **Korrektur:** Die Erwartung `E_∞ − E_n = O(n^B (3/4)^n)` aus Anhang F (v4j) ist zu revidieren. Die Resonanz-Mode
  3/4 ist bestätigt, aber Komponenten höherer Präzision relaxieren diffusiv (Zeitskala ~ 9^r), so dass die
  Konvergenz am Ende wohl langsamer als geometrisch ist. Die Beschränktheit ist davon nicht betroffen.

**Entscheidung (23.11.):** Option 1 + 3. A5 ist im Paper (v4k: Prop. 20, Kor. 11, Lemma 12, Run O, Tabelle 18; Ratenaussage korrigiert). A6 ist geparkt. Weiter mit den „low hanging fruits“, die harten Brocken danach (siehe „Reihenfolge ab 23.11.“).

Optionen (zur Dokumentation):

1. **A5 jetzt** (empfohlen): bedingten Satz sauber formulieren (Prop. 15, Kor. 16, Lemma 17 mit der Hypothese
   „Regulärteil beschränkt“) und bei D2 in einen kompakten Anhang F übernehmen; A6 als Langfristprojekt parken.
2. **A6 angehen:** zertifizierte Kontraktion auf den Korrelationen (nicht auf der Ulam-Diskretisierung), mit
   gesonderter Behandlung der diffusiven Exponenten-Richtung. Aufwand: Wochen bis Monate, Ausgang offen.
3. **Wechsel:** Strang A nach A5 schließen, weiter mit C1 (Halbwort-Kollisionsformel, Schreibtisch) und D
   (Kompaktierung für das Journal).

## Strang B: Fourier-Maximum (geparkt)

| ID | Aufgabe | Status |
|---|---|---|
| B1 | Transferoperator auf `theta = 2^k/3^n` (`theta -> 3 theta / 2^a`) für Taos `O(exp(-cn))`; numerisch `A n^{-1} 0.943^n` (Run M). Nur aufnehmen, falls A3/A6 Werkzeuge liefern. | geparkt |

## Strang C: Zyklus-Paket (Abschnitt 5)

| ID | Aufgabe | Ergebnis | braucht | Art | Status |
|---|---|---|---|---|---|
| C1 | **Halbwort-Kollisionsformel:** Für gerade `l, k` und `P = 2^{l/2} + 3^{k/2}` reduziert `2^{l/2} ≡ -3^{k/2} (mod P)` die Bedingung `P \| z_3(B_1 B_2)` auf eine (bei ungleichen Halbtypen verdrehte) Kongruenz zwischen `z_3(B_1)` und `z_3(B_2)`. Weil die Halbwort-Zähler von der Größe `P` sind, ist sie fast eine Gleichung, und fast nur die Diagonale `B'B'` überlebt. Ziel: exakte Formel, Vergleich mit den Faktoren 0,61 (`D > 0`) und 1,40 (`D < 0`) aus Run J. | Lemma für Abschnitt 4 | – | Schreibtisch, Run-J-Daten | **erledigt** (v4l, Lemma 2; Defizit für D > 0: leerer Null-Slot + lokale Faktoren bei 2 und 3, Rest 0,86; D < 0: konstante Zählungen je Nullenzahl, S-Einheiten) |
| C2 | **Meet-in-the-Middle-Zykluszählung (Run P):** Paritätswort halbieren, `z_3` modulo `2^l - 3^k` über Hash-Tabellen der Hälften abgleichen (C++/MPI). Ziel: Wortlänge 60–70 statt 40. Zuerst eine Laufzeitprobe bei `l = 48`. | erweiterter Zensus | C1 (Deutung), Cluster frei | Cluster | **erledigt** (26.11.): ein Prozess je Typ, Abgleich über einen Hash der Reste; l ≤ 40 identisch mit Run A; Clusterlauf l = 41..66 in 46 Kernstunden: 199 neue primitive Zyklen (1296 für l ≤ 66) gegen 274 erwartete, darunter die drei bekannten (3x+23, zweimal 3x+29 bei 65/41); keine neuen Zyklen von 3x±1, 3x+5, 3x+13. Das Verhältnis beobachtet/erwartet fällt von 0,95 (l ≤ 40) auf 0,71 (l = 41..66, Typen mit E ≥ 1) |
| C3 | Abschnitt 5: Lemma und Tabelle ergänzen; Problem 1 und Outlook (3) anpassen. | Paper | C1, C2 | Schreiben | **erledigt** (v4l: Lemma 2; v4n: Prop. 2 und 3 bis l = 66, Run P im Text, OEIS- und Run-D-Abgleich bis 66, Absatz „A birthday factor“ mit Gl. (10), Problem 1 und Outlook (3), (4) erweitert, Abbildung 1 bis 66). Neuer Befund: Der wachsende Fehlbetrag der Heuristik ist größtenteils ein Geburtstagseffekt (die k ungeraden Glieder eines Zyklus sind verschieden); Faktor exp(−k²·\|2^{l/k}−3\|/(α e)) je Teiler e, α = 6 aus l ≤ 40, sagt für l = 41..66 163,4 statt 206,3 voraus (146 beobachtet). Offen: Herleitung von α, gerade Typen mit D > 0 (0,86), Block l = 49..56 (0,65) |

## Strang D: Kompaktierung und Journal (nach E1)

| ID | Aufgabe | Status |
|---|---|---|
| D1 | Inventar aller Aussagen (bewiesen/bedingt/numerisch) mit Seitenkosten; Entwurf v4j hat 87 Seiten | **erledigt** (v4m, 94 S.; nachgeführt in v4n, 96 S.): `inventory/INVENTAR.md`, reproduzierbar mit `inventory/inventory.py`; Status in `inventory/status.csv` |
| D2 | Auswahl Haupttext / Anhang / research notes. Anhang F auf den Kern eindampfen (Lemma 9, 10, Prop. 16, 17, 19(b), Kor. 10, Conj. 3, 4; seit v4k/v4m dazu Prop. 20 und Kor. 12), den Rest in `syracuse_lp_note`. Größter Hebel laut D1: Anhang D (22 S.) auf die Kette Prop. 8 → Kor. 7 → Prop. 14/15 | **erledigt** (v4p, 27.11.): Anhang D auf die Kette (Bem. 7, 11 als Lemmata; Rest in `tail_programme/`), Anhang F auf den Kern (Rest in `syracuse_lp_note`), Bemerkungen gestrafft, Reproduktionstabelle in die README; 96 → 85 S. |
| D3 | Zielzeitschrift und Seitenbudget festlegen | teilweise: **Entscheidung 24.11.:** kein Teilen des Papers; der Umfang darf wachsen (voraussichtlich unter 100 S.). Ausgelagert wird nur, was die Lesbarkeit verbessert. **29.11.:** Journal-Note (max. 10 S.) mit dem stärksten Resultat (Theorem 1, Prädezessor-Potential, Klassendichten, Numerik) für *Comptes Rendus Mathématique* entworfen: `docs/journal/crmath` (8 S.); Ausweichoption Proc. AMS (bis 15 S.). Offen: Klasse der Zeitschrift, Einreichung |
| D4 | Konsistenzdurchlauf: Nummerierung, Runs- und Reproduktionstabelle, Abstract, Lean-Hinweis; ~~Ratenaussage `O(n^B (3/4)^n)` in Anhang F revidieren~~ (erledigt in v4k) | **erledigt** (v4q, 27.11.): Tao-Gleichungsnummern einheitlich nach der Zeitschriftenfassung ((1.18)/(1.19) korrigiert); Tao-Eintrag mit Hinweis auf den Fehler in Abschnitt 6 und die Korrektur in arXiv v7 (Mazur/Tao, Juli 2026; GGM nutzt schon das unkritische Fenster C_A³ log n); Allikvere v2; Preprint-Status geprüft (keiner in einer Zeitschrift); Titel Anhang D; Beitragszeilen; keine fest kodierten Nummern |

## Reihenfolge

1. ~~**Jetzt:** A0 (aufschreiben), A1 und A2 (Schreibtisch), Skript für Run O mit lokalem Test bis `M = 12`.~~ erledigt (lokal bis N = 13)
2. ~~**Cluster:** Run O (A3); parallel A4 numerisch.~~ erledigt (Job 169344; Klassenverteilung, Ulam-Spektrum)
3. **E1:** entscheiden, A5/A6 oder Revision.
4. **Parallel, wenn Luft ist:** C1 (Schreibtisch); C2, wenn der Cluster frei ist.
5. **Danach:** D1–D4, Journal-Version.

## Reihenfolge ab 23.11.2026

Leichte Früchte zuerst:

1. ~~**C1** Halbwort-Kollisionsformel (Schreibtisch, Run-J-Daten): Lemma für Abschnitt 4.~~ erledigt (v4l)
2. ~~**A7-leicht** Korollar 11 auf alle `g_d` und auf `E_n` selbst erweitern (bedingt). Dabei `v_3(d/2) >= 1`
   (Start nahe der Identität) sauber behandeln.~~ erledigt (v4m). Befund: Für `E_n` selbst (Start in der Mischung
   der `g_d`) entfällt die Fallunterscheidung; `c_E = 0.32`, Regulärteil der Energie monoton fallend (N <= 13).
   Die punktweise Schranke `Cor_N(g_d) <= H_2(v_3(d/2))` ist falsch (max. Quotient 1.08 bei N = 15, sehr große `|d|`),
   eine gleichmäßige Schranke `C H_2(v_3(d/2))` passt zu den Daten.
3. ~~**D1** Inventar aller Aussagen mit Status und Seitenkosten (Vorbereitung der Kompaktierung).~~ erledigt
   (`inventory/INVENTAR.md`). Befund: 94 S., davon Haupttext 42, Anhänge 48; Anhang D, Abschnitt 6, Anhang F
   und Anhang C tragen 68 %. Realistisch ohne Ergebnisverlust: rund 70–80 S. (Szenarien im Inventar).
4. ~~**C2** Meet-in-the-Middle-Zykluszensus (Run P, Cluster; mittlerer Aufwand).~~ erledigt (26.11., Job 170847):
   Zensus bis l = 66, `results/run_P/`. Nächster Schritt C3 (Abschnitt 4/5: Prop. 2 und 3, Abbildung 1, Problem 1;
   der wachsende Fehlbetrag gegenüber der Heuristik ist ein neuer Befund für Problem 1).
5. ~~**C3** Run P ins Paper (Prop. 2 und 3, Abbildung 1, Problem 1).~~ erledigt (v4n, 96 S.). Befund: Ein
   Geburtstagsfaktor (die k ungeraden Glieder eines Zyklus sind verschieden, typische Größe M_e = e/|2^{l/k}−3|)
   erklärt den wachsenden Fehlbetrag größtenteils; mit α = 6 aus l ≤ 40 außerhalb der Stichprobe bestätigt
   (Devianz 125,5 → 99,8; insgesamt 1296,7 erwartet gegen 1296 beobachtet). `C/heuristic_P.py`.

Harte Brocken danach:

6. ~~**A6** Mischung der Klassenverteilung, also der Regulärteil (zertifizierte Kontraktion auf den Korrelationen).~~
7. ~~**B1** Fourier-Maximum (Transferoperator auf `theta`).~~ **Entscheidung 27.11.:** A6 und B1 bleiben offene Probleme
   im Paper (v4o, Absatz „What a proof needs“ in Anhang F: Zertifikat mit endlicher Präzision unmöglich, fehlend ist
   eine Paar-Version von Taos Feinskalen-Mischung; exponentieller Abfall nach Tao Remark 1.15 offen). Weiter mit D2–D4.
8. **D2–D4** Kompaktierung und Journal-Version. ~~D2~~ erledigt (v4p, 85 S.); ~~D4~~ erledigt (v4q); D3: Note für Comptes Rendus Mathématique entworfen (`docs/journal/crmath`), Einreichung offen.

## Runs (vergeben und geplant)

| Run | Inhalt | Status |
|---|---|---|
| L, M, N | exaktes Gesetz bis n = 20; Monte Carlo Fourier bis n = 80; logarithmische Karte bis n = 15 | im Paper (v4j) |
| O | Trefferwerte `w_d(k, r)`, First-hit-Zerlegung, Klassenverteilung (lokal N ≤ 13, Cluster N ≤ 17, Job 169344); alle `d` und Energie-Walk (lokal N ≤ 13, `energy_renewal.py`) | im Paper (v4k, Tabelle 18; v4m) |
| P | Meet-in-the-Middle-Zykluszensus (C2): `mitm_census.cpp`, `slurm/run_P.sbatch`; Heuristik mit Geburtstagsfaktor: `heuristic_P.py` | im Paper (v4n): l = 41..66 (Job 170847, 46 Kernstunden), `results/run_P/` |
