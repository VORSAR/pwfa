# One retrieval run with a decorrelating memory

On 2026-11-29 the owner directed that three ways of storing the words be tested in parallel branches under one shared protocol, and on 2026-12-13 directed that the work resume. This page belongs to the branch `experiment/decorrelating-memory`. It keeps retrieval as it is and changes only how the memory between sites is formed. The shared protocol fixes the cues, the endpoint, the gains, the numerics, the selection rule and the confirmation library for all three branches. [Shared protocol](parallel-storage-branches.md) · [Storage rules and Lean evaluation](../research/storage-rules-for-recall.md)

**This is an authorized experiment. It is not a design change.** The signed pair statistic, the equal episode weights, the learned retrieval field and the gain law stay in force. Nothing on this page adopts a storage rule or a gain. [Pair statistic](../decisions/ADR-123.md) · [Episode weights](../decisions/ADR-124.md) · [Learned field](../decisions/ADR-128.md) · [Gain law](../decisions/ADR-093.md)

## Resume here

- **State on 2026-12-13.** The protocol is frozen at `bc42f13`. The Lean statements, the new simulator mode and the separate checks are implemented and committed. The post-implementation check is not yet recorded on this page. No new arm has been run on any library.
- **Next step.** Finish the post-implementation check and record it here: the controls of the executable, the three controls and the present-design setting on the three development libraries against the archives, the strength reports, and the replays of earlier modes. All of it must come from a native build in a directory that this branch alone uses, because a first build at a shared scratch path was overwritten by another worker's build. Nothing from that first build may be archived or cited before it is rerun and compared.
- **Then.** Run the six new arms on the three development libraries. Select. Only after the selection is pushed, run the fourth library once.
- **Not yet opened.** The fourth library has not been opened, read, listed or run.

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
