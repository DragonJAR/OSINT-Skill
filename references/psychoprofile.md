# Psychoprofile Construction Reference

> **Part of:** OSINT Skill v2.6.0 by Jaime Restrepo — DragonJAR
> **Canonical location:** `references/psychoprofile.md`

Personality inference from public digital behavior. Use after SOCMINT collection has produced raw content (§18.15 in `references/people-investigation.md`): posts, transcripts, comments, timestamps, interaction patterns.

**Ethics gate (applies before any profiling):** psychoprofiling is inference, never diagnosis. Output is "behavioral pattern consistent with…", never "the subject IS…". Medicalized language (narcissist, sociopath, on-the-spectrum) is prohibited — it fabricates clinical authority from social-media reading. If the subject is a private individual, apply §47 proportionality: is a psychoprofile necessary for the stated investigation purpose?

---

## Data-Point Collection (before any inference)

Minimum viable inputs per dimension:

| Input class | What to harvest | Where |
|---|---|---|
| Posting cadence | Timestamps of posts/comments over ≥30 days | Any platform with visible timestamps |
| Language style | ≥10 writing samples (posts, comments, bios) | Platform-native text |
| Long-form speech | 3–5 video/audio transcripts | Video platforms, podcasts, streams |
| Interaction map | Who they reply to, who replies, ratio of broadcast vs conversation | Platform UI or archives |
| Self-presentation | Bio text, pinned content, avatar changes over time | Profile pages + Wayback |

**Stop-and-extract rule:** when you discover a content platform (YouTube channel, podcast, stream), STOP other collection and extract 3–5 transcripts immediately. Content gets deleted; "later" means "never". Transcript sources: platform-native captions, Whisper-class local transcription of downloaded audio.

**Source-priority ranking (signal density, highest first):**

1. Unedited long-form speech (stream VODs, podcast appearances) — production polish is low, self-monitoring drops
2. Video transcripts — planned but still verbal
3. Telegram/messaging-style posts — semi-private register
4. Forum comments — interactive register
5. Twitter/X posts — compressed, performative
6. LinkedIn — highest performativity, lowest signal; useful only for career facts

---

## MBTI-Style Dimensional Markers

Assess each dimension independently; never infer one dimension from another. Every marker cites the observable it came from.

### Extraversion vs Introversion (E/I)

| Observable | E lean | I lean |
|---|---|---|
| Reply-to-broadcast ratio | Mostly conversational replies | Mostly standalone broadcasts |
| Response latency | Replies within hours across platforms | Sparse, bursty replies |
| Collaborative content | Appears in others' tagged photos/videos, duets, collabs | Solo content dominates |
| Live interaction | Streams, live spaces, real-time threads | Scheduled/polished uploads |
| Language | We/our, direct address, exclamation density | I/my, qualified statements |

### Sensing vs Intuition (S/N)

| Observable | S lean | N lean |
|---|---|---|
| Content focus | Concrete events, procedures, how-tos | Patterns, concepts, implications |
| Vocabulary | Literal, specific nouns | Metaphor, analogy density |
| Temporal reference | Present/past specifics | Future speculation frequency |
| Reaction to novelty | Cites precedent | Drawn to hypotheticals |

### Thinking vs Feeling (T/F)

| Observable | T lean | F lean |
|---|---|---|
| Argument structure | Claim → evidence → conclusion | Story → value → people |
| Disagreement style | Attacks the claim | Signals relationship repair |
| Vocabulary | Efficiency, metrics, systems | Community, feelings, harmony |
| Emoji warmth | Low emoji density, functional | High emoji density, expressive |

### Judging vs Perceiving (J/P)

| Observable | J lean | P lean |
|---|---|
| Schedule regularity | Posts at consistent times/days | Irregular bursts |
| Project behavior | Announces → ships → announces | Announces → drifts → new announce |
| Content completeness | Edited, structured, lists | Stream-of-thought, edits rare |
| Planning language | Roadmaps, deadlines, milestones | Open-ended, exploratory |

### Big Five Fallback

When MBTI markers are insufficient (common for low-content subjects), map to Big Five domains, which tolerate partial assessment:

- **Openness:** variety of topics engaged, aesthetic content share
- **Conscientiousness:** schedule regularity, follow-through on announced plans, edit depth
- **Extraversion:** reply ratio, collaborative content, latency (reuse E/I table)
- **Agreeableness:** disagreement style, community language, cooperation signals
- **Neuroticism (emotional stability):** posting-frequency variance after negative events, deletion patterns, night-posting spikes — treat as the weakest, most context-dependent inference

---

## Writing-Style Quantification

Compute before interpreting; numbers keep the profile honest:

| Metric | How | What it indicates |
|---|---|---|
| Mean sentence length | words/sentence across ≥10 samples | Complexity register (baseline for the platform first) |
| Emoji density | emojis per 100 words | Affective expressiveness |
| Hedge-word frequency | "maybe", "I think", "sort of", "kind of" per 100 words | Assertiveness/uncertainty tolerance |
| First-person pronoun rate | I/my/me per 100 words | Self-focus (compare against platform baseline) |
| Exclamation/question ratio | `!` vs `?` counts | Broadcast vs engage orientation |
| Typo/pattern stability | consistent misspellings | Register authenticity; sudden shift = ghostwriter or account handover |

**Platform baselines are mandatory:** a LinkedIn post and a Discord message from the same person differ by register, not personality. Compare the subject only against their own baseline per platform.

---

## Values and Motivation Inference

Deduce values from actions, never from self-description:

- **Stated vs revealed:** bio says "privacy-focused" but the subject posts daily location-tagged stories — the revealed behavior wins; note the contradiction as a finding.
- **Time allocation:** what they consistently spend hours on (content depth proves investment; likes prove nothing).
- **Risk appetite:** platform choices, contentious-topic engagement, deletion behavior.
- **Affiliation signals:** repeated interaction circles, not follower lists.
- **Self-report floor:** values claimed in bios/interviews are hypotheses to test against behavior, never profile anchors.

---

## Confidence Levels (per dimension and overall)

| Level | Requirement |
|---|---|
| High | 10+ data points across ≥3 independent sources, markers consistent over ≥30 days |
| Medium | 5–9 data points, ≥2 sources, mostly consistent |
| Low/Tentative | <5 data points or single source — label explicitly, do not feed conclusions |

Contradictory markers within a dimension: report the contradiction (§42), do not average it away. A subject who is extraverted at work and introverted online is a finding, not noise.

---

## Output Format (per subject)

```text
PSYCHOPROFILE [subject id] — [date range of data]
Confidence: [overall level, weakest-dimension rule]
E/I: [lean] (confidence: [level]; markers: [top 3 observables with sources])
S/N: [lean] (...)
T/F: [lean] (...)
J/P: [lean] (...)
Writing style: [metrics table]
Values (revealed): [3-5 bullets, each with the behavioral evidence]
Contradictions: [stated vs revealed mismatches]
NOT included: [dimensions with insufficient data — say so]
```

**Integration:** feeds the Dossier Depth Score psychoprofile dimension (§57.3 in `references/investigation-protocols.md`, weight 0.15).
