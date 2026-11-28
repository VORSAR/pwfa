# One retrieval run with a second-harmonic term

On 2026-11-29 the owner directed that four approaches to one-run correction be tried in parallel branches and compared. This page is the branch `experiment/second-harmonic-term`. It follows the shared protocol and freezes its own arms here before any of them is run. [Shared protocol](parallel-one-run-branches.md) · [Literature and Lean evaluation](../research/one-run-correction-in-the-literature.md)

**This is an authorized experiment. It is not a design change.** The second-harmonic term is not part of the recovered design. The gain law in ADR-093 carries the factor ¼, and the new arms use larger gains. Nothing on this page adopts the term or a larger gain. [Gain law](../decisions/ADR-093.md) · [Learned field](../decisions/ADR-128.md) · [Learned lag](../decisions/ADR-129.md)

One run at learned gain ¼ returned every presented bit unchanged, flips included. Lean showed why for one bit among held neighbours: the learned pull vanishes at ±90°, so a wrong bit sits on a tipping point. The literature adds that a finished word has no isolated resting state under this interaction. The published remedy is a second-harmonic pull that gives each bit two firm positions half a turn apart. The same Lean file shows that this pull carries no evidence, that it only resists a wrong bit leaving its position, and that it holds the bit when it is too strong. On its own the term cannot speed correction, so it is paired with a larger learned gain. [One-run results](one-run-recall-at-the-comparison-alphabet.md#results-at-t40) · [Lean statements](../../scripts/experiments/bit-among-fixed-neighbours.lean)

## Frozen protocol

**The added term.** Let $\theta_i$ be the angle of site $i$, $M$ the held memory, $N=128$ the number of sites and $g$ the learned gain. Let $B$ be the sixteen bit centers of the encoder grid. For a bit center $i$ the retrieval velocity becomes

$$
\dot\theta_i=\frac{g}{N}\left[\sum_{j=1}^{N}M_{ij}\sin(\theta_j-\theta_i)+\epsilon\sum_{j\in B,\ j\neq i}\sin 2(\theta_j-\theta_i)\right].
$$

Every other site keeps the first sum alone. The second sum runs over the other fifteen bit centers. All sixteen centers take part, whether their bit was presented or omitted. Shoulder sites and background sites neither feel the term nor exert it. Stored pair values lie in $[-1,1]$, so $\epsilon$ is in the same units as the memory. Write $c=15\epsilon$ for the total strength on one bit. [Encoder and integration settings](first-trained-recall.md#protocol-fixed-before-observing-predictions)

**Arms.** One control and five new arms, named before running.

| Arm | Learned gain | $15\epsilon$ | Steps per time unit, primary and refined |
|---|---:|---:|---:|
| `control` | ¼ | 0 | 20 and 40 |
| `gain-4` | 4 | 0 | 320 and 640 |
| `gain-4-quarter` | 4 | ¼ | 320 and 640 |
| `gain-4-one` | 4 | 1 | 320 and 640 |
| `gain-16-quarter` | 16 | ¼ | 1280 and 2560 |
| `gain-16-one` | 16 | 1 | 1280 and 2560 |

The control is the present design and must reproduce the archived predictions byte for byte. The `gain-4` arm has no added term. It is the reference within this branch for the effect of the term at equal gain. No arm at gain 16 lacks the term. [Archived control, original library](first-recall/steps-20/structural-off) · [Second library](queried-bit-recall/replication/steps-20)

**Everything else stays as in the present design.** Train one held matrix from the four clamped prepared words with equal episode weights of ¼. Use the ±90° bit phases. Retrieve with structural strength zero and zero learned lag on the origin-aligned 16×8 grid. Release the cue at time zero and integrate with the existing midpoint step. Decode at $t=40$ relative to the simultaneous origin with the existing dead band. Use the one-run readout only. The sixteen-run hidden-bit readout is not run. [Held training](held-word-training.md#protocol-fixed-before-running-the-held-arm) · [Episode weights](../decisions/ADR-124.md) · [Bit phases](../decisions/ADR-118.md)

**Numerics.** The steps per time unit are 80 times the gain at the primary size and 160 times the gain at the refined size. Gain times step is then 0.0125 and 0.00625 in every arm, its values in the archived runs. Every symbol must agree between the two sizes. A disagreement is listed symbol by symbol, and the arm is then labelled as not numerically confirmed. Selection still uses the primary step, as the shared rule states.

**Inputs and endpoint.** Use the two development libraries with their existing 16 corrupted cues and four clean probes each. Retrieval receives visible symbols only. The primary endpoint is exact words out of all 16 scheduled cues. For every arm report coverage, initially correct bits retained, flips corrected, omitted bits recovered, exact clean probes and the weakest anchored score among the decoded positions. For every arm also count the flipped bits that still read as presented at $t=40$, beside the same count for the arm without the term at the same gain. Count unresolved and failed answers as misses. Show the Hopfield and nearest-word references on the same cues. [Original library](first-recall/schedule.tsv) · [Second library](queried-bit-recall/replication/schedule.tsv) · [Scoring rule](../decisions/ADR-122.md) · [Comparator](../decisions/ADR-133.md)

**Selection and confirmation.** Among the five new arms select the one with the most exact words summed over the two development libraries at the primary step. Break a tie in favour of the lower gain, then the smaller $\epsilon$. Run the third library once with the selected arm, at both step sizes, and report that result as the headline figure. If the selected arm has $\epsilon=0$, the headline says that the term gave no improvement. Run no setting outside the six named arms. Change nothing after seeing results. The held-out benchmark stays untouched. [Third library](third-library/schedule.tsv)

**Run cost, stated in advance.** The dense simulator took 13 seconds for the 20 cues of one library at 40 steps per unit in a replay of an archived run. Cost grows in proportion to the steps. The costliest run, gain 16 at the refined size, should take about 14 minutes per library, and all five new arms on both libraries about two hours of processor time. Every arm is expected to finish and none will be dropped. Arms may run as separate processes at the same time. An interrupted run is restarted unchanged.

**Records.** Archive the predictions of every new arm at both step sizes, with its clean probes and weakest anchored score, under `docs/experiments/second-harmonic-term/`. Record negative and partial results in full.

**What Lean must state before the simulator is changed.** A new file states, as exact identities for a displacement $u$ in the manner of `toward_position`:

- A background site at 0° exerts no second-harmonic pull on a bit at ±90°. Displaced by $u$, the bit's velocity toward its position is $-\sin u\cdot 2\cos u$, so it moves further away on either side.
- Two bit centers at ±90° exert no second-harmonic pull on each other. Displaced by $u$, the bit's velocity toward its position is $\sin u\cdot 2\cos u$, so it returns.
- With $m$ held centers and $n$ background sites, a term over every site has total strength $\epsilon(m-n)$ in place of $c$.
- The term is unchanged when every bit center turns by a common angle.
- The product form the simulator computes and the doubled-angle form of the separate calculation both equal the sum above.

Every statement must depend only on `propext`, `Classical.choice` and `Quot.sound`.

## Bounded internal review

On 2026-11-29, against `f2f5eaa`, the assistant, acting as internal reviewer, closed the following findings in the design before implementation. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

- **SH-01, placement.** A term over every site would not give a bit two firm positions. A bit at ±90° feels no second-harmonic pull from a background site at 0°, but that balance is unstable. Between two bit centers at ±90° the balance is stable. A full cue has 15 other centers against 80 background sites. Apply the term between the sixteen bit centers only. State both balances in Lean, with the count for a term over every site. Check in the executable that the term leaves the velocity of every other site unchanged.
- **SH-02, what the term leaves free.** The term depends on differences between bit centers only. Turning all sixteen by a common angle leaves it unchanged, and the readout is taken relative to the origin. On its own the term cannot hold a word in place relative to the origin. An omitted center starts at 0°. There it acts on a presented bit as a background site would, and its own balance is unstable on both sides. Claim no resting state from the identities, which follow no trajectory. Treat clean probes, coverage and the weakest anchored score as outcomes and report them for every arm.
- **SH-03, strength.** A term that is too strong holds a wrong bit. With the other centers held, `second_harmonic_can_freeze` shows that a wrong bit displaced by $u$ returns to its wrong position whenever its evidence is weaker than $2c\cos u$. Between presented centers each stored value is a mean of four products of ±1, so the evidence is a multiple of ½. In that idealisation $c=¼$ holds a wrong bit only when its evidence is zero, and $c=1$ holds one whose opposing evidence is below 2. Keep both strengths as named. The bound leaves out shoulders, background and the motion of the other bits, and it predicts no count. Report the flips still read as presented in each arm beside the arm without the term at equal gain.
- **SH-04, attribution.** Every new arm raises the gain, and four of them also add the term. Only the comparison at gain 4 separates the two. Report the effect of the term as the gain-4 arms with the term against the `gain-4` arm, paired by cue ID. At gain 16 attribute any difference from the control to the gain and the term together.
- **SH-05, numerics.** The gain multiplies the added term as well as the learned term. With structural strength zero the gain still acts as a clock, so an arm at gain 16 reads the gain-4 trajectory of the same strength at four times the time. Tie the step to the gain as the shared protocol requires. The added term changes a center's velocity by at most $2gc/N$ per radian, against a bound of $g$ for the learned term, so it calls for no shorter step. Check in the executable that one step at gain 4 and step 1/320 equals one step at gain ¼ and step 1/20. Require agreement of every symbol between step sizes. Reproduce every symbol of the new arms with a separately written calculation that never forms the matrix.
- **SH-06, unchanged control and a closed set of arms.** Give the new parameters defaults that leave every existing mode unchanged, and skip the term entirely when $\epsilon=0$. The control arm, run through the new mode, must reproduce the archived one-run predictions and clean probes byte for byte on both libraries at both step sizes. The new mode accepts only the six named arms with their two step counts. The run cost is stated above, and no arm is dropped after results are seen.
- **SH-07, inputs, selection and confirmation.** The term reads the sixteen grid positions of the encoder, which are the same for every cue. It never reads a symbol, a target or a corruption label. Keep targets with the scorer and count all scheduled cues. Both development libraries informed the choice of approach, so fix the arms, the selection rule and the tie-break before running. Run the third library once with the selected arm and treat every figure as a development result.

This scope authorizes the five new arms and one confirmation run. Adopting the term, or a learned gain other than ¼, is a separate owner decision. [Mission criterion](../decisions/ADR-100.md)

**Post-implementation check.** The Lean file compiles with warnings treated as errors and contains no admitted proof. Its thirteen statements depend only on the three standard axioms. The simulator's controls pass both compiled and interpreted. They cover SH-01, SH-05 and SH-06: the term vanishes on a prepared word and on a prepared cue, a displaced center returns at the expected rate, no other site changes speed, a zero strength reproduces the learned field exactly, and one step at gain 4 equals one step at gain ¼ with sixteen times the step. Five deliberate faults in the term were each caught by a control: a wrong sign, a missing gain, a missing division by fifteen, a shifted site and a first harmonic in place of the second. Run through the new mode, the control arm reproduced the archived one-run predictions and clean probes byte for byte on both libraries at both step sizes. Four earlier modes, replayed at step 0.05, also reproduced their archives byte for byte. No new arm had been run when this check was made. [Lean statements](../../scripts/experiments/second-harmonic-placement.lean) · [Simulator](../../scripts/experiments/first-trained-recall.lean)
