# One retrieval run with competing patterns

On 2026-11-29 the owner directed that three ways of storing the words be tested in parallel branches under one shared protocol, and on 2026-12-13 directed that the work resume. This page belongs to the branch `experiment/pattern-competition`. The shared protocol fixes the inputs, the retrieval, the endpoint, the controls, the numerics, the selection rule and the confirmation library. This page freezes what this branch changes, and its arms, before anything is run. [Shared protocol](parallel-storage-branches.md) · [Storage rules and Lean evaluation](../research/storage-rules-for-recall.md)

**This is an authorized experiment. It is not a design change.** The signed pair statistic, the equal episode weights and the learned retrieval field stay in force. The arms below replace the equal episode weights during retrieval for the length of this experiment only. Adopting any of it is a separate owner decision. [Pair statistic](../decisions/ADR-123.md) · [Episode weights](../decisions/ADR-124.md) · [Learned field](../decisions/ADR-128.md)

**Result in brief.** On the fourth library the selected arm, power 5 at learned gain 1, recovered 16/16 corrupted words in one run, where the present memory at the same gain recovered 9/16. On the three development libraries it recovered 48 of 48, against 17 for the present memory at the same gain and 24 at four times the gain. The memory does this by keeping each word as its own pattern, which changes what is stored. A classical memory given the same four words recovers the same cues. Every figure is a development result. [Headline pair](#confirmation-on-the-fourth-library) · [Development libraries](#results-on-the-development-libraries-at-t40) · [Limits](#limits)

## Resume here

- **State on 2026-12-13.** The experiment is complete and written up. Protocol frozen at `ba98292`, implementation at `b203a8b`, development runs at `10c0ee9`, selection at `76c91ce`, confirmation at `4785af4`, write-up at `f67919c`. The Lean workflow passed on `f67919c`. See "Lean workflow".
- **Nothing is open on this branch.** Selecting a storage rule, changing the comparator, or taking this approach further is for the owner. The comparison across the three branches belongs to the coordinator.
- **Not to be run.** Anything further on the fourth library. Any arm, power or gain outside the frozen tables.
- **If a run has to be repeated.** Use a folder of your own, as in `run_dir=$(mktemp -d)`, never a shared one, and follow "Reproduce the experiment". See "Shared build path" under the post-implementation check.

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

**Shared build path.** The first native build of the simulator, its first control run, the first cue exports and the first fault checks used two folders, `run` and `faults`, in a session scratch area that other workers of the same session could also write to. The coordinator reported that another worker had built a different simulator at the same path during that time. Nothing from those runs had been archived, cited or committed. The simulator and the reference were then rebuilt from this branch's source in a folder with a random name that only this branch uses, made with `mktemp -d`, and the generated C sources were compared with a second build from the files of this commit. Every control, fault check, replay and run reported on this page comes from that build. The repeated controls and fault checks gave the same outcome as the first attempt. The cue exports were regenerated in the private folder as well.

## Results on the development libraries at t=40

**With competing episode weights one run recovered almost every corrupted word, and at powers 3 and 5 it lost nothing.** Summed over the three development libraries at the primary step, the six arms recovered 40, 47, 48, 38, 48 and 48 of 48 words. The present memory recovered 17 at gain 1 and 24 at gains 4 and 16. The four arms at powers 3 and 5 kept every initially correct bit, recovered every omitted bit and held all four clean words on every library. Power 2 did not: at gain 4 it lost a clean word on two libraries. These are development results on libraries that informed the choice of approach. The protocol was frozen at `ba98292` and the runs used the simulator of `b203a8b`.

| Arm or control | Memory | Learned gain | Integration steps per cue | Original | Second | Third | Sum |
|---|---|---:|---:|---:|---:|---:|---:|
| `gain-quarter` | Present | ¼ | 800 | 0/16 | 0/16 | 0/16 | 0/48 |
| `gain-1` | Present | 1 | 3,200 | 7/16 | 5/16 | 5/16 | 17/48 |
| `gain-4` | Present | 4 | 12,800 | 8/16 | 8/16 | 8/16 | 24/48 |
| `gain-16` | Present | 16 | 51,200 | 8/16 | 8/16 | 8/16 | 24/48 |
| `power-2-gain-1` | Power 2 | 1 | 3,200 | 12/16 | 15/16 | 13/16 | 40/48 |
| `power-3-gain-1` | Power 3 | 1 | 3,200 | 15/16 | 16/16 | 16/16 | 47/48 |
| `power-5-gain-1` | Power 5 | 1 | 3,200 | 16/16 | 16/16 | 16/16 | 48/48 |
| `power-2-gain-4` | Power 2 | 4 | 12,800 | 10/16 | 16/16 | 12/16 | 38/48 |
| `power-3-gain-4` | Power 3 | 4 | 12,800 | 16/16 | 16/16 | 16/16 | 48/48 |
| `power-5-gain-4` | Power 5 | 4 | 12,800 | 16/16 | 16/16 | 16/16 | 48/48 |
| Hopfield network on the present pair memory | Static reference | | | 9/16 | 12/16 | 10/16 | 31/48 |
| Dense associative memory, power 2, pair counted twice | Static reference | | | 13/16 | 15/16 | 14/16 | 42/48 |
| Dense associative memory, power 3, pair counted twice | Static reference | | | 15/16 | 16/16 | 16/16 | 47/48 |
| Dense associative memory, power 5, pair counted twice | Static reference | | | 16/16 | 16/16 | 16/16 | 48/48 |
| Nearest stored word | Static reference | | | 16/16 | 16/16 | 16/16 | 48/48 |

The table uses the primary step. `gain-4` is the bracket for the gain-1 arms and `gain-16` for the gain-4 arms. Every arm recovered more words than the present memory at four times its gain, on every library. [Predictions of every arm and control](pattern-competition)

### Every arm and control

"Per stored word" counts the exact cues of words 1 to 4, four cues each. Words 1 and 2 are the complementary pair. The weakest score is the smallest absolute anchored score among all decoded positions of the run, cues and clean probes together.

| Library | Arm or control | Steps per cue | Exact words | Coverage | Initially correct bits retained | Flips corrected | Omitted bits recovered | Exact clean probes | Per stored word | Weakest score |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|---:|
| Original | `gain-quarter` | 800 | 0/16 | 16/16 | 192/192 | 0/32 | 30/32 | 4/4 | 0/4, 0/4, 0/4, 0/4 | 0.112 |
| Original | `gain-1` | 3,200 | 7/16 | 16/16 | 192/192 | 22/32 | 30/32 | 4/4 | 3/4, 3/4, 0/4, 1/4 | 0.011 |
| Original | `gain-4` | 12,800 | 8/16 | 16/16 | 162/192 | 25/32 | 29/32 | 2/4 | 4/4, 4/4, 0/4, 0/4 | 0.581 |
| Original | `gain-16` | 51,200 | 8/16 | 16/16 | 162/192 | 25/32 | 29/32 | 2/4 | 4/4, 4/4, 0/4, 0/4 | 0.836 |
| Original | `power-2-gain-1` | 3,200 | 12/16 | 16/16 | 192/192 | 26/32 | 32/32 | 4/4 | 4/4, 4/4, 1/4, 3/4 | 0.006 |
| Original | `power-3-gain-1` | 3,200 | 15/16 | 16/16 | 192/192 | 31/32 | 32/32 | 4/4 | 4/4, 3/4, 4/4, 4/4 | 0.068 |
| Original | `power-5-gain-1` | 3,200 | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | 4/4, 4/4, 4/4, 4/4 | 0.851 |
| Original | `power-2-gain-4` | 12,800 | 10/16 | 16/16 | 170/192 | 27/32 | 31/32 | 3/4 | 4/4, 4/4, 2/4, 0/4 | 0.583 |
| Original | `power-3-gain-4` | 12,800 | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | 4/4, 4/4, 4/4, 4/4 | 0.735 |
| Original | `power-5-gain-4` | 12,800 | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | 4/4, 4/4, 4/4, 4/4 | 0.860 |
| Second | `gain-quarter` | 800 | 0/16 | 16/16 | 192/192 | 0/32 | 29/32 | 4/4 | 0/4, 0/4, 0/4, 0/4 | 0.056 |
| Second | `gain-1` | 3,200 | 5/16 | 16/16 | 192/192 | 17/32 | 27/32 | 4/4 | 3/4, 2/4, 0/4, 0/4 | 0.003 |
| Second | `gain-4` | 12,800 | 8/16 | 16/16 | 157/192 | 27/32 | 24/32 | 2/4 | 4/4, 4/4, 0/4, 0/4 | 0.520 |
| Second | `gain-16` | 51,200 | 8/16 | 16/16 | 157/192 | 27/32 | 24/32 | 2/4 | 4/4, 4/4, 0/4, 0/4 | 0.800 |
| Second | `power-2-gain-1` | 3,200 | 15/16 | 16/16 | 192/192 | 31/32 | 32/32 | 4/4 | 4/4, 4/4, 4/4, 3/4 | 0.224 |
| Second | `power-3-gain-1` | 3,200 | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | 4/4, 4/4, 4/4, 4/4 | 0.941 |
| Second | `power-5-gain-1` | 3,200 | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | 4/4, 4/4, 4/4, 4/4 | 0.964 |
| Second | `power-2-gain-4` | 12,800 | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | 4/4, 4/4, 4/4, 4/4 | 0.796 |
| Second | `power-3-gain-4` | 12,800 | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | 4/4, 4/4, 4/4, 4/4 | 0.960 |
| Second | `power-5-gain-4` | 12,800 | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | 4/4, 4/4, 4/4, 4/4 | 0.967 |
| Third | `gain-quarter` | 800 | 0/16 | 16/16 | 192/192 | 0/32 | 30/32 | 4/4 | 0/4, 0/4, 0/4, 0/4 | 0.015 |
| Third | `gain-1` | 3,200 | 5/16 | 16/16 | 185/192 | 18/32 | 29/32 | 3/4 | 2/4, 3/4, 0/4, 0/4 | 0.047 |
| Third | `gain-4` | 12,800 | 8/16 | 16/16 | 156/192 | 22/32 | 26/32 | 2/4 | 4/4, 4/4, 0/4, 0/4 | 0.604 |
| Third | `gain-16` | 51,200 | 8/16 | 16/16 | 156/192 | 22/32 | 26/32 | 2/4 | 4/4, 4/4, 0/4, 0/4 | 0.733 |
| Third | `power-2-gain-1` | 3,200 | 13/16 | 16/16 | 192/192 | 27/32 | 32/32 | 4/4 | 4/4, 4/4, 3/4, 2/4 | 0.015 |
| Third | `power-3-gain-1` | 3,200 | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | 4/4, 4/4, 4/4, 4/4 | 0.727 |
| Third | `power-5-gain-1` | 3,200 | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | 4/4, 4/4, 4/4, 4/4 | 0.866 |
| Third | `power-2-gain-4` | 12,800 | 12/16 | 16/16 | 176/192 | 30/32 | 30/32 | 3/4 | 4/4, 4/4, 0/4, 4/4 | 0.704 |
| Third | `power-3-gain-4` | 12,800 | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | 4/4, 4/4, 4/4, 4/4 | 0.788 |
| Third | `power-5-gain-4` | 12,800 | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | 4/4, 4/4, 4/4, 4/4 | 0.869 |

Every answer was complete in every run. The counts come from the Lean scorer and the Lean tally, which agree wherever both report a count. The retained-bit counts and the counts per stored word come from the tally alone.

### Cues gained and lost

Against the present memory at the same gain no arm lost a cue, on any library. The arms gained 5, 8 and 9 cues on the original library at gain 1 and 2, 8 and 8 at gain 4, in the order of powers 2, 3 and 5. On the second library they gained 10, 11 and 11 at gain 1 and 8 each at gain 4. On the third library they gained 8, 11 and 11 at gain 1 and 4, 8 and 8 at gain 4.

Against the present memory at four times the gain one cue was lost. `power-3-gain-1` did not recover cue `004` of the original library, which `gain-4` recovers. One flipped bit of that cue was still as presented at $t=40$. The same power at gain 4 recovered it. Every other comparison with the bracket shows gains only: at least 2 cues, and 8 for every arm at power 3 or 5.

| Library | Arm | Exact cue IDs missing |
|---|---|---|
| Original | `power-2-gain-1` | 003, 006, 007, 016 |
| Original | `power-3-gain-1` | 004 |
| Original | `power-2-gain-4` | 003, 006, 010, 012, 015, 016 |
| Second | `power-2-gain-1` | 002 |
| Third | `power-2-gain-1` | 003, 004, 008 |
| Third | `power-2-gain-4` | 003, 007, 011, 014 |

Every arm and library not listed recovered all 16 cues.

### Clean words

| Library | Arm or control | Clean probes no longer exact at t=40 |
|---|---|---|
| Original | `gain-4` and `gain-16` | `word-3` and `word-4` both decoded as word 1 |
| Original | `power-2-gain-4` | `word-4` decoded as word 1, four positions changed |
| Second | `gain-4` and `gain-16` | `word-3` and `word-4` both decoded as word 1 |
| Third | `gain-1` | `word-3` decoded as `0101011010101010`, two positions changed |
| Third | `gain-4` and `gain-16` | `word-3` decoded as word 2 and `word-4` as word 1 |
| Third | `power-2-gain-4` | `word-3` decoded as word 2, five positions changed |

All four clean words were still held at $t=40$ in `power-2-gain-1`, `power-3-gain-1`, `power-5-gain-1`, `power-3-gain-4` and `power-5-gain-4` on all three libraries. `power-2-gain-4` held all four on the second library only.

### Numerics

Every symbol of every arm and of every control agreed between the two step sizes, in the corrupted cues and in the clean probes. That covers 30 pairs of runs on the development libraries, with 320 symbols each. The recorded weakest scores agree to the six printed decimals except in two runs, where the last digit differs: 0.067523 against 0.067520 for `power-3-gain-1` on the original library, and 0.015262 against 0.015263 for `power-2-gain-1` on the third.

The replay that forms the weighted matrix explicitly reproduced all 18 arm runs at the primary step: every symbol, every weakest score and every recorded weight, so that the diagnostics files are identical byte for byte. The `gain-16` control reproduced its archive byte for byte at both step sizes on the original and second libraries. On the third library it had no archive and is new.

In every archived run the four recorded weights add up to one at release and at $t=40$, to within one millionth. The weights are printed to six decimals.

**Measured cost.** The runs shared the machine with other work, and each process had between a third and a half of a processor. Summed over processes, the wall-clock time was 19 minutes for the 36 arm runs, 7 minutes for the 18 power-one replays, 5.7 hours for the 24 control runs and 7.2 hours for the 18 replays with the explicit matrix. The estimate stated in advance, under three hours of processor time, was too low. The replay with the explicit matrix cost several times more per step than the present simulator, where the protocol expected somewhat more: about 6.6 milliseconds of wall-clock time per step on the loaded machine, against 0.8 to 1.5 for the `gain-1` control. No arm was dropped and no run was shortened.

### Diagnostics fixed in advance

"Leads" counts the cues for which the pattern of the target word held more weight than any other pattern. The pattern of a word of the complementary pair is both of its episodes together. The mean is the mean weight on the target's pattern over the 16 cues. These figures join the simulator's diagnostics with the targets on the evaluation side.

| Library | Arm | Leads at release | Leads at t=40 | Mean weight at release | Mean weight at t=40 | Cues whose decoded word changed between t=30 and t=40 |
|---|---|---:|---:|---:|---:|---|
| Original | `power-2-gain-1` | 13/16 | 10/16 | 0.582 | 0.577 | 001, 004, 013 |
| Original | `power-3-gain-1` | 16/16 | 16/16 | 0.735 | 0.798 | 006 |
| Original | `power-5-gain-1` | 16/16 | 16/16 | 0.886 | 0.952 | None |
| Original | `power-2-gain-4` | 13/16 | 10/16 | 0.582 | 0.491 | None |
| Original | `power-3-gain-4` | 16/16 | 16/16 | 0.735 | 0.801 | None |
| Original | `power-5-gain-4` | 16/16 | 16/16 | 0.886 | 0.952 | None |
| Second | `power-2-gain-1` | 15/16 | 16/16 | 0.656 | 0.710 | 003, 008, 011, 015 |
| Second | `power-3-gain-1` | 16/16 | 16/16 | 0.836 | 0.915 | None |
| Second | `power-5-gain-1` | 16/16 | 16/16 | 0.950 | 0.994 | None |
| Second | `power-2-gain-4` | 15/16 | 16/16 | 0.656 | 0.711 | None |
| Second | `power-3-gain-4` | 16/16 | 16/16 | 0.836 | 0.915 | None |
| Second | `power-5-gain-4` | 16/16 | 16/16 | 0.950 | 0.994 | None |
| Third | `power-2-gain-1` | 14/16 | 14/16 | 0.611 | 0.653 | 007, 008, 011 |
| Third | `power-3-gain-1` | 16/16 | 16/16 | 0.756 | 0.877 | None |
| Third | `power-5-gain-1` | 16/16 | 16/16 | 0.900 | 0.984 | None |
| Third | `power-2-gain-4` | 14/16 | 12/16 | 0.611 | 0.602 | None |
| Third | `power-3-gain-4` | 16/16 | 16/16 | 0.756 | 0.877 | None |
| Third | `power-5-gain-4` | 16/16 | 16/16 | 0.900 | 0.984 | None |

At powers 3 and 5 the target's pattern led from the moment of release in every cue. No clean probe changed its decoded word between $t=30$ and $t=40$ in any arm. In the present memory the target's pattern leads only when the target belongs to the complementary pair, which holds half the weight. The power-one replays record this: 8 of 16 cues on each library.

### Static references on the development libraries

The dense associative rows with the pair counted twice are new. They work from the same four stored words as the competing memory. The rows with the pair counted once repeat the storage note and are shown only because that note quotes them.

| Static reference | Original, 16 cues | Second, 16 cues | Third, 16 cues | Original, all 43,680 | Second, all 43,680 | Third, all 43,680 | Holds all four clean words |
|---|---:|---:|---:|---:|---:|---:|---|
| Nearest stored word | 16 | 16 | 16 | 96.06% | 99.18% | 97.94% | Yes |
| Hopfield network, present pair memory | 9 | 12 | 10 | 62.05% | 76.54% | 63.07% | No on the original and third libraries |
| Dense associative memory, power 2, pair counted twice | 13 | 15 | 14 | 84.88% | 93.79% | 90.13% | Yes |
| Dense associative memory, power 3, pair counted twice | 15 | 16 | 16 | 90.12% | 96.64% | 94.20% | Yes |
| Dense associative memory, power 5, pair counted twice | 16 | 16 | 16 | 93.82% | 98.08% | 96.57% | Yes |
| Dense associative memory, power 2, pair counted once | 13 | 14 | 14 | 89.01% | 97.26% | 94.63% | Yes |
| Dense associative memory, power 3, pair counted once | 15 | 14 | 14 | 91.75% | 97.38% | 95.41% | Yes |
| Dense associative memory, power 5, pair counted once | 15 | 14 | 14 | 92.48% | 97.38% | 95.64% | Yes |

On the scheduled cues the oscillator at gain 1 recovered 12, 15 and 13 words at power 2, where the static reference recovers 13, 15 and 14. At power 3 it recovered 15, 16 and 16 at gain 1, the same counts as the static reference, and 16 on every library at gain 4. The one miss on the original library is not the same cue: the static reference misses cue `006` and the oscillator missed cue `004`. At power 5 both recover every cue. The oscillator was measured on the 16 scheduled cues only. Its rate over all 43,680 corruptions is not known. [Static reference](../../scripts/experiments/competing-pattern-reference.lean)

## Selection

Applied on 2026-12-13 to the table of sums above, at the primary step, after every run on the development libraries had finished and been archived. The fourth library had not been opened.

- The six arms recovered 40, 47, 48, 38, 48 and 48 of 48 words, in the order of the table.
- Three arms tie at 48: `power-5-gain-1`, `power-3-gain-4` and `power-5-gain-4`.
- The first tie-break takes the lower gain. Of the three, only `power-5-gain-1` runs at gain 1. The second tie-break was not needed.

**The selected arm is `power-5-gain-1`**: power 5 at learned gain 1, with 3,200 integration steps per cue at the primary step. On the development libraries it recovered 48 of 48 words, against 17 for the present memory at the same gain and 24 for the present memory at four times the gain. Every symbol of the selected arm agreed between its two step sizes and with the replay that forms the matrix explicitly, on all three libraries. Its paired control on the fourth library is the present memory at gain 1, the control `gain-1`.

The rule passed over `power-3-gain-1`, which is the smaller departure from the present design at the same gain. It recovered 47 of 48 words and left one flipped bit uncorrected at $t=40$ in one cue. It is not run on the fourth library.

## Confirmation on the fourth library

**Headline pair.** On the fourth library the selected arm recovered **16/16** corrupted words in one run, and the present memory at the same gain recovered **9/16**. The library was run once, after the selection had been committed and pushed at `76c91ce`, with these two memories only and at both step sizes.

| Fourth library | Learned gain | Integration steps per cue | Exact words | Coverage | Initially correct bits retained | Flips corrected | Omitted bits recovered | Exact clean probes | Per stored word | Weakest score |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|
| Selected arm `power-5-gain-1` | 1 | 3,200 | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | 4/4, 4/4, 4/4, 4/4 | 0.872 |
| Paired control `gain-1`, the present memory | 1 | 3,200 | 9/16 | 16/16 | 180/192 | 23/32 | 30/32 | 3/4 | 4/4, 4/4, 1/4, 0/4 | 0.006 |
| Hopfield network on the present pair memory, static | | | 15/16 | | | | | | | |
| Dense associative memory, power 5, pair counted twice, static | | | 16/16 | | | | | | | |
| Nearest stored word, static | | | 16/16 | | | | | | | |

The table uses the primary step. Every symbol of both runs repeated at the refined step, in the corrupted cues and in the clean probes, and both weakest scores repeated to six decimals. Every answer was complete. [Predictions on the fourth library](pattern-competition/fourth)

- **Paired by cue ID.** Nine cues were exact in both runs. The selected arm gained cues `001`, `002`, `005`, `006`, `009`, `014` and `015` and lost none.
- **Clean words.** The selected arm held all four clean words at $t=40$. The control lost `word-4`, which decoded as `1110100101010101` with five positions changed.
- **Diagnostics of the selected arm.** In all 16 cues the target's pattern held the largest weight at release and at $t=40$. Its mean weight was 0.984 at release and 0.997 at $t=40$. No decoded word changed between $t=30$ and $t=40$, in the cues or in the clean probes. The four recorded weights add up to one to within one millionth.
- **Static references.** The reference executable reproduces the two figures of the shared protocol on these cues: 15 for the Hopfield network and 16 for nearest-word lookup. The dense associative reference at the selected power recovers 16. The same command printed its other static rows in the same pass. They are 16 in every row except power one with the pair counted twice, which equals the Hopfield row. No exhaustive rate was computed on this library.
- **What was not run there.** No other arm, power or gain. No bracket control at four times the gain, no power-one replay and no replay with the explicit matrix, because the shared protocol fixes one run with one paired control. The simulator was the build of `b203a8b`, checked against the pushed source immediately before the run.

On this library the present memory does better in the static calculation than on the other three: the Hopfield reference recovers 15 of 16. In one run at gain 1 the oscillator with the present memory still recovered 9, all eight cues of the complementary pair and one other.

## What this supports and what it leaves open

- **The storage rule was the limit on these cues.** The retrieval equation, the gain, the readout and the cues are those of the present design. Only the episode weights changed. One run then recovered 16 of 16 words on the fourth library, where the present memory at the same gain recovered 9. On the development libraries it recovered 48 of 48, where the present memory recovered 17. More gain did not do this: on the development libraries the present memory at 4 and at 16 times the gain recovered 24 of 48.
- **The oscillator reached what the static calculation allows on the scheduled cues.** At powers 3 and 5 the measured counts equal those of the dense associative reference, or exceed them by one cue. At power 2 and gain 1 the oscillator stayed one cue short on the original and third libraries. At gain 4 it fell three and two cues short on those libraries and recovered one cue more than the reference on the second.
- **Words outside the complementary pair became resting states up to the times measured.** At powers 3 and 5 all four clean words were still held at gain 4, which reads the gain-1 trajectory at four times the time. Under the present memory two of the four are lost by then on every development library.
- **Power 2 is not enough.** The pair keeps its double weight, and with more time a word outside the pair still drifted onto the pair at power 2.

### Observations made after the measurement

These points use the frozen runs after their results were known. They select nothing.

- **The weights choose the word at release.** At powers 3 and 5 the target's pattern already held the largest weight at the moment of release, in every cue of every library. The choice among the stored words is therefore made by the match with the visible symbols, much as nearest-word lookup makes it, except that the match cannot tell a word from its mirror image. The run of the oscillator then completes the chosen word: it corrects the flips, fills the omitted bits and keeps the rest. At power 5 the target's pattern held 0.89 to 0.98 of the weight at release on average, depending on the library.
- **Where the misses went.** Every cue that `power-2-gain-4` missed decoded exactly as a word of the complementary pair: six cues as word 1 on the original library and four as word 2 on the third. Every cue that a gain-1 arm missed ended within two positions of its target and equalled no stored word. These counts were read from the archived files with a separate tally. They are not reproduced in Lean.

## Limits

- **Development results.** The three development libraries informed the choice of approach, and the third is no longer unseen. The fourth library was run once. The held-out benchmark stays untouched, and nothing here bears on the mission criterion. [Mission criterion](../decisions/ADR-100.md)
- **Sixteen cues per library.** One word is 6.25 points. The oscillator was measured on the scheduled cues only. Its rate over all 43,680 corruptions of a library is not known. The static reference at power 5 recovers 93.82%, 98.08% and 96.57% of them on the development libraries, below nearest-word lookup on each.
- **No advantage over a classical method is shown.** A dense associative memory on sixteen signs, working from the same four stored words, recovers the same cues as the selected arm, and so does nearest-word lookup. The competing memory also stores more than the present memory does: one summary per word in place of one mean. See "What is stored, and what the comparator would have to be".
- **Closer to lookup.** The memory keeps each word apart, measures the match with each at every step and lets the best match take most of the weight. The vision statement excludes a conventional database with a different retrieval mechanism. Whether this approach stays within the vision is for the owner to judge. [Vision statement](../vision/vision-statement.md)
- **Concentrated weight.** The total weight is the same as in the present memory, but the selected arm puts most of it on one pattern. On the development libraries the bracket control shows that a present memory with four times the gain does not reach these counts. The bracket was not run on the fourth library, because the shared protocol fixes one paired control there.
- **The weights are a global step.** Every evaluation of the field needs the match of the sixteen bit centers with each of the four stored words, and one division. The present memory needs no such step. The number of integration steps per cue equals that of the present memory at the same gain, but the work inside a step differs.
- **No energy is known.** Nothing guarantees that the new field settles. In these runs it did: at power 5 no decoded word changed between $t=30$ and $t=40$.
- **Mirror images.** The match cannot tell a word from its mirror image. A field close to the mirror image of a stored word would be completed to that mirror image, which is a stored word only for the complementary pair. No cue here starts near such a mirror image, so this was not tested.
- **Choices fixed by argument.** The place of the match, the rule that the weights add up to one and the treatment of the pair were settled before running and have no alternative arm. Only powers 2, 3 and 5 and gains 1 and 4 were run, on four words of sixteen bits with held training and no structural coupling.
- **Where the shared protocol was read.** The shared selection rule does not say whether the controls are candidates or what the smaller departure is. This page fixed both before running. The shared protocol asks for archived controls on every library, and none existed for the third library at gains ¼ and 1. It does not define overall strength for a memory that changes with the field. This page matched the sum of the episode weights and added a bracket control, which the shared confirmation does not include.

**Verification.** The frozen sections, from "The change to the memory" to the end of the internal review, are unchanged since `ba98292` apart from one added link. The Lean scorer and the Lean tally agree on every count that both report, for every archived run. The power-one replays equal the controls byte for byte, and the controls equal the earlier archives wherever one exists. Every symbol of every run agreed between step sizes, and the explicit-matrix replay reproduced every development arm. A trimmed copy of the reproduce commands below was run end to end from a fresh build and reproduced 37 archived files of the original library byte for byte, the selected arm and its explicit-matrix replay among them. The internal review is not independent, and Gate 1 remains open. [Review gates](../verification/review-gates.md)

## Lean workflow

The Lean workflow was dispatched by hand on this branch, because it runs by itself only on `main`. Run `49142087524` ran on commit `f67919c` on 2026-12-13 and finished with success in every step: the check for admitted proofs, the dependency manifest, the library build, the two audits and the research checks, which compile every file under `scripts/experiments/` with warnings treated as errors and run the listed controls. The only commit after it adds this section and changes no Lean file. The documentation check has no manual trigger. It was run locally before every commit that touched Markdown and passed each time. [Workflow run](https://github.com/VORSAR/pwfa/actions/runs/49142087524) · [Research checks](../../scripts/check-lean-experiments.sh)

## Reproduce the experiment

Work in a folder of your own. Check the Lean statements, build the [Lean simulator](../../scripts/experiments/first-trained-recall.lean) with the [native build commands](first-trained-recall.md#reproduce-the-measurement) and run both sets of controls.

```sh
run_dir=$(mktemp -d)
scorer=scripts/experiments/recall-scoring.lean
reference=scripts/experiments/competing-pattern-reference.lean
lake lean scripts/experiments/competing-episode-weights.lean -- -DwarningAsError=true
lean -c "$run_dir/pilot.c" scripts/experiments/first-trained-recall.lean
leanc -O3 -o "$run_dir/pilot" "$run_dir/pilot.c"
"$run_dir/pilot" --check
lean --run "$reference" --check
```

The next block runs the controls, the power-one replays and the six arms on one library. It scores each run with the scorer and the tally, reads the diagnostics, compares the two step sizes and replays each new arm with the explicit matrix. Use it for each of the three development libraries.

```sh
lib=docs/experiments/first-recall
out="$run_dir/$(basename "$lib")"
mkdir -p "$out"
lean --run "$scorer" --export-cues "$lib/schedule.tsv" > "$out/cues.tsv"
awk '{printf "word-%d\t%s\t................\n", NR, $0}' "$lib/words.txt" > "$out/clean.tsv"
for base in 20 40; do
  for control in gain-quarter gain-1 gain-4 gain-16; do
    "$run_dir/pilot" --compare-gains "$base" "$lib/words.txt" "$out/cues.tsv" "$out" "$control"
  done
done
for entry in power-1-gain-quarter:20 power-1-gain-1:80 power-1-gain-4:320 \
    power-2-gain-1:80 power-3-gain-1:80 power-5-gain-1:80 \
    power-2-gain-4:320 power-3-gain-4:320 power-5-gain-4:320; do
  arm=${entry%:*}
  primary=${entry#*:}
  for steps in "$primary" $((2 * primary)); do
    run="$out/$arm/steps-$steps"
    "$run_dir/pilot" --competing-patterns "$arm" "$steps" "$lib/words.txt" "$out/cues.tsv" "$run"
    lean --run "$scorer" "$lib/schedule.tsv" "$run/direct.tsv"
    lean --run "$reference" --tally "$lib/words.txt" "$lib/schedule.tsv" "$run/direct.tsv"
    lean --run "$reference" --tally-clean "$lib/words.txt" "$run/direct-clean.tsv"
    lean --run "$reference" --diagnostics "$lib/words.txt" "$lib/schedule.tsv" "$run/direct-diagnostics.tsv"
    lean --run "$reference" --diagnostics "$lib/words.txt" "$out/clean.tsv" "$run/direct-clean-diagnostics.tsv"
  done
  lean --run "$reference" --differences "$out/$arm/steps-$primary/direct.tsv" \
    "$out/$arm/steps-$((2 * primary))/direct.tsv"
  case "$arm" in power-1-*) continue ;; esac
  "$run_dir/pilot" --competing-patterns-matrix "$arm" "$primary" "$lib/words.txt" "$out/cues.tsv" \
    "$out/$arm/matrix-steps-$primary"
  lean --run "$reference" --differences "$out/$arm/steps-$primary/direct.tsv" \
    "$out/$arm/matrix-steps-$primary/direct.tsv"
done
lean --run "$reference" --paired "$lib/schedule.tsv" "$out/gain-1/steps-80/direct.tsv" \
  "$out/power-5-gain-1/steps-80/direct.tsv"
lean --run "$reference" --roster "$lib/words.txt" "$lib/schedule.tsv"
lean --run "$reference" --enumerate "$lib/words.txt"
```

The power-one replays and the controls must give the same files. For the original library:

```sh
for pair in gain-quarter:power-1-gain-quarter:20 gain-quarter:power-1-gain-quarter:40 \
    gain-1:power-1-gain-1:80 gain-1:power-1-gain-1:160 gain-4:power-1-gain-4:320 gain-4:power-1-gain-4:640; do
  control=${pair%%:*}
  rest=${pair#*:}
  replay=${rest%:*}
  steps=${rest#*:}
  for file in direct.tsv direct-clean.tsv weakest-score.txt; do
    cmp "$out/$control/steps-$steps/$file" "$out/$replay/steps-$steps/$file"
    cmp "$out/$control/steps-$steps/$file" "docs/experiments/longer-effective-time/original/$control/steps-$steps/$file"
  done
done
```

The `--roster` and `--enumerate` commands print the static references. The exhaustive rows take a few minutes per library when interpreted.

The confirmation run used the selected arm and its paired control only. Repeating it reproduces the archive. It is not a new run of the experiment.

```sh
lib=docs/experiments/fourth-library
out="$run_dir/fourth"
mkdir -p "$out"
lean --run "$scorer" --export-cues "$lib/schedule.tsv" > "$out/cues.tsv"
awk '{printf "word-%d\t%s\t................\n", NR, $0}' "$lib/words.txt" > "$out/clean.tsv"
for steps in 80 160; do
  "$run_dir/pilot" --competing-patterns power-5-gain-1 "$steps" "$lib/words.txt" "$out/cues.tsv" \
    "$out/power-5-gain-1/steps-$steps"
done
for base in 20 40; do
  "$run_dir/pilot" --compare-gains "$base" "$lib/words.txt" "$out/cues.tsv" "$out" gain-1
done
for arm in power-5-gain-1 gain-1; do
  lean --run "$scorer" "$lib/schedule.tsv" "$out/$arm/steps-80/direct.tsv"
  lean --run "$reference" --tally "$lib/words.txt" "$lib/schedule.tsv" "$out/$arm/steps-80/direct.tsv"
  lean --run "$reference" --tally-clean "$lib/words.txt" "$out/$arm/steps-80/direct-clean.tsv"
  lean --run "$reference" --differences "$out/$arm/steps-80/direct.tsv" "$out/$arm/steps-160/direct.tsv"
  for file in direct.tsv direct-clean.tsv weakest-score.txt; do
    cmp "$out/$arm/steps-80/$file" "docs/experiments/pattern-competition/fourth/$arm/steps-80/$file"
  done
done
lean --run "$reference" --paired "$lib/schedule.tsv" "$out/gain-1/steps-80/direct.tsv" \
  "$out/power-5-gain-1/steps-80/direct.tsv"
lean --run "$reference" --diagnostics "$lib/words.txt" "$lib/schedule.tsv" \
  "$out/power-5-gain-1/steps-80/direct-diagnostics.tsv"
lean --run "$reference" --roster "$lib/words.txt" "$lib/schedule.tsv"
```
