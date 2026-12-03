# Strategic Assessment Reference

> **Part of:** OSINT Skill v2.7.0 by Jaime Restrepo — DragonJAR
> **Canonical location:** `references/strategic-assessment.md`

Interpretive assessment of multi-actor events (conflicts, sanctions, corporate wars, political crises, "what does X mean for Y"). Use AFTER collection is done — the failure mode here is "wrong framework", not "missing data". Feeds §56 (Analytic Standards) judgments; all likelihood language comes from §56.1.

**Trigger examples:** "what does this sanction package mean", "who benefits from this merger", "assess the geopolitical impact of…", "game out the next six months of…".

---

## Fact Classes (never mix them)

| Class | Rule |
|---|---|
| Hard fact | Independently verifiable record (filing, satellite imagery, registry entry) — cite directly |
| Reported claim | A source asserts it — cite the source, not the fact ("per Reuters", not as truth) |
| Analysis | Your synthesis — tag with the §56.1 likelihood ladder |
| Framework | The interpretive model you're applying — name it explicitly ("using a 4-layer stakeholder model") |

Citation rule: **cite the number, never absorb the news article's narrative.** If a wire story says "crippling sanctions", extract the actual trade figures and let the reader decide what crippling means.

---

## Stakeholder Scan (four layers)

1. **Participants** — actors directly in the event.
2. **Directly affected** — counterparties, adjacent states, competitors, dependents.
3. **Indirect beneficiaries** — who gains regardless of outcome (insurers, arms suppliers, arbitrageurs, political opportunists).
4. **Latent influencers** — actors with unexercised leverage (regulators, lenders, transit states, standards bodies).

Completeness check: **"who is conspicuously silent?"** Silence is data only when coverage was actually observed: name the channels searched, dates, and whether the actor could reasonably respond there. If coverage is absent or incomplete, record "not observable" rather than interpreting silence.

---

## Player Profiles

Per stakeholder: stated objectives vs. real objectives (inferred from revealed behavior — what they actually spend/position, not what they declare). Contrast table:

| Player | Stated objective | Revealed objective | Gap significance |
|---|---|---|---|
| … | … | … | small / large (large gaps = deception or internal conflict) |

Distinguish **rule-change** moves (alter the game's mechanics: treaties, standards, tariffs) from **score-change** moves (win under existing rules). Rule-changes matter more long-term and are easier to miss.

---

## n×n Interaction Matrix

Build a matrix where each cell answers "what is row-player calculating about column-player?" Blank cells are your search targets — a blank cell means you have not looked, not that nothing exists.

| ↓ calculates about → | A | B | C |
|---|---|---|---|
| A | — | ? | ? |
| B | ? | — | ? |
| C | ? | ? | — |

Mark each cell: known / inferred / not observable / N/A. "Not observable" means the available coverage cannot reveal the calculation; "N/A" means the cell does not apply. Neither is evidence of absence. Record coverage per row/column. Do not force a target fill percentage; return to Phase 1 only for material blanks where collection is feasible and authorized.

---

## System Dynamics

- **Positive feedback loops:** identify escalating loops (sanctions → evasion industries → more sanctions). Name the loop's governor (what breaks it).
- **Reversibility classes:** classify each possible move as reversible (trade flows), partially reversible (investment, trust), or irreversible (loss of life, infrastructure destruction, disclosure). Irreversible moves carry the highest analytic weight.
- **Time horizons:** actors play different clocks (electoral cycles vs generational strategy). State each player's horizon; a move that looks irrational on your clock is rational on theirs.

---

## Scenario Projections (2–4 scenarios)

Per scenario:
- Narrative (2–3 sentences)
- Trigger conditions (observable)
- Decision nodes (where actors' choices diverge)
- Probability (§56.1 ladder — never bare percentages)
- **Watch signals:** the specific observable indicators that would increase/decrease support, with named sources to monitor (e.g. "watch the shipping-insurance premium feed; a >2× spike would support escalation")
- Early-warning source: which feed/registry/market reports it FIRST

**People/dossier limit:** shell-company, fraud, compromise, or unusual digital-signal patterns in a person investigation are hypotheses, not findings of intent. State the alternative explanations (legitimate corporate structure, career change, shared infrastructure, account migration, public-record error) and the evidence needed to discriminate. Use "consistent with", "may indicate", or a §56.1 likelihood with confidence recorded separately; never "proves", "is a shell", or "is fraudulent" without direct, independently verified evidence.

## Prediction Matrix Deliverable

| Likely next move | Timeline | Alternative scenario (§56.1 likelihood + separate confidence) | Supporting signal | Refuting signal | Monitor at |
|---|---|---|---|---|---|
| … | … | … | … | … | … |

---

## Anti-Patterns (extend §56.7)

- **Framework absorption:** accepting the source's causal story with its data.
- **Mirror-imaging:** assuming the adversary prices outcomes as you would.
- **Single-clock error:** judging a generational strategy by an electoral-cycle yardstick.
- **Silent-actor overreach:** treating missing public activity as strategic silence without observed channel coverage and dates.
- **Completeness theater:** a full matrix where every cell was filled from one think-tank piece (source laundering, §56.6 independence test).
- **Intent collapse:** turning shell/fraud/digital-signal hypotheses into conclusions without direct evidence and competing explanations.

**Report template hook:** scenarios + prediction matrix land in the deliverable's "Assessment" section (§56.2 taxonomy); the watch-signal table is the monitoring hand-off to the user.
