# One retrieval run with a decorrelating memory

On 2026-11-29 the owner directed that three ways of storing the words be tested in parallel branches under one shared protocol, and on 2026-12-13 directed that the work resume. This page belongs to the branch `experiment/decorrelating-memory`. It keeps retrieval as it is and changes only how the memory between sites is formed. The shared protocol fixes the cues, the endpoint, the gains, the numerics, the selection rule and the confirmation library for all three branches. [Shared protocol](parallel-storage-branches.md) · [Storage rules and Lean evaluation](../research/storage-rules-for-recall.md)

**This is an authorized experiment. It is not a design change.** The signed pair statistic, the equal episode weights, the learned retrieval field and the gain law stay in force. Nothing on this page adopts a storage rule or a gain. [Pair statistic](../decisions/ADR-123.md) · [Episode weights](../decisions/ADR-124.md) · [Learned field](../decisions/ADR-128.md) · [Gain law](../decisions/ADR-093.md)

## Resume here

- **State on 2026-12-13.** The experiment is complete and nothing is open on this branch. The protocol was frozen at `bc42f13`, the implementation is at `db39090`, the development runs are recorded at `ccc27fd`, the selection at `2aee928` and the confirmation at `aad820c`.
- **Result in brief.** On the fourth library the selected whole-field memory recovered 16/16 words in one run and the present memory at the same gain 8/16. These are development results. [Headline](#confirmation-on-the-fourth-library)
- **CI.** The Lean workflow passed on the implementation and on the confirmation commit. [Run IDs](#ci)
- **Not to be done.** No further arm may be run on the fourth library. Selecting a storage rule is a separate owner decision.
- **If the work is taken up again.** Build and run only in a directory that this branch alone uses, as the reproduce commands do with `mktemp -d`. The reason is recorded at the end of the post-implementation check.

## Background

Under the present rule every variant of retrieval recovers the two stored words that are mirror images of each other and loses the other two. A static calculation on sixteen symbols suggests the limit is the rule that stores the words. With the projection onto the span of the stored patterns in place of the present agreement counts, the same sign updates recover 14, 12 and 15 of the 16 scheduled cues on the three development libraries, against 9, 12 and 10. That calculation does not show that the oscillator reaches those figures in one run. Measuring whether it does is the purpose of this branch. A negative result is a full result. [Review of the earlier branches](parallel-one-run-review.md) · [Static executable](../../scripts/experiments/memory-rule-reference.lean)

## Frozen protocol

### The change to the memory

Let $N=128$ be the number of sites and $\theta^w$ the prepared field of stored word $w$, for the four words of a library. Write $a^w_i=\cos\theta^w_i$ and $b^w_i=\sin\theta^w_i$. The present held memory is

$$
M^0_{ij}=\frac14\sum_{w}\cos(\theta^w_i-\theta^w_j)=\frac14\sum_w\left(a^w_ia^w_j+b^w_ib^w_j\right)=C_{ij}+S_{ij}.
$$

$C$ is the cosine part and $S$ the sine part. Every stored word presents all sixteen bits, the cosine is even and the bumps of different bits do not overlap. The cosine field is therefore the same field $a$ for all four words: 1 on the 80 background sites, 0 at the 16 bit centers and the cosine of the shoulder angle at the 32 shoulder sites. So $C=aa^{\mathsf T}$. Call $a$ the **common pattern**. The sine field $b^w$ is the **word pattern**: $\pm1$ at a bit center, $\pm$ the sine of the shoulder angle at its two shoulders and 0 on the background. The word pattern of a mirror image is the negative of the word pattern of its word. [Encoder](first-trained-recall.md#protocol-fixed-before-observing-predictions) · [Held training](held-word-training.md#protocol-fixed-before-running-the-held-arm)

Let $\Pi_b$ be the orthogonal projection onto the span of the word patterns, with rank $r_b$. Let $\Pi$ be the orthogonal projection onto the span of the common pattern and the word patterns together, with rank $r$. For a library with one complementary pair and independent patterns, $r_b=3$ and $r=4$. Three memories are tested.

| Memory | Definition | What it changes |
|---|---|---|
| `words` | $C+\dfrac{\operatorname{tr}S}{r_b}\,\Pi_b$ | The sine part alone. The common part is the present one. |
| `field` | $\dfrac{\operatorname{tr}M^0}{r}\,\Pi$ | The whole memory. Every stored field is returned exactly. |
| `field-light` | $\dfrac{\operatorname{tr}S}{r_b}\,\Pi$ | The same projection as `field`, at the strength the present memory gives its word part. |

Retrieval is unchanged. With learned gain $g$ the velocity of site $i$ is $\dot\theta_i=\frac gN\sum_jM_{ij}\sin(\theta_j-\theta_i)$, for whichever memory $M$ the arm uses.

**How the rule is defined on the grid.** The static rule lives on sixteen symbols. On the grid a stored word is a field on 128 sites, and a memory returns it exactly only if it returns the common pattern and the word pattern with one and the same factor. `field` does that, on bit centers, shoulders and background alike. `words` is the direct lift of the static rule: restricted to the sixteen bit centers it is the static projection scaled to the trace of the present agreement block, and the common part is untouched. It is the smaller departure from the present design. It does not return a stored field exactly, because the common part and the word part then carry different strengths and every shoulder is turned. Both are named as arms, since which definition the oscillator needs is part of the question.

**How the memory is obtained.** By sequential steps, one per pattern, with the memory so far switched on. Start from the empty memory $P=0$. Take the words in file order, and for each word its cosine field and then its sine field. For a field $v$ form the part the memory does not yet return, $e=v-Pv$. If $e\cdot e\le10^{-20}\,v\cdot v$, nothing is learned. If $e\cdot e>10^{-6}\,v\cdot v$, set $P\leftarrow P+ee^{\mathsf T}/(e\cdot e)$. Anything in between stops the run, because the rule is then not defined for that library. $\Pi$ is the result for all fields, and $\Pi_b$ the result for the sine fields alone. The closed form $V(V^{\mathsf T}V)^{-1}V^{\mathsf T}$ over the independent patterns is the same matrix. Lean must show that for every order, and the executable must check it on every library. The step is not a purely local rule. It needs what the memory already returns for the held word, and one number shared by all sites. Whether oscillator dynamics can carry out such a step is not tested here.

**A word and its mirror image.** They count as one pattern. A real, symmetric memory cannot tell them apart: Lean must show that a memory which returns a field returns its mirror image with the same factor, and that the sequential step learns nothing from a mirror image. The span does not depend on how often a pattern is listed, so the complementary pair no longer counts twice. The mirror images of the two other words are returned exactly as well, although they are not stored words. A cue that settles on one of them is a miss.

**Independence.** If the kept patterns of a library are not independent the rule is undefined there. The run then stops, and the arm's 16 cues on that library count as failed.

### Arms and controls

Six new arms, named before running. Each memory runs at learned gains 1 and 4, as the shared protocol requires.

| Arm | Memory | Learned gain | Steps per time unit, primary and refined | Integration steps per cue, primary and refined |
|---|---|---:|---:|---:|
| `words-gain-1` | `words` | 1 | 80 and 160 | 3,200 and 6,400 |
| `words-gain-4` | `words` | 4 | 320 and 640 | 12,800 and 25,600 |
| `field-gain-1` | `field` | 1 | 80 and 160 | 3,200 and 6,400 |
| `field-gain-4` | `field` | 4 | 320 and 640 | 12,800 and 25,600 |
| `field-light-gain-1` | `field-light` | 1 | 80 and 160 | 3,200 and 6,400 |
| `field-light-gain-4` | `field-light` | 4 | 320 and 640 | 12,800 and 25,600 |

The controls are the present memory at learned gain ¼, 1 and 4, with 20 and 40, 80 and 160, and 320 and 640 steps per time unit. They are named `present-gain-quarter`, `present-gain-1` and `present-gain-4`. They use the existing held memory unchanged and must reproduce the archived predictions byte for byte, for the corrupted cues and the clean probes, at both step sizes. For the third library an archive exists at gain 4 only. Its controls at gain ¼ and gain 1 are produced here, archived and marked as new. [Archived controls](longer-effective-time) · [Third library at gain 4](second-harmonic-term/third/gain-4)

No other memory, gain, step size, readout time or readout is run. No arm is added after results are seen.

### Equal strength

The overall strength of a memory is measured by its trace, the sum of its eigenvalues. The present memory has a unit diagonal, so its trace is $N=128$.

- `words` and `field` have the same trace as the present memory. `words` also keeps the split of that trace between the common part and the word part.
- `field-light` has trace $r\operatorname{tr}S/r_b$, which is less than the present trace. Its strength on each pattern is the mean strength of the present word part.
- `field-light` is `field` multiplied by one number, $\rho=(\operatorname{tr}S/r_b)/(\operatorname{tr}M^0/r)$. With structural coupling off a memory multiplied by $\rho$ acts as the gain multiplied by $\rho$, and Lean has shown that the gain acts as a clock. The four arms of `field` and `field-light` therefore read one family of trajectories at four effective times. They are not four independent tests. [Gain as a clock](../../scripts/experiments/gain-as-step-count.lean)

Lean must show that a projection of rank $r$ multiplied by $t/r$ has trace $t$, and that the present memory has trace $N$. Before any retrieval the executable must check on every library that the traces are as stated, to within $10^{-9}N$, and stop otherwise.

The trace is one convention among several, and it counts the diagonal, which exerts no pull. The executable therefore also reports, for the present memory and each new memory on every library: the Frobenius norm, and the factor by which each kept pattern is returned, measured as $v^{\mathsf T}Mv/(v\cdot v)$. These are shown beside the results. A hand calculation from the encoder gives a shoulder angle of about 64.5°, $\operatorname{tr}S\approx42.06$ and $a\cdot a\approx85.94$ for every library, so a strength per pattern of 32 for `field` and about 14.02 for `field-light` and for the word part of `words`, and $\rho\approx0.438$. Lean has not reproduced these figures. The executable's strength report must give them before any arm is run, and the page is corrected if it gives others.

Two comparisons guard against a win by strength. The first is the paired control: every new arm is shown beside the present memory at the same gain. The second brackets the convention: the executable must report whether `field` returns every kept pattern with a smaller factor than four times the present memory does. If so, `field-gain-1` is weaker than `present-gain-4` on every stored pattern and in total, and a better result for it cannot be a matter of strength.

### The setting that gives back the present design

The new code forms every memory as a weighted sum of outer products of pattern fields. With the raw cosine and sine fields of the four words, each at the episode weight ¼, that sum is the present memory. This setting is run as `patterns-present` at learned gain ¼, 1 and 4. It must reproduce the archived control predictions byte for byte on the three development libraries at both step sizes, for the cues and the clean probes. In the executable's controls it must equal the existing held memory entry by entry to within $10^{-12}$. It is a guard on the new code path and is no candidate for selection.

### What stays fixed

Use the ±90° bit phases, the peak-one bump of radius 1/8 and no stimulus at an omitted position. Retrieve on the origin-aligned 16×8 grid with structural strength zero and zero learned lag. Release the cue at time zero and integrate with the existing midpoint step. Decode all sixteen symbols from the one trajectory at $t=40$ relative to the simultaneous origin, with the existing dead band of 0.000001. The memory is formed from the four training words only. Retrieval receives visible symbols only, and only the scorer reads targets and corruption labels. [Bit phases](../decisions/ADR-118.md) · [Learned lag](../decisions/ADR-129.md) · [Scoring rule](../decisions/ADR-122.md)

### Numerics

The steps per time unit are 80 times the gain at the primary size and 160 times the gain at the refined size. Gain times step is then 0.0125 and 0.00625 in every arm, its values in the archived runs. The executable derives the step count from the arm and accepts no other. Every symbol must agree between the two sizes. A disagreement is listed by library, arm, cue ID and position, and the arm is then labelled as not numerically confirmed.

### Endpoint and reports

Use the three development libraries with their 16 corrupted cues and four clean probes each. The primary endpoint is exact words out of all 16 scheduled cues per library from the one-run readout. For every arm and control report coverage, initially correct bits retained out of 192, flips corrected out of 32, omitted bits recovered out of 32, exact clean probes out of 4, whether all four clean words are still held at $t=40$, the decoded word of every clean probe that is no longer exact, the weakest anchored score among the decoded positions and the integration steps per cue. Count unresolved and failed answers as misses. Compare each new arm with the present memory at the same gain, paired by cue ID. Show the Hopfield, nearest-word and static decorrelating references on the same cues. [Original](first-recall/schedule.tsv) · [Second](queried-bit-recall/replication/schedule.tsv) · [Third](third-library/schedule.tsv) · [Comparator](../decisions/ADR-133.md)

### Diagnostics fixed in advance

- **Strength report.** Per library: ranks, traces, Frobenius norms and the return factor of each kept pattern, for the present memory and the three new ones.
- **Rest.** Per library and memory: the largest turning rate of any site when a clean stored word is presented. For `field` and `field-light` it must be below $10^{-12}$ and the run stops otherwise. For `words` it is reported.
- **Separately written calculation.** A calculation in different arithmetic that never forms the 128×128 matrix repeats every new arm at the primary step. It applies the patterns in factored form with complex numbers. Every symbol must agree with the simulator. A disagreement is listed by library, arm, cue ID and position. The same calculation reports the mean anchored score of the correctly presented, flipped and omitted positions, signed toward the target. It selects nothing and is not reproduced in Lean.
- **Where the misses went.** For every missed cue: its distance to its target, and whether it decoded exactly as another stored word or as a mirror image.

### Selection

Run all six new arms, the three controls and the `patterns-present` setting on the three development libraries at both step sizes first. Then select, among the six new arms, the one with the most exact words summed over the three development libraries at the primary step. Break ties in favour of the lower gain, then the smaller departure from the present design. The order of departure is `words`, then `field`, then `field-light`: the first changes the word part only, the second also changes the common part and keeps the total strength, the third changes the total as well. Selection uses the primary step even if a symbol differs at the refined step. The page then says so beside the headline figure. The controls and `patterns-present` are not candidates, because the confirmation pairs the selected arm with the present memory at the same gain. If no new arm recovers more words than its paired control, the page says so beside the headline.

### Confirmation

Only after the selection is committed and pushed, run the fourth library once: the selected arm and the present memory at the same gain, each at both step sizes, on the 16 corrupted cues and four clean probes. Report that pair as the headline. Before that run the fourth library is not opened, read, listed or run. Afterwards no other arm is run on it. Once its predictions are archived, the separately written calculation repeats the selected arm on it, and the existing static executable gives the decorrelating reference on its 16 cues. Both are checks on the archived run and change nothing in it. [Fourth library](fourth-library/schedule.tsv)

### Cost and records

The existing simulator takes about 0.4 milliseconds per integration step. One library needs about 4.9 million steps for the six arms, the three controls and the three `patterns-present` runs at both step sizes, or about 33 minutes of processor time. The three development libraries need about 100 minutes and the confirmation at most 10 more. Every arm is expected to finish and none will be dropped. Arms may run as separate processes at the same time. An interrupted run is restarted unchanged.

Archive the predictions of every arm, control and setting at both step sizes, with the clean probes and the weakest anchored score, under `docs/experiments/decorrelating-memory/`, together with the strength report of each library. Record negative and partial results in full. Every figure is a development result. The held-out benchmark stays untouched. [Mission criterion](../decisions/ADR-100.md)

### What Lean must state before the simulator is changed

A new standalone file states, for a real matrix $M$ and a field with cosine part $a$ and sine part $b$:

- If $M$ returns $a$ with factor $\lambda_a$ and $b$ with factor $\lambda_b$, the learned turning rate at site $i$ is $(\lambda_b-\lambda_a)\,a_ib_i$. With equal factors every site is at rest. With unequal factors every site where both parts are present is turned, which on the grid means every shoulder.
- A memory that returns a field returns its mirror image, and the mirror image is at rest as well.
- The closed form returns every pattern, is symmetric, is its own square and has trace equal to the number of independent patterns. Multiplied by $t/r$ its trace is $t$.
- One sequential step keeps the memory symmetric and its own square, returns the new pattern, keeps every pattern already returned, and stays inside the span of the patterns. A step on a pattern already returned, or on its mirror image, changes nothing.
- Starting from the empty memory, the sequential steps over any list that names every pattern at least once end at the closed form. The order and any repeats therefore do not matter.
- The present memory is the weighted sum of the outer products of its cosine and sine fields, and with weights that sum to one its trace is the number of sites.

Every statement must depend only on `propext`, `Classical.choice` and `Quot.sound`. The statements are identities about matrices. They follow no trajectory and say nothing about what a corrupted cue does.

### What the executable must check before any arm runs

On a fixed synthetic library that belongs to no experiment, with one complementary pair:

- The `patterns-present` setting equals the existing held memory entry by entry.
- The ranks are 3 and 4. Entries of $\Pi_b$ at bit centers and shoulders equal values worked out by hand for that library.
- The sequential result equals the closed form, and the reverse order gives the same matrix.
- `words` and `field` have trace 128. `field-light` is `field` times $\rho$.
- `field` returns the common pattern and every word pattern with factor 32, and every clean word and its mirror image is at rest. Under `words` a clean word is not at rest.
- The step counts are 80 and 160 times the gain for every arm.

The same checks, apart from the hand-worked entries, run on the actual library at the start of every arm.

## Bounded internal review

On 2026-12-13, against `54f5b0c`, the assistant, acting as internal reviewer, closed the following findings in the design before implementation. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

- **DM-01, definition on the grid.** The static rule is defined on sixteen symbols, and the grid adds 32 shoulders and 80 background sites that every word shares. Lifting the sixteen-symbol projection alone leaves the common part at one strength and the word part at another, and a stored field is then not returned: every shoulder is turned. Returning it exactly forces one factor for both parts. Name both definitions as arms, state the turning rate under two factors in Lean, and check in the executable that a clean word is at rest under `field` and is not under `words`.
- **DM-02, strength.** A stronger memory acts like a larger gain, and no single number compares two different matrices. The trace is equal for `words` and `field`, but it is dominated by the common part and it counts the diagonal, which exerts no pull. By the trace of the word part alone, `field` is stronger than the present memory. Close by fixing the trace as the stated measure and checking it in Lean and at run time; by adding `field-light`, which is nowhere stronger than the present memory; by reporting the Frobenius norm and the return factor of every pattern; and by the bracket against `present-gain-4`. Say beside every result which control it is paired with.
- **DM-03, storage and time apart.** `field-light` is `field` times a number, so the four arms read one family of trajectories at four effective times. More effective time alone raised recall in the earlier branches. Describe the four arms that way, make no claim that they are independent, and credit a storage effect only against the present memory at the same gain.
- **DM-04, mirror images.** The libraries contain a word and its mirror image. Listing both makes the closed form singular, and counting the pair twice is what the present rule does. Count them once. State in Lean that a real memory returns a field and its mirror image together, and that the sequential step learns nothing from a mirror image. Say that the mirror images of the two other words are at rest too, and score a cue that settles on one as a miss.
- **DM-05, how the memory is obtained.** The closed form needs a matrix inverse, which no site can compute. The vision asks that learning arise from changes in the relationships between patterns, and the recovered design trains words in sequence. Form the memory by sequential steps and prove in Lean that they end at the closed form in any order. State plainly that the step still needs the memory's own return for the held word and one shared number, and that no oscillator dynamics for it is tested. The error-driven branch tests iterative learning with a margin, and this branch does not.
- **DM-06, independence.** The rule is undefined when the kept patterns are dependent, and a nearly dependent set would give a badly conditioned memory. Fix the two thresholds in advance, stop the run between them, and count the arm's cues on that library as failed.
- **DM-07, present-design setting and controls.** A new code path could differ from the old one in ways no result would reveal. Run the present design through the new assembler at all three control gains and require the archived predictions byte for byte. Keep the existing held memory for the controls and leave every existing mode unchanged. Two controls on the third library have no archive. Produce them, archive them and mark them as new, since nothing earlier vouches for them.
- **DM-08, tipping points and rounding.** Under the projection a flipped center again starts where the pull of the word part vanishes, so what tips it could be rounding. Tie the step to the gain, require every symbol to agree between two step sizes, repeat every new arm with a separately written calculation in different arithmetic, keep the frozen dead band and record the weakest anchored score.
- **DM-09, validity of the new matrices.** The existing check demands a unit diagonal and entries within one. The new memories meet neither, and dropping the check would let a malformed matrix through. Replace it for the new arms by checks that are at least as strict: finite and symmetric entries, the stated trace, the return of every pattern and rest of every clean word where the definition promises it.
- **DM-10, clean words.** Under `field` a clean word does not move, so its clean probes are held by construction. That shows the stored word is a resting state. It does not show that the state attracts. Rounding seeds any unstable direction, so a held probe at gain 4 rules out only instabilities fast enough to grow within the run. Report clean probes for every arm, and take the corrupted cues as the test of attraction.
- **DM-11, selection and confirmation.** Forty-eight development cues and six arms invite a best-of-six reading. Name the arms, the selection rule and the order of departure before running. Report every arm. Take the headline from one run of the fourth library with a paired control at the same gain. Keep the fourth library unopened until the selection is pushed, and run nothing else on it.
- **DM-12, inputs and scoring.** Form the memory from the training words alone. Give retrieval the visible symbols only and keep targets and corruption labels with the scorer and the tallies. Count all scheduled cues.
- **DM-13, what may be claimed.** The static figures say what sign updates allow on sixteen symbols. The arms depart from the equal episode weights of ADR-124, since the complementary pair no longer counts twice. A different memory would also change the matched comparator of ADR-133, so the static decorrelating reference is shown beside the Hopfield reference. Claim nothing about the mission criterion. Selecting a storage rule is a separate owner decision.

This scope authorizes the six new arms, the three controls, the present-design setting and one confirmation run. It adopts no storage rule. [Shared review](parallel-storage-branches.md#bounded-internal-review)

## Post-implementation check

Made on 2026-12-13, before any new arm was run on any library. [Lean statements](../../scripts/experiments/decorrelating-memory.lean) · [Simulator](../../scripts/experiments/first-trained-recall.lean) · [Separate checks](../../scripts/decorrelating-memory-checks.py)

- **Lean.** The statements file compiles with warnings treated as errors and contains no admitted proof. Its 21 statements depend only on the three standard axioms. They cover every item of the frozen list. Two deliberately damaged copies were rejected: a wrong factor in the rest statement, and the sequential statement without the requirement that every pattern is listed. Lean's step tests for a remainder that is exactly zero. The executable uses the two frozen thresholds in its place and checks its result against the closed form numerically.
- **Simulator controls.** They pass both compiled and interpreted, and they include every item of the frozen list for the executable. Nine deliberate faults were each caught by a control: a wrong index in the outer product, a wrong divisor in the step, a step that learns the whole pattern in place of the part not yet returned, the word-part strength in `field`, `words` without its common part, `words` over the whole span, `field-light` over the word span, a cosine field in place of the sine field, and a wrong episode weight. The rule for the step counts is enforced when an arm starts. Six requests with an unnamed arm or another step count were refused.
- **Controls.** Run through the new mode, the present memory at gain ¼, 1 and 4 reproduced the archived predictions, clean probes and weakest scores byte for byte on the original and second libraries at both step sizes, and on the third library at gain 4. The `patterns-present` setting reproduced the same archives byte for byte. For the third library at gain ¼ and gain 1 no earlier archive exists. Those four control runs are new, and nothing earlier vouches for them. The `patterns-present` setting is identical to them byte for byte. [Archive](decorrelating-memory)
- **Earlier modes.** Five earlier modes, replayed on the original library, reproduced their archives byte for byte: the gain mode at gain ¼, the spatial mode at zero lag and quarter strength, the held mode, the alphabet mode, and the second-harmonic mode at gain 4 with strength ¼ at its primary step. For the alphabet mode the ±45° arm was compared in full, with its one-run and hidden-bit readouts and its weakest score, and the ±90° arm in its hidden-bit readouts.
- **Strength.** On each of the three development libraries the strength report gives ranks 3 and 4, a cosine trace of 85.936162, a sine trace of 42.063838, a strength per pattern of 32 for `field` and 14.021279 for `field-light` and the word part of `words`, and $\rho=0.438165$. These are the hand figures of the frozen protocol. The report does not print the shoulder angle, and the two traces depend on it. `words` and `field` have trace 128 and `field-light` 56.085117. On all three libraries `field` returns every kept pattern with a smaller factor than four times the present memory does. Under `field` and `field-light` the largest turning rate of a clean word or mirror image at unit gain is below $3\times10^{-16}$. Under `words` it is between 0.22 and 0.25, against 0.25 to 0.28 for the present memory. [Original](decorrelating-memory/original/strength.txt) · [Second](decorrelating-memory/second/strength.txt) · [Third](decorrelating-memory/third/strength.txt)
- **Separate calculation.** It reproduced the archived control of the original library at gain ¼, 320 symbols. On the synthetic library of the controls it agreed with the simulator on all 320 symbols for each of the three new memories at gain 1 and for `field` at gain 4. The synthetic library belongs to no experiment and its counts are not reported.
- **Research checks.** The full collection of research checks passed locally and in CI run 49132481688 on `db39090`, with the new statements file and the changed simulator.

**Build path.** The first native build of this branch was placed at `run/pilot` in the scratch directory of the session, with its outputs beside it under `run/` and the deliberate faults under `mutants/`. That scratch directory is shared by the workers that run in parallel, and another worker built its own simulator to the same path. This was noticed when the file at that path printed a usage text that was not this branch's. That text named a mode of another branch. Nothing else of another branch was read, and no other worker's directory was opened. Everything that had passed through the shared paths was treated as suspect. The simulator was rebuilt in a directory made with `mktemp -d` that this branch alone uses, from the source committed at `db39090`. Its checksum is recorded there and is checked before every run. From that build the controls of the executable, the 36 control and `patterns-present` runs, the three strength reports, the nine deliberate faults, the five replays of earlier modes and the comparisons with the separate calculation were all run again. Every statement above rests on the second run, and the archive holds its files only. Nothing changed: the 108 prediction and score files of the first run were identical byte for byte to those of the second. Three strength reports had been written empty by the foreign binary. They were found before any commit and were replaced. No new arm had been run on any library of the experiment, through either path.

## Results on the development libraries at t=40

The runs used the simulator at `db39090`, built in a private directory, with the protocol frozen at `bc42f13`. Every figure is a development result. The table uses the primary step. [Predictions](decorrelating-memory)

| Library | Arm | Exact words | Coverage | Initially correct bits retained | Flips corrected | Omitted bits recovered | Exact clean probes | All four clean words held | Weakest anchored score | Integration steps per cue |
|---|---|---:|---:|---:|---:|---:|---:|---|---:|---:|
| Original | `present-gain-quarter` | 0/16 | 16/16 | 192/192 | 0/32 | 30/32 | 4/4 | yes | 0.112412 | 800 |
| Original | `present-gain-1` | 7/16 | 16/16 | 192/192 | 22/32 | 30/32 | 4/4 | yes | 0.011083 | 3,200 |
| Original | `present-gain-4` | 8/16 | 16/16 | 162/192 | 25/32 | 29/32 | 2/4 | no | 0.581491 | 12,800 |
| Original | `words-gain-1` | 2/16 | 16/16 | 192/192 | 12/32 | 32/32 | 4/4 | yes | 0.014564 | 3,200 |
| Original | `words-gain-4` | 11/16 | 16/16 | 183/192 | 32/32 | 31/32 | 1/4 | no | 0.001227 | 12,800 |
| Original | `field-gain-1` | 15/16 | 16/16 | 192/192 | 31/32 | 32/32 | 4/4 | yes | 0.004759 | 3,200 |
| Original | `field-gain-4` | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | yes | 0.999653 | 12,800 |
| Original | `field-light-gain-1` | 11/16 | 16/16 | 192/192 | 24/32 | 32/32 | 4/4 | yes | 0.009085 | 3,200 |
| Original | `field-light-gain-4` | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | yes | 0.971098 | 12,800 |
| Second | `present-gain-quarter` | 0/16 | 16/16 | 192/192 | 0/32 | 29/32 | 4/4 | yes | 0.056425 | 800 |
| Second | `present-gain-1` | 5/16 | 16/16 | 192/192 | 17/32 | 27/32 | 4/4 | yes | 0.003263 | 3,200 |
| Second | `present-gain-4` | 8/16 | 16/16 | 157/192 | 27/32 | 24/32 | 2/4 | no | 0.520227 | 12,800 |
| Second | `words-gain-1` | 0/16 | 16/16 | 192/192 | 2/32 | 30/32 | 4/4 | yes | 0.014021 | 3,200 |
| Second | `words-gain-4` | 14/16 | 16/16 | 186/192 | 29/32 | 29/32 | 4/4 | yes | 0.015790 | 12,800 |
| Second | `field-gain-1` | 15/16 | 16/16 | 189/192 | 30/32 | 31/32 | 4/4 | yes | 0.558491 | 3,200 |
| Second | `field-gain-4` | 15/16 | 16/16 | 189/192 | 30/32 | 31/32 | 4/4 | yes | 0.999652 | 12,800 |
| Second | `field-light-gain-1` | 6/16 | 16/16 | 192/192 | 16/32 | 32/32 | 4/4 | yes | 0.008363 | 3,200 |
| Second | `field-light-gain-4` | 15/16 | 16/16 | 189/192 | 30/32 | 31/32 | 4/4 | yes | 0.942427 | 12,800 |
| Third | `present-gain-quarter` | 0/16 | 16/16 | 192/192 | 0/32 | 30/32 | 4/4 | yes | 0.014572 | 800 |
| Third | `present-gain-1` | 5/16 | 16/16 | 185/192 | 18/32 | 29/32 | 3/4 | no | 0.046784 | 3,200 |
| Third | `present-gain-4` | 8/16 | 16/16 | 156/192 | 22/32 | 26/32 | 2/4 | no | 0.604060 | 12,800 |
| Third | `words-gain-1` | 1/16 | 16/16 | 192/192 | 13/32 | 31/32 | 4/4 | yes | 0.006719 | 3,200 |
| Third | `words-gain-4` | 4/16 | 16/16 | 169/192 | 23/32 | 29/32 | 0/4 | no | 0.006653 | 12,800 |
| Third | `field-gain-1` | 15/16 | 16/16 | 190/192 | 30/32 | 31/32 | 4/4 | yes | 0.743128 | 3,200 |
| Third | `field-gain-4` | 15/16 | 16/16 | 190/192 | 30/32 | 31/32 | 4/4 | yes | 0.998851 | 12,800 |
| Third | `field-light-gain-1` | 4/16 | 16/16 | 190/192 | 15/32 | 31/32 | 4/4 | yes | 0.044205 | 3,200 |
| Third | `field-light-gain-4` | 15/16 | 16/16 | 190/192 | 30/32 | 31/32 | 4/4 | yes | 0.933797 | 12,800 |

Every answer was complete, for the cues and for the clean probes. Every symbol of every arm and control repeated at the refined step, which doubles the steps per cue. The `patterns-present` setting gave the control's files byte for byte at all three gains, so its rows are the control rows. On the same cues the Hopfield reference recovers 9/16, 12/16 and 10/16 words on the original, second and third library. The static decorrelating rule recovers 14/16, 12/16 and 15/16, and nearest-word lookup 16/16 on each. [Static executable](../../scripts/experiments/memory-rule-reference.lean) · [Comparator](../decisions/ADR-133.md)

### Exact words summed over the three libraries

| Arm | Original | Second | Third | Sum out of 48 |
|---|---:|---:|---:|---:|
| `present-gain-quarter`, control | 0 | 0 | 0 | 0 |
| `present-gain-1`, control | 7 | 5 | 5 | 17 |
| `present-gain-4`, control | 8 | 8 | 8 | 24 |
| `words-gain-1` | 2 | 0 | 1 | 3 |
| `words-gain-4` | 11 | 14 | 4 | 29 |
| `field-gain-1` | 15 | 15 | 15 | 45 |
| `field-gain-4` | 16 | 15 | 15 | 46 |
| `field-light-gain-1` | 11 | 6 | 4 | 21 |
| `field-light-gain-4` | 16 | 15 | 15 | 46 |
| Hopfield network, static reference | 9 | 12 | 10 | 31 |
| Static decorrelating rule, reference | 14 | 12 | 15 | 41 |
| Nearest stored word, static reference | 16 | 16 | 16 | 48 |

### Each new arm against the present memory at the same gain

Paired by cue ID with the Lean scorer. The control of an arm at gain 1 is `present-gain-1`, and at gain 4 `present-gain-4`.

| Library | Arm | Exact in both | Exact in the arm only | Exact in the control only | Exact in neither |
|---|---|---:|---:|---:|---:|
| Original | `words-gain-1` | 2 | 0 | 5 | 9 |
| Original | `words-gain-4` | 6 | 5 | 2 | 3 |
| Original | `field-gain-1` | 7 | 8 | 0 | 1 |
| Original | `field-gain-4` | 8 | 8 | 0 | 0 |
| Original | `field-light-gain-1` | 6 | 5 | 1 | 4 |
| Original | `field-light-gain-4` | 8 | 8 | 0 | 0 |
| Second | `words-gain-1` | 0 | 0 | 5 | 11 |
| Second | `words-gain-4` | 7 | 7 | 1 | 1 |
| Second | `field-gain-1` | 4 | 11 | 1 | 0 |
| Second | `field-gain-4` | 7 | 8 | 1 | 0 |
| Second | `field-light-gain-1` | 2 | 4 | 3 | 7 |
| Second | `field-light-gain-4` | 7 | 8 | 1 | 0 |
| Third | `words-gain-1` | 0 | 1 | 5 | 10 |
| Third | `words-gain-4` | 3 | 1 | 5 | 7 |
| Third | `field-gain-1` | 4 | 11 | 1 | 0 |
| Third | `field-gain-4` | 7 | 8 | 1 | 0 |
| Third | `field-light-gain-1` | 2 | 2 | 3 | 9 |
| Third | `field-light-gain-4` | 7 | 8 | 1 | 0 |

### What the arms show

- **The whole-field memory recovers 15 or 16 of 16 words on every library.** `field-gain-1` recovers 15, 15 and 15, and `field-gain-4` 16, 15 and 15, against 7, 5 and 5 and 8, 8 and 8 for the present memory at the same gains. All four clean words are held in every `field` and `field-light` run. At gain 4 every cue of the two words outside the complementary pair is exact, 24 of 24 over the three libraries.
- **Strength does not explain it.** `field-gain-1` returns every kept pattern with a smaller factor than `present-gain-4` does, 32 against at least 46.9, and it recovers 45 of 48 words against 24. `field-light-gain-4` has a smaller trace and a smaller Frobenius norm than the present memory and recovers 16, 15 and 15, against 8, 8 and 8 for `present-gain-4`. In the earlier branch the present memory at gains 8 and 16 recovered the same eight cues as at gain 4 on the original and second libraries. [Longer effective time](one-run-recall-with-longer-effective-time.md#results-at-t40)
- **Correction to DM-02.** The review called `field-light` nowhere stronger than the present memory. That holds for the trace, the Frobenius norm, the common pattern, the pattern of the complementary pair and the mean over the word patterns. It does not hold for every single pattern. On the four libraries the present memory returns the patterns of its two unpaired words with factors between 10.7 and 16.7. `field-light` returns each with 14.02, which is up to about 1.3 times as much. The frozen review text is left as it was written. The comparison that is free of this point is `field-gain-1` against `present-gain-4`.
- **The four whole-field arms are one family read at four times.** Counted in time units of `field` at unit gain, `field-light-gain-1`, `field-gain-1`, `field-light-gain-4` and `field-gain-4` read at about 17.5, 40, 70.1 and 160. They recover 21, 45, 46 and 46 words. At 17.5, 41 of 96 flips still read as presented. Between 70.1 and 160 no decoded symbol of any cue changes, and between 40 and 160 one symbol does.
- **The direct lift of the static rule does worse.** `words-gain-1` recovers 3 of 48 words, fewer than its control. `words-gain-4` recovers 11, 14 and 4. It loses three clean words on the original library and all four on the third, and it overwrites 9, 6 and 23 initially correct bits. Lean shows that this memory turns every shoulder of a stored word, because its common part and its word part carry different strengths. [Lean statements](../../scripts/experiments/decorrelating-memory.lean)
- **Three cues are missed by the selected family.** On the original library cue `016` is one bit from its target at `field-gain-1` and exact at gain 4. On the second library cue `001` decodes exactly as word 3 in place of word 1. On the third library cue `010` decodes exactly as the mirror image of word 3 in place of word 1. These two answers do not change between gain 1 and gain 4, and the present memory at gain 4 answers both cues correctly.

### Diagnostics fixed in advance

**Strength.** The trace is the matched quantity. The return factor of a pattern $v$ is $v^{\mathsf T}Mv/(v\cdot v)$. The last column is the largest turning rate of any site at unit gain when a clean stored word is presented. [Original](decorrelating-memory/original/strength.txt) · [Second](decorrelating-memory/second/strength.txt) · [Third](decorrelating-memory/third/strength.txt)

| Library | Memory | Trace | Frobenius norm | Return factor, common pattern | Word pattern of the pair | Third word | Fourth word | Largest turning rate of a clean word |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Original | `present` | 128.000 | 90.610 | 85.992 | 24.318 | 12.718 | 16.661 | 2.734588e-1 |
| Original | `words` | 128.000 | 89.377 | 86.015 | 14.021 | 14.251 | 14.251 | 2.375769e-1 |
| Original | `field` | 128.000 | 64.000 | 32.000 | 32.000 | 32.000 | 32.000 | 2.498002e-16 |
| Original | `field-light` | 56.085 | 28.043 | 14.021 | 14.021 | 14.021 | 14.021 | 1.457168e-16 |
| Second | `present` | 128.000 | 90.048 | 85.964 | 22.404 | 11.888 | 11.888 | 2.526416e-1 |
| Second | `words` | 128.000 | 89.330 | 85.966 | 14.079 | 14.079 | 14.079 | 2.265006e-1 |
| Second | `field` | 128.000 | 64.000 | 32.000 | 32.000 | 32.000 | 32.000 | 1.804112e-16 |
| Second | `field-light` | 56.085 | 28.043 | 14.021 | 14.021 | 14.021 | 14.021 | 9.020562e-17 |
| Third | `present` | 128.000 | 90.242 | 86.006 | 22.733 | 14.361 | 11.732 | 2.713024e-1 |
| Third | `words` | 128.000 | 89.427 | 86.067 | 14.079 | 14.251 | 14.251 | 2.422629e-1 |
| Third | `field` | 128.000 | 64.000 | 32.000 | 32.000 | 32.000 | 32.000 | 2.498002e-16 |
| Third | `field-light` | 56.085 | 28.043 | 14.021 | 14.021 | 14.021 | 14.021 | 1.387779e-16 |
On every library `field` returns each kept pattern with a smaller factor than four times the present memory does. The ranks are 3 and 4 on every library.

**Separate calculation.** The separately written calculation never forms the matrix. It reproduced all 5,760 symbols of the six new arms on the three libraries at the primary step, cues and clean probes together. It also gave the mean anchored score of each kind of position, signed toward the target. A presented bit starts at ±1 and an omitted bit at 0. The means are not reproduced in Lean. [Script](../../scripts/decorrelating-memory-checks.py)

| Library | Arm | Correctly presented | Flipped | Omitted |
|---|---|---:|---:|---:|
| Original | `words-gain-1` | +0.7069 | -0.1900 | +0.6402 |
| Original | `words-gain-4` | +0.4411 | +0.3734 | +0.3312 |
| Original | `field-gain-1` | +0.9864 | +0.9311 | +0.9854 |
| Original | `field-gain-4` | +1.0000 | +0.9999 | +1.0000 |
| Original | `field-light-gain-1` | +0.9669 | +0.1833 | +0.9345 |
| Original | `field-light-gain-4` | +0.9973 | +0.9941 | +0.9972 |
| Second | `words-gain-1` | +0.8280 | -0.6724 | +0.6379 |
| Second | `words-gain-4` | +0.5968 | +0.4568 | +0.4919 |
| Second | `field-gain-1` | +0.9625 | +0.8412 | +0.9267 |
| Second | `field-gain-4` | +0.9687 | +0.8750 | +0.9375 |
| Second | `field-light-gain-1` | +0.9698 | -0.0909 | +0.8715 |
| Second | `field-light-gain-4` | +0.9674 | +0.8741 | +0.9367 |
| Third | `words-gain-1` | +0.6729 | -0.1518 | +0.6577 |
| Third | `words-gain-4` | +0.4679 | +0.2767 | +0.5584 |
| Third | `field-gain-1` | +0.9624 | +0.8340 | +0.9283 |
| Third | `field-gain-4` | +0.9791 | +0.8749 | +0.9375 |
| Third | `field-light-gain-1` | +0.9512 | -0.0853 | +0.8999 |
| Third | `field-light-gain-4` | +0.9755 | +0.8684 | +0.9363 |

**Clean probes that are no longer exact.** Under `words-gain-4` on the original library `word-1` and `word-4` both decode as `0111010001110001` and `word-2` as `1000101110001110`, with two bits changed in each. On the third library `word-1` decodes as `1010100101010101` and the three others as `0101011010101010`, with 3, 3, 2 and 4 bits changed. No other new arm loses a clean probe. The control loses two clean words at gain 4 on every library and one at gain 1 on the third.

**Where the misses went.** In the `field` and `field-light` arms at gain 4 the two missed cues decode exactly as another stored word and as a mirror image, as listed above. In the slower arms, `words-gain-1`, `field-light-gain-1` and `field-gain-1` on the original library, every missed cue but one is one to three bits from its own target and is no stored word or mirror image. The exception is cue `010` of the third library under `field-light-gain-1`, which is already the mirror image of word 3. Under `words-gain-4` the two missed cues of the second library decode exactly as another stored word, six bits from the target. Its misses on the original and third libraries are two to four bits from the target and are no stored word. The weakest anchored score of any new arm was 0.001227, about 1,200 times the dead band, and no decoded symbol was unresolved. [Tally script](../../scripts/decorrelating-memory-checks.py)

## Selection

Summed over the three development libraries at the primary step, the six new arms recovered 3, 29, 45, 46, 21 and 46 words out of 48, in the order `words-gain-1`, `words-gain-4`, `field-gain-1`, `field-gain-4`, `field-light-gain-1` and `field-light-gain-4`. `field-gain-4` and `field-light-gain-4` tie at 46. Both run at gain 4, so the rule for the lower gain does not separate them. The frozen order of departure places `field` before `field-light`. **The selected arm is `field-gain-4`.** Its paired control on the fourth library is `present-gain-4`, which recovered 24 of the same 48 words.

Every symbol of the selected arm agreed between the two step sizes on all three libraries, and the separate calculation reproduced every one. `field-gain-1` recovered one word fewer, 45, with a quarter of the integration steps. It is not run on the fourth library, because the shared protocol allows the selected arm and its control only. The selection was made before the fourth library was opened, read, listed or run.

## Confirmation on the fourth library

**Headline.** On the fourth library the selected arm, `field-gain-4`, recovered **16/16** corrupted words in one run. The present memory at the same gain, `present-gain-4`, recovered **8/16** on the same cues. Both ran once, after the selection was pushed at `2aee928`, with the simulator at `db39090`. Both are development results. [Predictions](decorrelating-memory/fourth) · [Fourth library](fourth-library/schedule.tsv)

| Fourth library | Exact words | Coverage | Initially correct bits retained | Flips corrected | Omitted bits recovered | Exact clean probes | All four clean words held | Weakest anchored score | Integration steps per cue |
|---|---:|---:|---:|---:|---:|---:|---|---:|---:|
| `field-gain-4`, selected arm | 16/16 | 16/16 | 192/192 | 32/32 | 32/32 | 4/4 | yes | 0.999619 | 12,800 |
| `present-gain-4`, paired control | 8/16 | 16/16 | 147/192 | 27/32 | 26/32 | 2/4 | no | 0.068711 | 12,800 |
| Hopfield network on the present memory, static reference | 15/16 | | | | | | | | |
| Static decorrelating rule, reference | 16/16 | | | | | | | | |
| Nearest stored word, static reference | 16/16 | | | | | | | | |

The table uses the primary step. Every symbol of both runs repeated at the refined step, with 25,600 steps per cue. Every answer was complete.

- **The pair, cue by cue.** Eight cues are exact in both runs and eight in the selected arm only: `001`, `002`, `005`, `006`, `008`, `009`, `014` and `015`. None is exact in the control only, and none is missed by both. The eight cues gained are the eight cues of the two words outside the complementary pair. The control decoded each of them exactly as a word of the pair, six or eight bits from its target. Its clean probes `word-3` and `word-4` decode as word 1 and word 2, with six and eight bits changed.
- **The static references.** The Hopfield network on the present memory recovers 15 of these 16 cues, as the shared protocol states. In one run the oscillator with the present memory reached 8, so on this library it stays well below what its own memory allows in a static calculation. The selected arm reached the 16 that the static decorrelating rule and nearest-word lookup also recover. Against the Hopfield reference it is one cue ahead. That margin is no measure of the mission criterion. [Static executable](../../scripts/experiments/memory-rule-reference.lean)
- **Strength on this library.** The ranks are 3 and 4 and the strengths per pattern are 32 and 14.021279, as on the development libraries. The present memory returns the common pattern with factor 86.021 and the three kept word patterns with 21.919, 11.830 and 10.746. `field` returns each with 32, less than four times the present factor in every case. [Strength report](decorrelating-memory/fourth/strength.txt)
- **Checks on the archived run.** The separate calculation reproduced all 320 symbols of the selected arm, with mean anchored scores of +1.0000 for the correctly presented, flipped and omitted positions. The Lean scorer and the separate tally agree on every count. The scorer finds 16 distinct visible cues and none shared between targets, as the shared protocol states.
- **What was run on the fourth library.** The strength report, the two arms at two step sizes each, the separate calculation of the selected arm, the static reference executable and the scorer. Nothing else. The control has no earlier archive on this library. It is new, and nothing earlier vouches for it.

**All four libraries.** With the selected arm one run recovered 16, 15 and 15 of 16 words on the three development libraries and 16 on the fourth. The present memory at the same gain recovered 8 on each. The selected arm kept every clean word on all four libraries. The three development figures took part in the selection, and the fourth did not.

**Verification.** The protocol was frozen before the implementation, the implementation before any run of a new arm, and the selection before the fourth library was opened. Every symbol agreed between the two step sizes in all 36 pairs of arm and library on the development libraries, the controls and the present-design setting included, and in the two runs of the fourth library, with 320 symbols each. The separate calculation reproduced all 5,760 symbols of the new arms on the development libraries and the 320 of the selected arm on the fourth. The Lean scorer reproduced the exact-word, coverage, flip and omitted-bit counts from the archived files, and the separate tally agreed and supplied the retained bits, the clean-probe words and the destinations of the misses. A fresh native build in another private directory reproduced the archived files of one control and one new arm on the original library, and its strength report, byte for byte. These are development results. The held-out benchmark and independent Gate 1 remain open. [Review gates](../verification/review-gates.md)

## Limits

- **Development results.** The figures rest on 48 development cues and 16 confirmation cues, on four libraries of four 16-bit words with one complementary pair each, under one corruption rule. The selection was made among six arms on the development libraries, and the headline comes from one run of the fourth library. Nothing here speaks to the mission criterion. The held-out benchmark stays untouched. [Mission criterion](../decisions/ADR-100.md)
- **The memory is computed and is not learned by the oscillator.** The sequential step needs what the memory already returns for the held word and one number shared by all sites. No oscillator dynamics that carries out such a step was tested. The words were held clean while the memory was formed, as in the present held training.
- **Capacity is untested.** The rule needs independent patterns. With four words the whole-field projection has rank 4 on 128 sites. How recall changes with more words, longer words or other corruption rates is open.
- **Mirror images.** A real symmetric memory holds the mirror image of every stored word. For the two words outside the complementary pair that image is not a stored word, and one development cue settled on one. Nearest-word lookup among the four stored words does not face these extra states.
- **Strength is matched by one convention.** By the trace of the whole memory `field` equals the present memory. By strength per word pattern it is 2.28 times the mean of the present word part, 32 against 14.02. `field-light` sets the strength per pattern to that mean and recovered the same words at gain 4 on the development libraries. On single patterns of the unpaired words it still exceeds the present memory, by a factor of up to about 1.3. It was not run on the fourth library.
- **One family of trajectories.** The four whole-field arms read one family at four effective times. The experiment separates the storage rule from effective time only through the paired control at the same gain.
- **The comparator changes with the memory.** The matched comparator of ADR-133 is a Hopfield network on the same stored memory. On the decorrelating memory the static sign updates recover more than on the present one, so the comparison that the mission criterion needs is against that figure and is not made here. Nearest-word lookup recovers every scheduled cue of all four libraries. [Comparator](../decisions/ADR-133.md)
- **Departure from accepted decisions.** The arms give up the equal episode weights of ADR-124, because the complementary pair no longer counts twice, and they run at learned gains above the ¼ of ADR-093. Both remain in force. Adopting a storage rule or a gain is a separate owner decision. [Episode weights](../decisions/ADR-124.md) · [Gain law](../decisions/ADR-093.md)
- **Clean probes under the whole-field memory.** A clean word is at rest there by construction. A held probe shows a resting state and rules out only instabilities fast enough to grow from rounding within the run.
  *Correction, 2026-12-14.* A stronger statement is now proved in Lean: for a stored field, no phase displacement other than a common turn stays in the stored subspace. Stability of the flow is still to be proved. [Stored fields on the grid](../research/stored-fields-on-the-grid.md)
- **Review.** The review is internal. The separate calculation was written by the same hand as the simulator, so it guards against slips in the code and not against a shared misreading. Independent Gate 1 remains open. [Review gates](../verification/review-gates.md)

## Reproduce the runs

Build the [Lean simulator](../../scripts/experiments/first-trained-recall.lean) in a directory of your own. The new mode takes one named arm and its steps per time unit, which must be 80 or 160 times the gain of the arm. Each arm is its own process, so arms can run side by side. Each output folder holds the predictions, the clean probes and the weakest anchored score, as in the archive.

```sh
run_dir=$(mktemp -d)
scorer=scripts/experiments/recall-scoring.lean
checks=scripts/decorrelating-memory-checks.py
lake lean scripts/experiments/decorrelating-memory.lean -- -DwarningAsError=true
lean -c "$run_dir/simulator.c" scripts/experiments/first-trained-recall.lean
leanc -O3 -o "$run_dir/simulator" "$run_dir/simulator.c"
"$run_dir/simulator" --check
for pair in original:docs/experiments/first-recall \
    second:docs/experiments/queried-bit-recall/replication third:docs/experiments/third-library; do
  lib=${pair#*:}; out="$run_dir/${pair%%:*}"; mkdir -p "$out"
  lean --run "$scorer" --export-cues "$lib/schedule.tsv" > "$out/cues.tsv"
  awk '{printf "word-%d\t%s\t................\n", NR, $0}' "$lib/words.txt" > "$out/clean.tsv"
  "$run_dir/simulator" --stored-strength "$lib/words.txt" > "$out/strength.txt"
  for arm in present-gain-quarter:20 present-gain-1:80 present-gain-4:320 \
      patterns-present-gain-quarter:20 patterns-present-gain-1:80 patterns-present-gain-4:320 \
      words-gain-1:80 words-gain-4:320 field-gain-1:80 field-gain-4:320 \
      field-light-gain-1:80 field-light-gain-4:320; do
    name=${arm%%:*}; primary=${arm#*:}; refined=$((2 * primary))
    for steps in "$primary" "$refined"; do
      "$run_dir/simulator" --stored-memory "$name" "$steps" "$lib/words.txt" "$out/cues.tsv" \
        "$out/$name/steps-$steps"
    done
    lean --run "$scorer" "$lib/schedule.tsv" "$out/$name/steps-$primary/direct.tsv"
    lean --run "$scorer" "$out/clean.tsv" "$out/$name/steps-$primary/direct-clean.tsv"
    python3 "$checks" agree "$out/$name/steps-$primary/direct.tsv" "$out/$name/steps-$refined/direct.tsv"
    python3 "$checks" tally "$lib/schedule.tsv" "$lib/words.txt" \
      "$out/$name/steps-$primary/direct.tsv" "$out/$name/steps-$primary/direct-clean.tsv"
    case "$name" in present-*|patterns-*) continue ;; esac
    python3 "$checks" factored "$name" "$lib/words.txt" "$out/cues.tsv" "$out/$name/separate.tsv" \
      "$out/$name/scores.tsv"
    cat "$out/$name/steps-$primary/direct.tsv" "$out/$name/steps-$primary/direct-clean.tsv" \
      > "$out/$name/simulator.tsv"
    python3 "$checks" agree "$out/$name/simulator.tsv" "$out/$name/separate.tsv"
    lean --run "$scorer" --compare-durations "$lib/schedule.tsv" \
      "$out/present-gain-${name##*-}/steps-$primary/direct.tsv" "$out/$name/steps-$primary/direct.tsv"
  done
done
```

The paired scorer labels its two inputs by training duration. Here the first input is the control and the second is the new arm. The confirmation used the selected arm and its paired control only.

```sh
lib=docs/experiments/fourth-library; out="$run_dir/fourth"; mkdir -p "$out"
lean --run "$scorer" --export-cues "$lib/schedule.tsv" > "$out/cues.tsv"
awk '{printf "word-%d\t%s\t................\n", NR, $0}' "$lib/words.txt" > "$out/clean.tsv"
"$run_dir/simulator" --stored-strength "$lib/words.txt" > "$out/strength.txt"
for name in field-gain-4 present-gain-4; do
  for steps in 320 640; do
    "$run_dir/simulator" --stored-memory "$name" "$steps" "$lib/words.txt" "$out/cues.tsv" \
      "$out/$name/steps-$steps"
  done
  lean --run "$scorer" "$out/clean.tsv" "$out/$name/steps-320/direct-clean.tsv"
  python3 "$checks" agree "$out/$name/steps-320/direct.tsv" "$out/$name/steps-640/direct.tsv"
  python3 "$checks" tally "$lib/schedule.tsv" "$lib/words.txt" \
    "$out/$name/steps-320/direct.tsv" "$out/$name/steps-320/direct-clean.tsv"
done
lean --run "$scorer" --compare-durations "$lib/schedule.tsv" \
  "$out/present-gain-4/steps-320/direct.tsv" "$out/field-gain-4/steps-320/direct.tsv"
python3 "$checks" factored field-gain-4 "$lib/words.txt" "$out/cues.tsv" "$out/separate.tsv" "$out/scores.tsv"
cat "$out/field-gain-4/steps-320/direct.tsv" "$out/field-gain-4/steps-320/direct-clean.tsv" \
  > "$out/simulator.tsv"
python3 "$checks" agree "$out/simulator.tsv" "$out/separate.tsv"
lake env lean --run scripts/experiments/memory-rule-reference.lean --roster "$lib/words.txt" "$lib/schedule.tsv"
```

## CI

The Lean workflow runs by itself on `main` only, so it was dispatched by hand on this branch. Run 49132481688 passed on `db39090`, the implementation. Run 49141758662 passed on `aad820c`, the confirmation. The commit after `aad820c` records these two runs and the correction to DM-02 and changes this page only. The documentation check has no manual trigger. It was run locally before every commit that touched Markdown and passed each time.
