# Strategic Assessment Reference

> **Part of:** OSINT Skill v2.6.0 by Jaime Restrepo — DragonJAR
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

Completeness check: **"who is conspicuously silent?"** — silence from an actor with obvious stakes is itself data.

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

Mark each cell: known / inferred / blank. A finished matrix with <50% filled is a collection failure — go back to Phase 1 with the specific blanks as search queries.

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
- **Watch signals:** the specific observable indicators that confirm/refute this scenario, with named sources to monitor (e.g. "watch the shipping-insurance premium feed; a >2× spike confirms escalation")
- Early-warning source: which feed/registry/market reports it FIRST

## Prediction Matrix Deliverable

| Likely next move | Timeline | Alternative scenario (probability) | Confirming signal | Refuting signal | Monitor at |
|---|---|---|---|---|---|
| … | … | … | … | … | … |

---

## Anti-Patterns (extend §56.7)

- **Framework absorption:** accepting the source's causal story with its data.
- **Mirror-imaging:** assuming the adversary prices outcomes as you would.
- **Single-clock error:** judging a generational strategy by an electoral-cycle yardstick.
- **Silent-actor blindness:** ignoring layer-4 actors because they did nothing visible.
- **Completeness theater:** a full matrix where every cell was filled from one think-tank piece (source laundering, §56.6 independence test).

**Report template hook:** scenarios + prediction matrix land in the deliverable's "Assessment" section (§56.2 taxonomy); the watch-signal table is the monitoring hand-off to the user.
