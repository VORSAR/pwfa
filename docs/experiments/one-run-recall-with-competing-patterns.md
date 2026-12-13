# One retrieval run with competing patterns

On 2026-11-29 the owner directed that three ways of storing the words be tested in parallel branches under one shared protocol, and on 2026-12-13 directed that the work resume. This page belongs to the branch `experiment/pattern-competition`. The shared protocol fixes the inputs, the retrieval, the endpoint, the controls, the numerics, the selection rule and the confirmation library. This page freezes what this branch changes, and its arms, before anything is run. [Shared protocol](parallel-storage-branches.md) · [Storage rules and Lean evaluation](../research/storage-rules-for-recall.md)

**This is an authorized experiment. It is not a design change.** The signed pair statistic, the equal episode weights and the learned retrieval field stay in force. The arms below replace the equal episode weights during retrieval for the length of this experiment only. Adopting any of it is a separate owner decision. [Pair statistic](../decisions/ADR-123.md) · [Episode weights](../decisions/ADR-124.md) · [Learned field](../decisions/ADR-128.md)

## Resume here

- **State on 2026-12-13.** The protocol is frozen at `ba98292`. The Lean statements, the new simulator mode and the static reference are implemented, and the post-implementation check below is recorded. The shared controls at gains ¼, 1 and 4 and the nine power-one replays are archived for the three development libraries. The `gain-16` control was still running when this was written. No new arm has been run.
- **Next step.** Run the six arms at both step sizes and the replay with the explicit matrix at the primary step, on the three development libraries. Finish and archive `gain-16`. Score every folder with the scorer and the tally, compare the step sizes with `--differences`, and fill in the results.
- **After that, in order.** Commit the selection. Only then run the fourth library once. Write up, dispatch the Lean workflow and record the run.
- **Not to be touched.** `docs/experiments/fourth-library/` before the selection is committed and pushed. Any arm, power, gain, step or readout outside the tables below.
- **Build.** Use a folder of your own, as in `run_dir=$(mktemp -d)`, never a shared one. See "Shared build path" under the post-implementation check.

## The change to the memory

Held training turns each of the four words into one **episode summary**: the signed pair alignment of ADR-123 between every two sites of the word's prepared field. Write $\xi^\mu_j$ for the unit phase of site $j$ in the prepared field of word $\mu$. The summary of that episode is

$$
M^\mu_{ij}=\operatorname{Re}\left(\overline{\xi^\mu_i}\,\xi^\mu_j\right).
$$

**The present memory** averages the four summaries once, with equal weights of ¼, and keeps only the average: $M=\tfrac14\sum_\mu M^\mu$.

**The competing memory** keeps the four summaries apart and takes the average at every moment of retrieval. The weights follow how well each summary matches the present field $z$. Let $B$ be the sixteen bit centers. The **match** of episode $\mu$ is the mean, over the 256 pairs of bit centers, of the stored pair alignment times the present pair alignment:

$$
A_\mu(z)=\frac{1}{16^2}\sum_{k,l\in B}M^\mu_{kl}\operatorname{Re}\left(\overline{z_k}\,z_l\right),\qquad m_\mu=\sqrt{A_\mu}.
$$

For a **power** $p\ge 1$ the weights and the memory at that moment are

$$
w_\mu(z)=\frac{m_\mu^{\,p-1}}{\sum_\nu m_\nu^{\,p-1}},\qquad M(z)=\sum_\mu w_\mu(z)\,M^\mu .
$$

The learned field and the velocity keep their form: $L_i=\frac1N\sum_j M_{ij}(z)\,z_j$ over all $N=128$ sites, with zero learned lag, and $\dot\theta_i=g\operatorname{Im}(\overline{z_i}L_i)$ at learned gain $g$. If every match is exactly zero the weights are ¼ each. Nothing else changes. [Learned lag](../decisions/ADR-129.md) · [Held training](held-word-training.md#protocol-fixed-before-running-the-held-arm)

**What the power does.** An episode acts on the field through its weight times its overlap with the field. Between bit centers that product grows as the match to the power $p$. With $p>1$ a better match gains say faster than in proportion, and it gains it at the expense of the other episodes, because the weights always add up to one.

**The setting that gives back the present design.** At power one every weight is ¼ whatever the field is, so $M(z)=M$ and the competing memory is the present memory exactly. Run through the new code path at gains ¼, 1 and 4, power one must reproduce the control predictions byte for byte. This is review item PS-06 of the shared protocol.

## How the open questions are settled

The storage note left four points open for this approach. Each is settled here, before any run.

**Where the match is measured: at the sixteen bit centers.** At a bit center two words either agree completely or oppose completely. Lean already shows that the stored value between two centers is the product of the two bit signs, and that a center stores nothing in common with the background. A shoulder site is different. Its prepared phase has a part that is the same for every word. The stored value between a shoulder and each background site is also positive, so the memory pulls the shoulders toward the background during retrieval. A shoulder resting there would add to the match a term that depends on a word's surplus of ones and on no symbol of the cue. The 80 background sites are the same in every word. The match therefore uses the bit centers only. The weights are then applied to whole episode summaries. Because the weights add up to one, every stored value on which the four episodes agree is left exactly as it is now. That covers every link to a background site and the diagonal. [Stored values at centers and background](../../scripts/experiments/presented-bit-torque.lean)

**Which powers: 2, 3 and 5.** These are the three powers evaluated in the storage note. No other power is run.

**A word and its mirror image: one pattern, two episodes.** Reversing every angle of a word leaves its episode summary unchanged, so a word and its mirror image always have the same summary and the same match. The two words of the complementary pair are kept as two episodes, as they were trained. They always receive equal weights. At equal match the pair therefore carries twice the weight of another word, as it does in the present memory, and it is left to the power to overcome this. Merging the pair into one episode would be a second change, and its power-one case would be the rebalanced memory of an earlier experiment and not the present design. [Mirror images and the pair statistic](../../scripts/experiments/pairwise-phase-statistic.lean) · [Rebalanced weights](complement-balanced-training.md)

**Strength: the weights always add up to one.** The four equal weights of the present memory add up to one. The four weights of the competing memory add up to one at every moment. The memory at any moment is then a weighted mean of the same four summaries. It keeps the unit diagonal, every stored value stays between −1 and 1, and the learned field keeps the bound of ADR-128. What the competing memory may do is move weight between episodes. The best-matching episode can hold up to the whole weight. That is four times its present share of ¼, and twice the pair's present share of ½. This concentration is the mechanism under test. It also acts on that one word like a larger gain, so it is bracketed by a control: every arm is shown beside the present memory at four times its gain. See PC-03.

## What is stored, and what the comparator would have to be

**Stored now.** One matrix of pair values between sites, the equal-weight mean of four episodes. The episodes cannot be recovered from it.

**Stored by the competing memory.** Four episode summaries, one per word, kept apart. Each is still the pair statistic of ADR-123. What changes is ADR-124: the mean across words is no longer taken once at training, it is taken during retrieval with weights that depend on the field. One summary fixes its word up to the mirror image. The memory therefore holds each word as its own pattern, and its size grows with the number of words. This is the change the storage note warned about.

**The comparator.** ADR-133 measures PWFA against a classical Hopfield network that works from the same stored pair summary, and shows nearest-word lookup beside it as an outside reference, because lookup reads the raw words. Neither description fits the competing memory.

- A classical network that works from the same stored information would be a dense associative memory on the sixteen signs: each stored word pulls every position with its overlap raised to the same power, with the complementary pair counted twice. This page reports that static reference beside every arm.
- Four separate summaries identify every stored word up to its mirror image. Nearest-word lookup then reads nearly the same information as the memory does, and it stops being an outside reference. Its ceiling applies directly. The storage note records that lookup leaves at most 3.94, 0.82 and 2.06 points on the three development libraries under this corruption rule.

ADR-133 stays in force. Whether the comparator changes is a question for the owner if this approach is taken further. [Comparator](../decisions/ADR-133.md)

## Frozen protocol

**Inputs.** Use the three development libraries of the shared protocol with their 16 corrupted cues and four clean probes each. Retrieval receives the training words and the visible symbols only. Only the scorer and the tally read targets and corruption labels. [Original](first-recall/schedule.tsv) · [Second](queried-bit-recall/replication/schedule.tsv) · [Third](third-library/schedule.tsv) · [Scoring rule](../decisions/ADR-122.md)

**What stays fixed.** Prepare the four clamped words as in held training. Use the ±90° bit phases, the peak-one bump of radius 1/8 and no stimulus at an omitted position. Retrieve on the origin-aligned 16×8 grid with structural strength zero and zero learned lag. Release the cue at time zero and integrate with the existing midpoint step. Decode all sixteen symbols from the one trajectory at $t=40$ relative to the simultaneous origin, with the existing dead band of 0.000001. [Encoder and integration settings](first-trained-recall.md#protocol-fixed-before-observing-predictions) · [Bit phases](../decisions/ADR-118.md)

**New arms.** Six, named here. Each is one power at one learned gain.

| Arm | Power | Learned gain | Steps per time unit, primary and refined | Integration steps per cue, primary and refined |
|---|---:|---:|---:|---:|
| `power-2-gain-1` | 2 | 1 | 80 and 160 | 3,200 and 6,400 |
| `power-3-gain-1` | 3 | 1 | 80 and 160 | 3,200 and 6,400 |
| `power-5-gain-1` | 5 | 1 | 80 and 160 | 3,200 and 6,400 |
| `power-2-gain-4` | 2 | 4 | 320 and 640 | 12,800 and 25,600 |
| `power-3-gain-4` | 3 | 4 | 320 and 640 | 12,800 and 25,600 |
| `power-5-gain-4` | 5 | 4 | 320 and 640 | 12,800 and 25,600 |

**Controls.** These are no new arms.

| Control | Memory and code path | Learned gain | Steps per time unit | Purpose |
|---|---|---:|---:|---|
| `gain-quarter` | Present memory, existing gain mode | ¼ | 20 and 40 | Shared control |
| `gain-1` | Present memory, existing gain mode | 1 | 80 and 160 | Shared control |
| `gain-4` | Present memory, existing gain mode | 4 | 320 and 640 | Shared control, and bracket for the gain-1 arms |
| `gain-16` | Present memory, existing gain mode | 16 | 1,280 and 2,560 | Bracket for the gain-4 arms |
| `power-1-gain-quarter`, `power-1-gain-1`, `power-1-gain-4` | Competing memory at power one, new mode | ¼, 1 and 4 | As the control at the same gain | PS-06 replay |

The shared controls must reproduce the archived predictions byte for byte wherever an archive exists. The archive holds gains ¼, 1, 4 and 16 for the original and second libraries, and gain 4 for the third. No archive exists for the third library at gains ¼, 1 and 16. Those three are produced here, archived and marked as new. Each power-one replay must equal the control at the same gain byte for byte, in the corrupted cues and in the clean probes. [Archived controls](longer-effective-time) · [Third library at gain 4](second-harmonic-term/third/gain-4)

**Numerics.** The steps per time unit are 80 times the gain at the primary size and 160 times the gain at the refined size. Gain times step is then 0.0125 and 0.00625 in every arm and control, as in the archived runs. Every symbol must agree between the two sizes. A disagreement is listed by library, arm, cue and position, and the arm is then labelled as not numerically confirmed. The simulator integrates the competing memory from the four prepared fields without forming a matrix. A second, separately written velocity forms the weighted matrix $M(z)$ explicitly at every evaluation. Every new arm is replayed with it at the primary step on the three development libraries, and every symbol must agree. [Gain as a clock](../../scripts/experiments/gain-as-step-count.lean)

**Endpoint and reports.** The primary endpoint is exact words out of all 16 scheduled cues per library from the one-run readout. For every arm and control report coverage, initially correct bits retained out of 192, flips corrected out of 32, omitted bits recovered out of 32, exact clean probes out of 4 and the integration steps per cue. Say for every arm whether all four clean words are still held at $t=40$, and give the decoded word of every clean probe that is not. Count unresolved and failed answers as misses. Show beside each arm the present memory at the same gain and at four times the gain, the static references on the same cues, and the cue IDs gained and lost against the control at the same gain.

**Diagnostics fixed in advance.** For every cue and clean probe the simulator records the four weights at release and at $t=40$, the decoded word at $t=30$ and the weakest anchored score among the decoded positions. A cue whose decoded word differs between $t=30$ and $t=40$ is reported as not settled. These describe the runs. They select nothing.

**Static references.** A Lean executable with integer arithmetic reports, on the scheduled cues and over all 43,680 corruptions of each development library: nearest-word lookup, the Hopfield network on the present pair memory, and the dense associative memory described above at powers 1, 2, 3 and 5 with the pair counted twice. Its power-one row must equal its Hopfield row, and both must equal the earlier executable. It also prints the rows with the pair counted once, which must equal the storage note. The rates in the storage note counted the pair once. They are not the ceiling for these arms, and the rows with the pair counted twice are new. All of them are references and no candidates. [Earlier executable](../../scripts/experiments/memory-rule-reference.lean)

**Selection.** The shared rule, word for word: "Within a branch, select the arm with the most exact words summed over the three development libraries at the primary step. Break ties in favour of the lower gain, then the smaller departure from the present design." Two points it leaves open are fixed here. The candidates are the six new arms. The departure from the present design is the power, so the lower power wins the second tie-break. Selection uses the primary step even if a symbol differs at the refined step, and the page then says so beside the figure. If the selected arm recovers no more words than the present memory at the same gain, the page says so beside the headline.

**Confirmation.** After the selection is committed and pushed, run the fourth library once: the selected arm and, as its paired control, the present memory at the same gain through the existing gain mode. Both run at both step sizes on the 16 corrupted cues and the four clean probes. The pair is the headline of this branch. The static reference at the selected power is then computed on the same cues, next to the two shared references. No other arm, power or gain is run on the fourth library, before or after. The bracket control at four times the gain is not run there, because the shared protocol fixes one paired control. Until this step nothing in `docs/experiments/fourth-library/` is opened, listed, searched or run. [Fourth library, as fixed by the shared protocol](parallel-storage-branches.md#shared-protocol)

**Run cost, stated in advance.** The existing simulator takes about 0.44 milliseconds per integration step. The three shared controls need about one million steps per library, or seven to eight minutes. The gain-16 control needs about three million steps per library, or 23 minutes. The new mode works from four prepared fields and should cost much less per step. Its six arms need 2.9 million steps per library at both sizes. The replay with the explicit matrix needs about one million steps per library and should cost somewhat more per step than the present simulator. The whole experiment should take under three hours of processor time. Every arm is expected to finish and none will be dropped. Runs may go side by side as separate processes. An interrupted run is restarted unchanged. The measured cost is reported with the results.

**Records.** Archive every prediction file, with its clean probes, weakest score and diagnostics, under `docs/experiments/pattern-competition/`, by library, arm and steps per time unit. Record negative and partial results in full. Make no change of power, gain, step, readout time, match or weights after seeing results. Every figure is a development result. The held-out benchmark stays untouched. [Mission criterion](../decisions/ADR-100.md)

### What Lean must state before the simulator is changed

A new standalone file states the following for arbitrary sites, phases and weights unless a line says otherwise. Every statement must depend only on `propext`, `Classical.choice` and `Quot.sound`. [Lean statements, added after the freeze](../../scripts/experiments/competing-episode-weights.lean)

- **An episode acts through two overlaps.** For one episode, $\sum_j M^\mu_{ij}z_j$ equals half of $\xi^\mu_i$ times the overlap of the field with the word plus half of $\overline{\xi^\mu_i}$ times the overlap with its mirror image. The learned field of a weighted memory is the weighted sum of these terms. This is the calculation the storage note describes as not yet in Lean, and it is what the simulator computes.
- **Weights.** For non-negative powered matches that are not all zero, the weights are non-negative, at most one, and add up to one. At power one every weight of four episodes is ¼, whatever the matches are.
- **Power one.** With weights of ¼ the weighted memory equals the present mean entry by entry.
- **What the episodes share is untouched.** If every episode stores the same value at a pair of sites, the weighted memory stores that value for any weights that add up to one. The diagonal is such an entry. So is every entry with a background site, because the cosine of a prepared angle does not depend on the bit.
- **Bounds.** With weights that add up to one, every entry of the weighted memory lies between −1 and 1.
- **The match.** The match equals half the squared overlap with the word plus half the squared overlap with its mirror image, each over the measured sites. It does not change when the word is replaced by its mirror image, or when every measured site turns by a common angle. At the ±90° alphabet the two overlaps are equal in size. For a prepared cue with no omitted bit the match is the square of agreements minus disagreements over sixteen.
- **Say.** For two episodes with non-zero match, the ratio of weight times match equals the ratio of their matches to the power $p$.
- **Bracket.** A weight of at most one, at gain $g$, is at most the present weight of ¼ at gain $4g$.

### What the executable must check

- The weights add up to one and lie between zero and one for several fields and for powers 1, 2, 3 and 5. At power one they equal ¼ exactly, as floating-point numbers.
- For those fields the weighted matrix passes the existing memory check: finite, symmetric, unit diagonal and entries within ±1. Every entry with a background site equals the present entry.
- The velocity computed from the four prepared fields equals the velocity computed from the explicit weighted matrix. At power one both equal the present control velocity.
- A prepared clean word has match one with its own episode and with the episode of its mirror image. The match of a prepared cue without omissions equals the squared count stated in Lean. Turning the sixteen centers by a common angle leaves every match unchanged.
- One step at gain 4 and step 1/320 lands where one step at gain ¼ and step 1/20 lands, at power 3.
- The mode accepts only the named arms and replays, each at its two step counts.
- Every earlier control still passes, and the earlier modes still reproduce their archives.

## Bounded internal review

On 2026-12-13, against `54f5b0c`, the assistant, acting as internal reviewer, closed the following findings in the design before implementation. The review is internal and role-separated. It is not independent. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md) · [Shared review](parallel-storage-branches.md#bounded-internal-review)

- **PC-01, the present design as a special case.** A separate code path for the new memory could differ from the present one in ways that have nothing to do with competition. Make the power a parameter of one code path. At power one the weights must be ¼ exactly, with no multiplication by a match. State the identity in Lean. Replay power one through the new mode at gains ¼, 1 and 4 on every development library at both step sizes, and require each file to equal the control. Closed by the PS-06 replays and the two lists above.
- **PC-02, where the match is measured.** An overlap over all sites is dominated by 80 sites that are the same in every word. A shoulder holds a part common to every word and is drawn to the background during retrieval, where it would count toward a word for its surplus of ones. Measure the match at the bit centers only. Apply the weights to whole summaries and require them to add up to one, so that no stored value shared by the four episodes changes. State both facts in Lean and check the background entries in the executable.
- **PC-03, strength.** Weights that add up to one keep the total, the diagonal and the bounds of the present memory. They can still put the whole weight on one episode, which is four times that episode's present share. A reader could credit a gain to this larger pull on one word and not to competition. Three things close the finding. State the concentration on this page. State in Lean that a weight at gain $g$ never exceeds the present weight at gain $4g$. Show the present memory at four times the gain beside every arm: `gain-4` beside the gain-1 arms and `gain-16` beside the gain-4 arms. The earlier branch found that the present memory recovers the complementary pair and nothing else at every gain from 2 to 16 on two libraries. An alternative was considered and not chosen: holding every weight at or below ¼. The total would then fall below one, the memory would be weaker overall than the present one, and the stored values that the episodes share would need a rule of their own. The bracket is not available on the fourth library, and the page must say so beside the headline.
- **PC-04, mirror images.** The match cannot tell a word from its mirror image, and the pair's two episodes always tie. Keeping them as two episodes preserves the power-one identity and leaves the pair with double weight. The storage note's rates counted the pair once and must not be quoted as the ceiling for these arms. Compute the static reference with the pair counted twice, and print the once-counted rows only to check the executable against the note.
- **PC-05, what the weights cannot do.** Lean already shows that two presented centers at ±90° exert no pull on each other for any stored value. A weighted mean of summaries does not change that. A wrong bit still starts on a tipping point, and correction still has to start from the shoulders and the omitted centers. The match is unchanged by a common turn of the centers, so the weights do nothing to hold a word in place relative to the origin. No Lean statement here follows a trajectory. Treat flips corrected, clean probes, coverage and the weakest anchored score as outcomes and report them for every arm. [Presented centers](../../scripts/experiments/presented-bit-torque.lean)
- **PC-06, numerics.** The weights are ratios of matches, and no energy is known that the new field descends, so nothing guarantees that a run settles. Tie the step to the gain inside the executable. Require every symbol to agree between step sizes. Replay every new arm with the explicit matrix. Record the decoded word at $t=30$ beside the readout and report every cue that still changed. Define the weights when every match is zero. The gain still multiplies the whole velocity, so the earlier Lean identity for the midpoint step applies as it stands. Check one step in the executable.
- **PC-07, inputs.** The weights read the training words and the present field. They never read a target or a corruption label. The diagnostics hold weights and decoded words only. Keep targets with the scorer and the tally, and count all scheduled cues.
- **PC-08, arms, selection and confirmation.** Three libraries and six arms invite a best-of-six reading. Name the arms, the powers, the gains and the steps before running. Quote the shared selection rule and fix the two points it leaves open. Report every arm. Take the headline from one run of the fourth library with its paired control, and leave that library unopened until the selection is committed and pushed. State the cost in advance and drop no arm.
- **PC-09, what is stored.** The competing memory keeps one summary per word. Say so plainly, with what the comparator would have to be and what happens to the lookup reference. Report the dense associative reference beside every arm. Leave ADR-133 unchanged.
- **PC-10, scope of claims.** A memory that keeps each word apart and chooses among them by match stands closer to lookup than the present memory does. The vision statement excludes a conventional database with a different retrieval mechanism. Whether this approach stays within the vision is for the owner to judge. Report it as a limit, claim nothing about the mission criterion, and label every figure a development result. [Vision statement](../vision/vision-statement.md)
- **PC-11, unchanged modes.** Add a new mode and leave the default behaviour of every existing mode as it is. Every earlier control must still pass. The shared controls run through the existing gain mode and must reproduce their archives byte for byte.

This scope authorizes the six new arms, the controls, the replays, the static references and one confirmation run. It selects no storage rule for the design.

## Post-implementation check

Made on 2026-12-13 on the files of the implementation commit, before any new arm was run. The protocol above was frozen at `ba98292` and has not been changed, apart from the "Resume here" section and one added link.

- **Lean statements.** The file compiles with warnings treated as errors and contains no admitted proof. Its 21 statements cover every line of the list above, and an audit inside the file confirms that each depends only on the three standard dependencies. The statement about the match uses the match before division by the squared number of sites. [Lean statements](../../scripts/experiments/competing-episode-weights.lean)
- **Static reference.** The executable compiles with warnings treated as errors and its controls pass. On the three development libraries its nearest-word row, its Hopfield row and its rows with the pair counted once equal the storage note in every exhaustive rate and every roster count. Its power-one row with the pair counted twice equals its Hopfield row in every count, per word and per roster. The rows with the pair counted twice at powers 2, 3 and 5 are new and are reported with the results. It also holds the tally, the paired comparison, the symbol comparison and the reading of the diagnostics, all on the evaluation side. [Static reference and tallies](../../scripts/experiments/competing-pattern-reference.lean)
- **Simulator.** The simulator compiles with warnings treated as errors. Its earlier controls and the new controls pass, both compiled and interpreted. The new controls cover every line of "What the executable must check", with known weights for a clean word and for a cue with two flips. The new mode accepts the nine named arms and replays only. [Simulator](../../scripts/experiments/first-trained-recall.lean)
- **Deliberate faults.** Nine faults were planted one at a time in copies of the simulator, and each was caught. Compile-time guards on known weights caught a wrong exponent, a missing division by the sum and a missing square root. Run-time controls caught a match taken over all sites, a sign error in the mirror term, a missing factor of one half, a field without the mirror term, a missing gain, and an explicit matrix that ignored the power.
- **Shared controls.** Run through the existing gain mode, the controls at gains ¼, 1 and 4 reproduced the archive byte for byte at both step sizes: 36 files for the original and second libraries and 6 files for the third library at gain 4. Each run has three files: the corrupted cues, the clean probes and the weakest score. No archive existed for the third library at gains ¼ and 1. Those two controls were produced here and are new. [Controls and replays](pattern-competition)
- **PS-06.** Run through the new mode, power one at gains ¼, 1 and 4 gave the same three files as the control at the same gain, byte for byte, on all three libraries at both step sizes: 54 files. Where an archive exists the replay therefore equals the archive as well. The new mode never forms a matrix, so this agreement also holds across two ways of computing the same field.
- **Earlier modes.** Nine replays of seven earlier modes reproduced their 40 archived files byte for byte: the hidden-bit readout on two libraries, rebalanced weights, the comparison alphabet, the strength sweep, the structural comparison, two spatial-coupling arms and one second-harmonic arm. The full collection of research checks passed locally.
- **Not yet run.** The `gain-16` bracket control was still running. No arm at power 2, 3 or 5 had been run in either form, and nothing in the fourth library had been opened.

**Shared build path.** The first native build of the simulator, its first control run and the first fault checks used two folders in a scratch area that other workers of the same session could also write to. The coordinator reported that another worker had built a different simulator at the same path during that time. Nothing from those runs had been archived, cited or committed. The simulator and the reference were then rebuilt from this branch's source in a folder that only this branch uses, and the generated C sources were compared with a second build from the files of this commit. Every control, fault check, replay and run reported on this page comes from that build. The repeated controls and fault checks gave the same outcome as the first attempt. The cue exports were regenerated in the private folder as well.
