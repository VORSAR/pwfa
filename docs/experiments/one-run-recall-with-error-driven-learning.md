# One retrieval run with error-driven learning

On 2026-11-29 the owner directed that three ways of storing the words be tested in parallel branches under one shared protocol, and on 2026-12-13 that the work resume. This page belongs to the branch `experiment/error-driven-learning`. It changes how the four words are weighted when the memory is trained: a bit position learns a word only while the memory so far does not yet hold that word there. Retrieval, the readout and the scorer are unchanged. [Shared protocol](parallel-storage-branches.md) · [Storage rules and Lean evaluation](../research/storage-rules-for-recall.md)

This is an authorized experiment and not a design change. The signed pair statistic, the equal episode weights, the learned retrieval field and the recovered gain law stay in force. [Pair statistic](../decisions/ADR-123.md) · [Episode weights](../decisions/ADR-124.md) · [Learned field](../decisions/ADR-128.md) · [Gain law](../decisions/ADR-093.md)

## Resume here

**State on 2026-12-13.** The experiment is complete. The protocol was frozen at `523e988`, the implementation at `25f8d5a`, the development runs were archived at `7214a0f`, and the selection was pushed at `aef1963` before the fourth library was opened. The fourth library was then run once.

- **Headline.** On the fourth library the selected arm `margin-4096-gain-4` recovered 11/16 words in one run and the present memory at the same gain 8/16. On the three development libraries the same arm recovered 11, 13 and 0 words against 8, 8 and 8. [Confirmation](#confirmation-on-the-fourth-library) · [Development results](#results-on-the-development-libraries)
- **Nothing is left to run in this branch.** No arm may be added and the fourth library may not be run again. Choosing a storage rule is a separate owner decision. [Limits](#limits)
- **If work resumes here,** start from the reproduce commands and build in a private directory. [Reproduce](#reproduce-the-runs)
- **Checks.** The Lean workflow passed on the implementation and on the confirmation commit. [Continuous integration](#continuous-integration)

## Frozen protocol

**Inputs.** Use the three development libraries with their existing 16 corrupted cues and four clean probes each. Training reads the four words. Retrieval receives visible symbols only. Only the scorer reads targets and corruption labels. The fourth library is not opened, listed or run before the selection is committed and pushed. [Original](first-recall/schedule.tsv) · [Second](queried-bit-recall/replication/schedule.tsv) · [Third](third-library/schedule.tsv) · [Scoring rule](../decisions/ADR-122.md)

**What stays fixed.** Train from the four clamped prepared words, as held training does now. Use the ±90° bit phases, the peak-one bump of radius 1/8 and no stimulus at an omitted position. Retrieve on the origin-aligned 16×8 grid with structural strength zero and zero learned lag. Release the cue at time zero and integrate with the existing midpoint step. Decode all sixteen symbols from the one trajectory at $t=40$ relative to the simultaneous origin, with the existing dead band of 0.000001. [Held training](held-word-training.md#protocol-fixed-before-running-the-held-arm) · [Encoder and integration settings](first-trained-recall.md#protocol-fixed-before-observing-predictions) · [Learned lag](../decisions/ADR-129.md)

### The change to the memory

**Site weights.** The present memory stores on every link the mean of the four words' signed pair statistics. Each word counts one quarter on every link. The experiment gives every site one learning weight per word, $d^w_i$, and stores

$$M_{ij}=\sum_{w}\left(d^w_i+d^w_j\right)C^w_{ij},\qquad C^w_{ij}=\cos\left(\theta^w_i-\theta^w_j\right),$$

where $\theta^w$ is the prepared field of word $w$. The pair statistic is the one in force. Only the weights change. With every weight equal to one eighth the sum is the present memory.

**Positions and their sites.** A bit position owns the sites its stimulus reaches: its center and the two shoulder sites beside it. The 16 positions own 48 sites and no site is reached by two stimuli. The other 80 sites are background. The implementation must check these counts.

**What "held" means on the grid.** Hold the clean word, as held training does, and switch on the memory so far. Take the learned field at the bit center of a position, formed by all sites outside that position's own three sites. Read it as the decoder reads a phase: in quadrature to the origin, signed by the word's bit. The position is held when this reading exceeds the margin. The test is a static reading of the memory. No trajectory is run during training.

**Units of the margin.** One learning step of a position for a word adds that word's pair statistic once to every link of the position's sites. A reading is counted in these steps. On this grid the reading at a bit center equals a fixed positive factor times a whole number: the sum, over the other fifteen positions, of the stored agreement with that position times the word's bit there. The gate is computed on these whole numbers, so no rounding can decide it. The implementation must check on the finished 128-site matrix that the two agree.

**One episode.** Present one word. Test all sixteen positions against the memory as it stood before the episode. Every position that is not held takes one learning step for this word. The steps of one episode are applied together.

**Passes.** One pass presents the four words once in training order. Training ends after the first pass in which no position learned. A cap of 100,000 passes guards against a word set for which the margin cannot be reached. A run that reaches the cap is reported as not converged, and its memory at the cap is used.

**Margins.** Two margins are run: 8 and 4,096. Margin 8 is the better of the two values in the storage note. Margin 4,096 stands for a margin that is large compared with one learning step. The reason for the second value is in finding ED-02.

**Training order.** File order is the order of the words file. The reversed order presents the same four words last to first.

**From counts to weights.** Let $n^w_k$ be the number of learning steps position $k$ took for word $w$, and $\bar n$ the mean of the 64 counts. A site owned by position $k$ gets $d^w_i=n^w_k/(8\bar n)$. A background site holds no bit and gets one eighth for every word, as now.

**Equal strength.** The total learning weight handed out is the same as in the present memory: the weights of the 16 positions and four words sum to 8, and every background site keeps one eighth per word. The rule moves weight between positions and words and adds none. The executable must check the sum to within $10^{-12}$ and must check that every link between two background sites equals one. Lean shows that scaling all weights scales the memory, and that a scaled memory acts as a scaled gain. For every memory the executable also reports two ratios for the links between the sixteen bit centers: their root-mean-square strength and their largest row sum of absolute values, each divided by its value for the present memory. If either ratio exceeds one on a library, the results say so beside the affected figures.

**The setting that gives back the present design.** Open the gate for every position and run one pass. Every count is then one, every weight is one eighth, and the memory is the present one. The three controls run through the new code with this setting. The implementation must show that the matrix built this way equals the present held matrix entry for entry, and the controls must reproduce the archived predictions byte for byte.

### Arms and controls

| Name | Memory | Training order | Learned gain | Steps per time unit, primary and refined | Integration steps per cue, primary and refined |
|---|---|---|---:|---:|---:|
| `present-gain-quarter`, control | Present | File | ¼ | 20 and 40 | 800 and 1,600 |
| `present-gain-1`, control | Present | File | 1 | 80 and 160 | 3,200 and 6,400 |
| `present-gain-4`, control | Present | File | 4 | 320 and 640 | 12,800 and 25,600 |
| `margin-8-gain-1` | Margin 8 | File | 1 | 80 and 160 | 3,200 and 6,400 |
| `margin-8-gain-4` | Margin 8 | File | 4 | 320 and 640 | 12,800 and 25,600 |
| `margin-4096-gain-1` | Margin 4,096 | File | 1 | 80 and 160 | 3,200 and 6,400 |
| `margin-4096-gain-4` | Margin 4,096 | File | 4 | 320 and 640 | 12,800 and 25,600 |
| `margin-4096-reversed-gain-1` | Margin 4,096 | Reversed | 1 | 80 and 160 | 3,200 and 6,400 |
| `margin-4096-reversed-gain-4` | Margin 4,096 | Reversed | 4 | 320 and 640 | 12,800 and 25,600 |

The six new arms are three memories at learned gains 1 and 4, as the shared protocol requires. No other margin, order, gain, step or readout is run. Training takes no integration steps.

**Numerics.** The step shrinks in proportion to the gain. Gain times step is 0.0125 at the primary size and 0.00625 at the refined size in every arm, as in the archived runs. Training is exact, so both step sizes use the same matrix. Every symbol must agree between the two step sizes. Report any symbol that differs by library, arm, cue ID and position.

**Controls.** The controls must reproduce the archived one-run predictions byte for byte at both step sizes, for the corrupted cues, the clean probes and the recorded weakest score. On the original and second libraries the archives are those of the gain experiment. On the third library an archive exists for gain 4 only. The controls at gain ¼ and gain 1 on the third library are produced here for the first time and archived as new. [Archives, original and second library](longer-effective-time) · [Third library at gain 4](second-harmonic-term/third/gain-4)

**Endpoint and reports.** The primary endpoint is exact words out of all 16 scheduled cues per library from the one-run readout. Compare each new arm with the control at the same gain, paired by cue ID. For every arm report coverage, initially correct bits retained out of 192, flips corrected out of 32, omitted bits recovered out of 32, exact clean probes out of 4, whether all four clean words are held at $t=40$, the decoded word of every clean probe that is no longer exact, the weakest anchored score and the integration steps per cue. Count unresolved and failed answers as misses. Show the static references on the same cues.

**Diagnostics fixed in advance.** They select nothing. For the present memory and for margins 8 and 4,096 in both training orders, on each development library, the executable reports:

- the passes used and whether training converged;
- the smallest and the largest total weight of a position, relative to the present memory;
- for each word the sum of its sixteen readings, called its depth here, and its smallest reading;
- the two strength ratios named above, and the distance from the present memory: the root of the summed squared link differences divided by the root of the summed squared present links, over all links off the diagonal;
- a static reading of the same memory on the sixteen bit positions: asynchronous sign updates in index order until nothing changes, on the visible cues and on the clean words, written as prediction files and scored by the project scorer, and the rate over all 43,680 corruptions with two flips and two omissions.

Margin 8 in reversed order is a static diagnostic only. It is no arm and no trajectory is run with it. The static reading of the present memory must equal the present-rule row of the storage note on the scheduled cues: 9, 12 and 10 words.

**Selection.** Run all six new arms and the three controls on the three development libraries at both step sizes first. Then select, among the six new arms, the one with the most exact words summed over the three development libraries at the primary step. Break ties in favour of the lower gain, then the smaller departure from the present design. Departure is the distance from the present memory defined above, summed over the three libraries. If two arms are still tied, file order goes before reversed order. The controls are no candidates: the confirmation pairs the selected arm with the present memory at the same gain, so the headline shows whether the new memory did better, the same or worse. Selection uses the primary step even if a symbol differs at the refined step, and the page then says so beside the headline.

**Confirmation.** After the selection is committed and pushed, run the fourth library once: the selected arm and the present memory at the same gain, each at both step sizes, on the 16 corrupted cues and four clean probes. The run writes the training report and the static reading for those two memories and for no other. No other arm is run on the fourth library afterwards. The pair is the headline. Beside it stand the two static figures fixed in the shared protocol: 15/16 for the Hopfield network on the present pair memory and 16/16 for nearest-word lookup.

**Cost.** The simulator takes about 0.4 milliseconds per integration step. One library needs about 2.9 million steps for the six new arms and 1.0 million for the controls at both step sizes, or about 26 minutes of processor time. Every arm is expected to finish, and no arm will be dropped. A run that is interrupted is restarted with the same settings.

Make no change of margin, order, pass rule, gain, step, readout time or readout after seeing results. Every figure is a development result. The held-out benchmark stays untouched, and nothing here is a claim about the mission criterion. [Mission criterion](../decisions/ADR-100.md)

### Checks made before the freeze

Two things were checked before this protocol was frozen. Neither used a library, and neither ran the oscillator.

- **Lean statements.** A draft of the statements named in the review compiled with warnings treated as errors. The file is committed with the implementation. [Lean statements](../../scripts/experiments/error-driven-memory.lean)
- **Training on synthetic words.** The training rule was run in whole-number arithmetic on 40 synthetic word sets, each in both orders. The sets come from a fixed linear congruential generator and have the form of a library: a word, its mirror image and two more words. Training ended in every case. The most passes were 4 at margin 8, 859 at margin 4,096 and 6,850 at margin 32,768. The largest relative spread between the depths of the four words was 34.9% at margin 8, 13.6% at 64, 7.4% at 512, 6.2% at 4,096 and 6.1% at 32,768. The largest total weight of a position was up to 5.0 times the smallest at margin 8 and up to 7.7 times at margin 4,096, and up to 2.6 and 3.6 times the mean. The word trained first was the deepest in 53 of the 80 runs at margin 8 and in 36 at margin 4,096. With total weight matched, the root-mean-square agreement between positions was 0.80 to 0.94 of the present memory's at margin 8 and 0.76 to 0.92 at margin 4,096. The largest row sum was up to 1.19 and 1.45 times the present one. No recall rate was computed on these sets. The script was kept outside the repository. The implementation must reproduce these figures in a mode of the executable, and the post-implementation check records whether it does.

## Bounded internal review

On 2026-12-13, against `54f5b0c`, the assistant, acting as internal reviewer, closed the following findings in the design before implementation. The review is internal and role-separated. It is not independent: no outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md) · [Shared review](parallel-storage-branches.md#bounded-internal-review)

- **ED-01, what "held" means and where it is tested.** The test could be made on a static reading of the memory or on a run of the oscillator. A test on a run would add a test duration, a test gain and a threshold on the anchored score, and the memory would then depend on the step size. The protocol uses the static reading with the word held, which is how held training already presents a word. It reads the field where the decoder reads the answer, at the bit centers, and leaves out the position's own sites, because a position cannot vouch for itself. A static test does not see a slow drift of the whole word. The clean probes at $t=40$ measure that drift as an outcome. A test on the running oscillator is not run here.
- **ED-02, what a static margin cannot promise.** Take the sixteen bit centers alone, with any stored matrix between them. Lean shows that along the path that turns the positions where two words agree one way and the others the opposite way, every phase keeps unit length and the pair energy is the mix of the two words' depths. A word that is shallower than another binary word is therefore no resting state: arbitrarily close to it there are phases that lie strictly deeper. A small margin leaves the four words at unequal depths. In the synthetic check the depths differed by up to 34.9% at margin 8, and the word trained first was the deepest in 53 of 80 runs. The arms at margin 8 are expected to lose the shallower words in a long run, as the present memory does. The second margin is therefore large compared with one learning step, where the depths differ by about a sixteenth at most in the synthetic check and no longer change when the margin grows eightfold. The statement leaves out the shoulder and background sites, which anchor the phase, and it predicts no trajectory. The depths of the four words are reported for every memory so that the results can be read against it. Whether the oscillator keeps the words is the measurement.
- **ED-03, limit to the present design.** PS-06 asks that a change which contains the present design reproduce the archived control. An open gate and one pass give every weight one eighth. Lean shows that these weights store the equal mean. Scaling a floating-point number by a power of two is exact, so the new builder can and must return the present matrix entry for entry. The controls run through the new code, and they must match the archives byte for byte.
- **ED-04, strength.** PS-03 asks that a new memory not win by being stronger. Scaling every weight scales every link, and Lean shows that this acts as a scaled gain. The protocol fixes the scale by keeping the total learning weight of the present memory. In the synthetic check this left the root-mean-square agreement between positions below the present value in every case. Single positions do get more weight than now, and all links of their sites grow with it, the links to the background included. The protocol does not correct for this, because one rule for all links of a site is the smallest change to the present design. It reports the range of position weights and both strength ratios for every memory, and it flags a ratio above one. The control at gain 4 shows beside every arm what a fourfold stronger present memory does.
- **ED-05, the gate and the matrix must be the same thing.** The gate is computed on whole numbers and the trajectories use a 128-site matrix. An error in the map between them would train one memory and run another. Lean shows the identity for a bit center whose links have the stated form. The executable must compute the reading from the finished matrix for every word and position, compare it with the whole number, and stop on any difference before a trajectory runs. For a converged run it must also confirm that every reading exceeds the margin.
- **ED-06, order inside an episode, and which static figures apply.** The rule in the storage note updates one position after another inside a word, so its result depends on how the positions are numbered. With margin 8 its first word teaches positions 1 to 9 and not the rest. An episode on the grid has no such order. The protocol tests all positions against the memory before the episode and applies the steps together. Its memories are therefore not the matrices behind the storage note's error-driven rows. Those rows are shown as context only. The executable computes the static reading of each memory actually run, and its present-memory reading must equal the storage note's present-rule row.
- **ED-07, tuning.** PS-04 caps the branch at six new arms. They are named above with their margins, orders, gains and steps. Margin 8 comes from the storage note and margin 4,096 from the plateau in the synthetic check. No value was chosen on a library, and no recall rate was computed on synthetic words. The pass rule, the cap, the selection rule and the diagnostics are fixed here. No arm is added later, and every arm is reported.
- **ED-08, numerics.** A position with more weight than now turns faster than the archived runs allowed for. The rate of a site is at most the gain times the sum of one half and the site's total weight. With the largest position weight seen in the synthetic check, 3.6 times the mean, that rate times the primary step is 0.029 at gain 4, far inside the range where the midpoint step is accurate. The check that every symbol repeats at the refined step guards the rest. Lean confirms that gain times step keeps its archived value in every arm.
- **ED-09, training order.** With equal weights the order cannot matter, and the controls stand for that case. The reversed arm is placed on the large margin, because a memory that does well must be shown not to depend on the order it was trained in. At margin 8 the order often decides which word is deepest. That case is covered by the static diagnostics in both orders and is not run on the oscillator. The effect of order is reported as the number of exact words and of decoded symbols that differ between the file-order and reversed arms at each gain.
- **ED-10, inputs and scoring.** Training reads the words file, as now. Retrieval and the static reading receive the visible symbols only, and the scorer alone reads targets and corruption labels. The fourth library stays unopened until the selection is pushed, and it is run once. The rate over all corruptions is computed from the training words alone.
- **ED-11, selection and the control.** The shared rule selects the arm with the most exact words. If the controls were candidates and one of them won, the confirmation would pair the present memory with itself. The protocol therefore selects among the six new arms and always shows the present memory at the same gain beside the selected one. The tie rule is fixed: lower gain, then the smaller measured distance from the present memory, then file order.
- **ED-12, a margin that cannot be reached.** Two words that differ in one position, or agree in one position only, cannot both be held there, and training would then never end. The cap ends it, the run is reported as not converged, and the memory at the cap is used with that label. Words of that kind are possible in a random library and are not expected.
- **ED-13, scope of the claims.** The experiment changes the weights of ADR-124 inside one experiment and adopts nothing. A better pair memory would improve the classical comparator as well, as the storage note says. Every figure is a development result on four libraries, three of them already used. A negative result is reported as it stands.

This scope authorizes the six new arms, the three control replays, the fixed diagnostics and one confirmation run. It selects no storage rule for the design.

## Post-implementation check

On 2026-12-13 the assistant, acting as internal reviewer, checked the implementation against the frozen protocol before any new arm ran. The check is internal and not independent. [Lean statements](../../scripts/experiments/error-driven-memory.lean) · [Simulator](../../scripts/experiments/first-trained-recall.lean) · [Separate tally](../../scripts/tally-error-driven-recall.py)

**Lean statements.** The file compiles with warnings treated as errors and contains no unproved gap. Its fourteen statements depend only on `propext`, `Classical.choice` and `Quot.sound`, and the file itself fails to compile otherwise.

| Finding | Statement | What it says |
|---|---|---|
| ED-02 | `path_keeps_unit_length`, `depth_along_path`, `path_distance` | On the path between two binary words every phase keeps unit length, the depth is $\cos^2 t$ times the depth of the first word plus $\sin^2 t$ times that of the second, and the squared distance from the first word is $2(1-\cos t)$ at every position. |
| ED-02 | `shallower_word_is_not_a_resting_state` | If one binary word is shallower than another under a stored matrix, then within every distance of it there are unit phases that lie strictly deeper. |
| ED-03 | `equal_weights_store_the_sum`, `one_eighth_stores_the_present_mean`, `equal_counts_give_one_eighth` | Equal weights store a multiple of the summed statistic, weights of one eighth store the mean over four words, and counts that are all one give the weight one eighth. |
| ED-04 | `scaled_weights_scale_the_memory`, `scaled_memory_acts_as_gain`, `matched_total_weight`, `memory_is_symmetric` | Scaling the weights scales the memory, a scaled memory pulls like a scaled gain, the weights made from the counts have the mean one eighth, and the memory is symmetric. |
| ED-05 | `center_reading` | The reading at a bit center is the common squared amplitude of a position's sites times the agreement field of the other positions. |
| ED-06 | `learning_step_raises_the_field` | One learning step raises the reading of its position for that word by the number of other positions. |
| ED-08 | `arm_steps` | Gain times step equals its archived value at gains 1 and 4 and at both step sizes. |

The statements are about sums and phases on finite index sets. They do not model the 128-site grid or a trajectory.

**Simulator.** The new modes leave every earlier mode unchanged. The simulator compiles with warnings treated as errors, and its `--check` passes when run from source and when run from a native build made in a private directory. The whole collection of research checks passed locally at this revision. The new controls are part of `--check`, so the check script needs no new line. They cover:

- an open gate and one pass give every count one, and the weighted builder then returns the held matrix entry for entry, on two word sets and in both training orders;
- every position owns three sites, 80 sites are background and no site is reached by two stimuli;
- on a synthetic word set, training at margins 8 and 64 ends in both orders, every stored word is at rest in the static reading, and the two orders learn different counts;
- for every word and position the reading recomputed from the finished 128-site matrix equals the whole number the gate used, the links between bit centers are the scaled counts, the total weight is 8, the matrix is symmetric and every link between background sites is one;
- on an empty memory one episode teaches all sixteen positions together and gives each a reading of thirty.

The same matrix checks run on every library before a trajectory starts, and an arm stops if one fails.

**Deliberate faults.** Four faults were put into copies of the simulator, one at a time, and each made `--check` fail: a site given the count of the wrong position, a doubled background weight, a link updated on one side only, and a reading that includes the position's own sites.

**Present design through the new code.** With the open gate the control at gain ¼ reproduced the archived predictions, clean probes and weakest score byte for byte on the original and second libraries at both step sizes. The other controls are replayed with the arms.

**Synthetic check.** The mode `--error-driven-synthetic` reproduces every figure quoted under the checks made before the freeze, to the last printed digit.

**Additions outside the frozen protocol.** A small script tallies the retained bits, the clean probes and the agreement between step sizes. It reads targets and belongs to the evaluation side. The Lean scorer remains the source of the exact-word, coverage, flip and omitted-bit counts.

**A shared scratch path.** While the implementation was being checked, three builds of this branch's simulator were written to a scratch path that another worker was also using. One later call to that path printed a usage text of another branch, which named one of its modes. Nothing else of that branch was read. No library run of this branch used that path. From then on every build and every output file of this branch lives in a private directory. As the coordinator directed afterwards, the controls were rerun on a private build, and every archived file is regenerated from a second fresh private build and compared byte for byte before it is archived.

```sh
lake lean scripts/experiments/error-driven-memory.lean -- -DwarningAsError=true
lake lean scripts/experiments/first-trained-recall.lean -- -DwarningAsError=true
lake env lean --run scripts/experiments/first-trained-recall.lean --check
run_dir=$(mktemp -d)
lean -c "$run_dir/pilot.c" scripts/experiments/first-trained-recall.lean
leanc -O3 -o "$run_dir/pilot" "$run_dir/pilot.c"
"$run_dir/pilot" --check
"$run_dir/pilot" --error-driven-synthetic
```

## Results on the development libraries

The protocol was frozen at `523e988` and the simulator at `25f8d5a` on this branch, before any new arm ran. All six new arms and the three controls then ran on the three development libraries at both step sizes. Every figure below is a development result from one run per cue, read at $t=40$.

**Summary.** Summed over the three libraries at the primary step, the arms recovered these numbers of exact words out of 48.

| Arm | Original | Second | Third | Sum |
|---|---:|---:|---:|---:|
| `present-gain-quarter`, control | 0 | 0 | 0 | 0 |
| `present-gain-1`, control | 7 | 5 | 5 | 17 |
| `present-gain-4`, control | 8 | 8 | 8 | 24 |
| `margin-8-gain-1` | 5 | 1 | 2 | 8 |
| `margin-8-gain-4` | 11 | 6 | 4 | 21 |
| `margin-4096-gain-1` | 1 | 0 | 1 | 2 |
| `margin-4096-gain-4` | 11 | 13 | 0 | 24 |
| `margin-4096-reversed-gain-1` | 1 | 0 | 1 | 2 |
| `margin-4096-reversed-gain-4` | 11 | 13 | 0 | 24 |

No new arm recovered more words in total than the present memory at the same gain. At gain 4 the large margin recovered 11 and 13 words on the original and second libraries, against 8 and 8 for the present memory, and its exact cues include words outside the complementary pair. On the third library it recovered none: every cue and every clean probe decoded as one word that is not stored, or as its mirror image. At gain 1 every error-driven arm recovered fewer words than the present memory.

### Every arm

| Library | Memory | Gain | Steps per cue | Exact words | Coverage | Initially correct bits kept | Flips corrected | Omitted bits recovered | Exact clean probes | Weakest anchored score |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Original | Present, control | ¼ | 800 | 0/16 | 16/16 | 192/192 | 0/32 | 30/32 | 4/4 | 0.112412 |
| Original | Present, control | 1 | 3,200 | 7/16 | 16/16 | 192/192 | 22/32 | 30/32 | 4/4 | 0.011083 |
| Original | Present, control | 4 | 12,800 | 8/16 | 16/16 | 162/192 | 25/32 | 29/32 | 2/4 | 0.581491 |
| Original | Margin 8 | 1 | 3,200 | 5/16 | 16/16 | 192/192 | 15/32 | 32/32 | 4/4 | 0.034843 |
| Original | Margin 8 | 4 | 12,800 | 11/16 | 16/16 | 182/192 | 29/32 | 31/32 | 3/4 | 0.003830 |
| Original | Margin 4,096 | 1 | 3,200 | 1/16 | 16/16 | 192/192 | 10/32 | 32/32 | 4/4 | 0.022534 |
| Original | Margin 4,096 | 4 | 12,800 | 11/16 | 16/16 | 183/192 | 32/32 | 31/32 | 1/4 | 0.002061 |
| Original | Margin 4,096, reversed | 1 | 3,200 | 1/16 | 16/16 | 192/192 | 10/32 | 32/32 | 4/4 | 0.021342 |
| Original | Margin 4,096, reversed | 4 | 12,800 | 11/16 | 16/16 | 183/192 | 32/32 | 31/32 | 1/4 | 0.002638 |
| Second | Present, control | ¼ | 800 | 0/16 | 16/16 | 192/192 | 0/32 | 29/32 | 4/4 | 0.056425 |
| Second | Present, control | 1 | 3,200 | 5/16 | 16/16 | 192/192 | 17/32 | 27/32 | 4/4 | 0.003263 |
| Second | Present, control | 4 | 12,800 | 8/16 | 16/16 | 157/192 | 27/32 | 24/32 | 2/4 | 0.520227 |
| Second | Margin 8 | 1 | 3,200 | 1/16 | 16/16 | 192/192 | 5/32 | 31/32 | 4/4 | 0.015296 |
| Second | Margin 8 | 4 | 12,800 | 6/16 | 16/16 | 166/192 | 28/32 | 26/32 | 3/4 | 0.055855 |
| Second | Margin 4,096 | 1 | 3,200 | 0/16 | 16/16 | 192/192 | 1/32 | 30/32 | 4/4 | 0.019410 |
| Second | Margin 4,096 | 4 | 12,800 | 13/16 | 16/16 | 185/192 | 28/32 | 29/32 | 4/4 | 0.022335 |
| Second | Margin 4,096, reversed | 1 | 3,200 | 0/16 | 16/16 | 192/192 | 1/32 | 30/32 | 4/4 | 0.019410 |
| Second | Margin 4,096, reversed | 4 | 12,800 | 13/16 | 16/16 | 185/192 | 28/32 | 29/32 | 4/4 | 0.022335 |
| Third | Present, control | ¼ | 800 | 0/16 | 16/16 | 192/192 | 0/32 | 30/32 | 4/4 | 0.014572 |
| Third | Present, control | 1 | 3,200 | 5/16 | 16/16 | 185/192 | 18/32 | 29/32 | 3/4 | 0.046784 |
| Third | Present, control | 4 | 12,800 | 8/16 | 16/16 | 156/192 | 22/32 | 26/32 | 2/4 | 0.604060 |
| Third | Margin 8 | 1 | 3,200 | 2/16 | 16/16 | 192/192 | 14/32 | 31/32 | 4/4 | 0.001093 |
| Third | Margin 8 | 4 | 12,800 | 4/16 | 16/16 | 168/192 | 23/32 | 29/32 | 2/4 | 0.001512 |
| Third | Margin 4,096 | 1 | 3,200 | 1/16 | 16/16 | 192/192 | 14/32 | 30/32 | 4/4 | 0.025937 |
| Third | Margin 4,096 | 4 | 12,800 | 0/16 | 16/16 | 159/192 | 23/32 | 26/32 | 0/4 | 0.017654 |
| Third | Margin 4,096, reversed | 1 | 3,200 | 1/16 | 16/16 | 192/192 | 14/32 | 30/32 | 4/4 | 0.026133 |
| Third | Margin 4,096, reversed | 4 | 12,800 | 0/16 | 16/16 | 159/192 | 23/32 | 26/32 | 0/4 | 0.013654 |

The table uses the primary step. Every symbol of every arm repeated at the refined step, which doubles the steps per cue: 27 arm and library pairs with 320 symbols each. Every answer was complete, so coverage is 16/16 throughout and no symbol was unresolved. All four clean words are held at $t=40$ exactly where the clean-probe column reads 4/4. The weakest anchored score of the error-driven arms at gain 4 lies between 0.0015 and 0.056, against 0.52 to 0.60 for the present memory at gain 4. Some of their symbols were therefore read close to the decision line. [Archived predictions](error-driven-learning)

### Which cues were exact and which clean words were lost

| Library | Arm | Exact cue IDs | Exact cues of words 1 to 4 | Clean probes no longer exact |
|---|---|---|---|---|
| Original | `present-gain-quarter` | None | 0, 0, 0, 0 | None |
| Original | `present-gain-1` | 002, 005, 008, 009, 010, 011, 014 | 3, 3, 0, 1 | None |
| Original | `present-gain-4` | 002, 004, 005, 008, 009, 011, 013, 014 | 4, 4, 0, 0 | word-3 decoded as 0011010011110001 (that is word 1), 6 bits changed; word-4 decoded as 0011010011110001 (that is word 1), 4 bits changed |
| Original | `margin-8-gain-1` | 005, 009, 010, 011, 012 | 2, 1, 0, 2 | None |
| Original | `margin-8-gain-4` | 001, 002, 004, 005, 007, 008, 009, 011, 013, 014, 016 | 4, 4, 3, 0 | word-4 decoded as 0111010001110001, 2 bits changed |
| Original | `margin-4096-gain-1` | 011 | 1, 0, 0, 0 | None |
| Original | `margin-4096-gain-4` | 001, 002, 003, 004, 007, 008, 011, 013, 014, 015, 016 | 3, 3, 3, 2 | word-1 decoded as 0111010001110001, 2 bits changed; word-2 decoded as 1000101110001110, 2 bits changed; word-4 decoded as 0111010001110001, 2 bits changed |
| Original | `margin-4096-reversed-gain-1` | 011 | 1, 0, 0, 0 | None |
| Original | `margin-4096-reversed-gain-4` | 001, 002, 003, 004, 007, 008, 011, 013, 014, 015, 016 | 3, 3, 3, 2 | word-1 decoded as 0111010001110001, 2 bits changed; word-2 decoded as 1000101110001110, 2 bits changed; word-4 decoded as 0111010001110001, 2 bits changed |
| Second | `present-gain-quarter` | None | 0, 0, 0, 0 | None |
| Second | `present-gain-1` | 001, 005, 006, 010, 016 | 3, 2, 0, 0 | None |
| Second | `present-gain-4` | 001, 005, 006, 007, 009, 010, 014, 016 | 4, 4, 0, 0 | word-3 decoded as 0010110101010010 (that is word 1), 6 bits changed; word-4 decoded as 0010110101010010 (that is word 1), 6 bits changed |
| Second | `margin-8-gain-1` | 010 | 1, 0, 0, 0 | None |
| Second | `margin-8-gain-4` | 005, 006, 009, 010, 014, 016 | 2, 4, 0, 0 | word-3 decoded as 0110110001010010, 4 bits changed |
| Second | `margin-4096-gain-1` | None | 0, 0, 0, 0 | None |
| Second | `margin-4096-gain-4` | 003, 004, 005, 006, 008, 009, 010, 011, 012, 013, 014, 015, 016 | 2, 4, 4, 3 | None |
| Second | `margin-4096-reversed-gain-1` | None | 0, 0, 0, 0 | None |
| Second | `margin-4096-reversed-gain-4` | 003, 004, 005, 006, 008, 009, 010, 011, 012, 013, 014, 015, 016 | 2, 4, 4, 3 | None |
| Third | `present-gain-quarter` | None | 0, 0, 0, 0 | None |
| Third | `present-gain-1` | 001, 006, 009, 010, 015 | 2, 3, 0, 0 | word-3 decoded as 0101011010101010, 2 bits changed |
| Third | `present-gain-4` | 001, 002, 005, 006, 009, 010, 012, 015 | 4, 4, 0, 0 | word-3 decoded as 0100011001101010 (that is word 2), 5 bits changed; word-4 decoded as 1011100110010101 (that is word 1), 9 bits changed |
| Third | `margin-8-gain-1` | 011, 016 | 0, 0, 1, 1 | None |
| Third | `margin-8-gain-4` | 001, 006, 009, 015 | 1, 3, 0, 0 | word-3 decoded as 0101011010101010, 2 bits changed; word-4 decoded as 0101011010101010, 4 bits changed |
| Third | `margin-4096-gain-1` | 016 | 0, 0, 0, 1 | None |
| Third | `margin-4096-gain-4` | None | 0, 0, 0, 0 | word-1 decoded as 1010100101010101, 3 bits changed; word-2 decoded as 0101011010101010, 3 bits changed; word-3 decoded as 0101011010101010, 2 bits changed; word-4 decoded as 0101011010101010, 4 bits changed |
| Third | `margin-4096-reversed-gain-1` | 016 | 0, 0, 0, 1 | None |
| Third | `margin-4096-reversed-gain-4` | None | 0, 0, 0, 0 | word-1 decoded as 1010100101010101, 3 bits changed; word-2 decoded as 0101011010101010, 3 bits changed; word-3 decoded as 0101011010101010, 2 bits changed; word-4 decoded as 0101011010101010, 4 bits changed |

Words 1 and 2 of each library are complements. Compared with the control at the same gain, paired by cue ID, `margin-4096-gain-4` gained cues 001, 003, 007, 015 and 016 and lost 005 and 009 on the original library, gained 003, 004, 008, 011, 012, 013 and 015 and lost 001 and 007 on the second, and lost all eight exact cues of the control on the third. `margin-8-gain-4` gained 001, 007 and 016 on the original library, lost 001 and 007 on the second, and lost 002, 005, 010 and 012 on the third. On the third library all sixteen cues of `margin-4096-gain-4` decoded as `0101011010101010` or its mirror image, twelve and four times. That word differs from stored words 2, 3 and 4 in three, two and four bits.

On the original library `margin-4096-gain-4` kept only one clean probe exact and still returned eleven exact cues. A clean word 1, 2 or 4 ended two bits away from itself, while three of the four corrupted cues of each of words 1 and 2 were exact at $t=40$. The exact cues of this arm on this library are therefore readings of a state that was still moving or that rests elsewhere, and a later readout could differ.

### The memories and their static reading

The training reports describe the memories. Training converged for every memory on every library. Position weight, root-mean-square links and largest row sum are relative to the present memory. Depths and readings are in the units of the stored links.

| Library | Memory | Passes | Smallest and largest position weight | Root-mean-square links | Largest row sum | Distance from present | Depth of words 1 to 4 | Smallest reading of words 1 to 4 |
|---|---|---:|---|---:|---:|---:|---|---|
| Original | Present | 1 | 1.000 and 1.000 | 1.000 | 1.000 | 0.000 | 132.00, 132.00, 60.00, 84.00 | 4.00, 4.00, 0.00, -2.00 |
| Original | Margin 8 | 2 | 0.762 and 1.524 | 0.850 | 0.800 | 0.132 | 81.52, 81.52, 78.48, 75.43 | 2.29, 2.29, 3.05, 1.90 |
| Original | Margin 8, reversed, static only | 1 | 0.762 and 1.524 | 0.850 | 0.800 | 0.143 | 75.43, 75.43, 78.48, 81.52 | 1.90, 1.90, 3.05, 2.29 |
| Original | Margin 4,096 | 413 | 0.544 and 1.947 | 0.800 | 0.795 | 0.203 | 67.22, 67.22, 65.68, 67.37 | 3.85, 3.85, 3.84, 3.85 |
| Original | Margin 4,096, reversed | 412 | 0.544 and 1.949 | 0.800 | 0.794 | 0.203 | 67.18, 67.18, 65.71, 67.42 | 3.84, 3.84, 3.85, 3.84 |
| Second | Present | 1 | 1.000 and 1.000 | 1.000 | 1.000 | 0.000 | 120.00, 120.00, 56.00, 56.00 | 5.00, 5.00, 1.00, 1.00 |
| Second | Margin 8 | 1 | 1.000 and 1.000 | 0.932 | 0.926 | 0.092 | 80.00, 80.00, 74.67, 74.67 | 1.67, 1.67, 3.00, 3.00 |
| Second | Margin 8, reversed, static only | 1 | 0.727 and 1.455 | 0.884 | 0.889 | 0.140 | 65.45, 65.45, 71.27, 71.27 | 3.64, 3.64, 3.64, 3.64 |
| Second | Margin 4,096 | 283 | 0.750 and 1.774 | 0.880 | 0.956 | 0.139 | 69.16, 69.16, 69.12, 69.12 | 4.05, 4.05, 4.05, 4.05 |
| Second | Margin 4,096, reversed | 283 | 0.750 and 1.774 | 0.880 | 0.956 | 0.139 | 69.16, 69.16, 69.12, 69.12 | 4.05, 4.05, 4.05, 4.05 |
| Third | Present | 1 | 1.000 and 1.000 | 1.000 | 1.000 | 0.000 | 122.00, 122.00, 70.00, 54.00 | 5.00, 5.00, -1.00, 1.00 |
| Third | Margin 8 | 2 | 0.744 and 1.488 | 0.869 | 0.889 | 0.130 | 74.05, 74.05, 68.84, 73.30 | 3.53, 3.53, 2.79, 3.91 |
| Third | Margin 8, reversed, static only | 1 | 0.727 and 1.455 | 0.889 | 0.970 | 0.145 | 68.36, 68.36, 74.18, 77.09 | 2.55, 2.55, 2.91, 2.18 |
| Third | Margin 4,096 | 353 | 0.630 and 1.703 | 0.855 | 0.932 | 0.160 | 68.89, 68.89, 68.94, 67.04 | 3.93, 3.93, 3.93, 3.93 |
| Third | Margin 4,096, reversed | 353 | 0.629 and 1.703 | 0.855 | 0.933 | 0.160 | 68.84, 68.84, 68.84, 67.07 | 3.93, 3.93, 3.94, 3.93 |

Neither strength ratio exceeded one for any memory on any library. The error-driven memories have 80% to 93% of the present memory's root-mean-square link strength between bit centers. The total weight of single positions ranges from 0.54 to 1.95 times the present one. The present memory holds the complementary pair about twice as deep as the other two words. Margin 4,096 brings the four depths within 3% of each other on every library.

The static reading uses the same memory on the sixteen bit positions with sign updates. It is a reference and no candidate.

| Library | Memory | Scheduled cues | All 43,680 corruptions | Exact per word, of 10,920 | Holds all four clean words |
|---|---|---:|---:|---|---|
| Original | Present | 9/16 | 27,105 (62.05%) | 10920, 10920, 5265, 0 | no |
| Original | Margin 8 | 13/16 | 37,433 (85.70%) | 9630, 9630, 10415, 7758 | yes |
| Original | Margin 8, reversed, static only | 13/16 | 36,176 (82.82%) | 7996, 7996, 10448, 9736 | yes |
| Original | Margin 4,096 | 14/16 | 37,797 (86.53%) | 9620, 9620, 9351, 9206 | yes |
| Original | Margin 4,096, reversed | 14/16 | 37,797 (86.53%) | 9620, 9620, 9351, 9206 | yes |
| Second | Present | 12/16 | 33,431 (76.54%) | 10920, 10920, 5294, 6297 | yes |
| Second | Margin 8 | 13/16 | 38,377 (87.86%) | 9209, 9209, 10112, 9847 | yes |
| Second | Margin 8, reversed, static only | 12/16 | 41,128 (94.16%) | 9907, 9907, 10598, 10716 | yes |
| Second | Margin 4,096 | 12/16 | 41,175 (94.27%) | 10188, 10188, 10313, 10486 | yes |
| Second | Margin 4,096, reversed | 12/16 | 41,175 (94.27%) | 10188, 10188, 10313, 10486 | yes |
| Third | Present | 10/16 | 27,549 (63.07%) | 10920, 10920, 0, 5709 | no |
| Third | Margin 8 | 15/16 | 40,127 (91.87%) | 10307, 10307, 9112, 10401 | yes |
| Third | Margin 8, reversed, static only | 14/16 | 38,809 (88.85%) | 9559, 9559, 9996, 9695 | yes |
| Third | Margin 4,096 | 15/16 | 40,568 (92.88%) | 10157, 10157, 10192, 10062 | yes |
| Third | Margin 4,096, reversed | 15/16 | 40,588 (92.92%) | 10177, 10177, 10172, 10062 | yes |

The static reading of the present memory equals the present-rule row of the storage note on the scheduled cues, 9, 12 and 10 words, and over all corruptions, 62.05%, 76.54% and 63.07%. The storage note's own error-driven rows are 13, 12 and 15 words at margin 8 and 14, 12 and 13 at margin 1 on the scheduled cues. They come from a different update order and are shown as context. Nearest-word lookup recovers 16/16 on each library. [Storage note](../research/storage-rules-for-recall.md)

**The oscillator did not reach the static reading.** For margin 4,096 the static reading allows 14, 12 and 15 of the scheduled cues and holds all four clean words on every library. One run at gain 4 recovered 11, 13 and 0 and kept 1, 4 and 0 clean probes. One run at gain 1 recovered 1, 0 and 1. For margin 8 the static reading allows 13, 13 and 15, and one run at gain 4 recovered 11, 6 and 4.

### Effect of training order

At margin 4,096 the reversed order changed no decoded symbol. On each library and at each gain, all 256 cue symbols and all 64 clean-probe symbols of the reversed arm equal those of the file-order arm. The trained matrices are identical on the second library and differ slightly on the other two: the distance from the present memory is 0.202568 against 0.202563 on the original library and 0.160028 against 0.160326 on the third. At margin 8 the order changes the memory more. In the static reading over all corruptions the two orders give 85.70% and 82.82%, 87.86% and 94.16%, and 91.87% and 88.85% on the three libraries. Margin 8 in reversed order was not run on the oscillator, as frozen.

### Controls

The three controls ran through the new code with the open gate. On the original and second libraries they reproduced the archived predictions, clean probes and weakest scores of the gain experiment byte for byte at gains ¼, 1 and 4 and at both step sizes. On the third library the control at gain 4 reproduced the archive of the second-harmonic branch byte for byte at both step sizes. The controls at gain ¼ and gain 1 on the third library had no archive. They were produced here for the first time and are archived with the rest. [Third library, gain ¼](error-driven-learning/third/present-gain-quarter) · [Third library, gain 1](error-driven-learning/third/present-gain-1)

### Verification

The simulator was built twice from `25f8d5a` in a private directory, and all 57 runs, 54 of arms and three of memory reports, were made with each build. The two sets of 207 files are identical byte for byte, and the archive is one of them. The Lean scorer and the separate tally agree on exact words, coverage, flips, omitted bits and clean probes for all 27 arm and library pairs and all 15 static readings. Before each trajectory the executable recomputed every reading from the finished 128-site matrix and compared it with the whole number the gate had used. No run stopped on that check.

### A diagnostic added after the measurement

**DI-01, is a binary word deeper than the stored words?** Finding ED-02 says that a binary word which is shallower than another binary word is no resting state on the bit centers. After the development results were known, the assistant, acting as internal reviewer, asked whether the lost words went to a deeper binary word. A separate Lean executable repeats the frozen training rule and compares the depth of the stored words with the depth of all 65,536 binary words. It was written and run after the results, and it selects nothing. Under the present memory and under margins 8 and 4,096, on all three libraries, no binary word is deeper than the deepest stored word. The deepest binary word is always a stored word or the mirror image of one. The word `0101011010101010`, where the third library ended at margin 4,096, is not deeper than the stored words. The path statement therefore does not explain why the equalized memory lost its words. It concerns binary words on the bit centers only, and the states the oscillator moved to need not be binary there. At margin 8 the clean words that were lost are among the shallower ones on each library, which agrees with the expectation in ED-02. At margin 4,096 on the original library the one clean word that was kept is the shallowest. [Lean executable](../../scripts/experiments/deepest-word-under-error-driven-memory.lean)

## Selection

The frozen rule selects among the six new arms by exact words summed over the three development libraries at the primary step. The sums are 8, 21, 2, 24, 2 and 24 for `margin-8-gain-1`, `margin-8-gain-4`, `margin-4096-gain-1`, `margin-4096-gain-4`, `margin-4096-reversed-gain-1` and `margin-4096-reversed-gain-4`. Two arms tie at 24. Both run at gain 4, so the first tie rule does not separate them. The second tie rule takes the smaller distance from the present memory, summed over the three libraries: 0.501915 for margin 4,096 in file order and 0.502208 in reversed order. The selected arm is **`margin-4096-gain-4`**: margin 4,096, file order, learned gain 4. The last tie rule, file order before reversed, would have chosen the same arm.

Three things stand beside this selection. The selected arm ties with the present memory at the same gain, 24 words each, and does not beat it. Its 24 words are 11, 13 and 0, so it failed completely on one of the three libraries. The two tied arms decoded every symbol alike, so the choice between them changes no prediction on the development libraries.

The confirmation pairs `margin-4096-gain-4` with `present-gain-4` on the fourth library. This selection was committed and pushed before the fourth library was opened.

## Confirmation on the fourth library

**Headline.** On the fourth library the selected arm, `margin-4096-gain-4`, recovered **11/16** corrupted words in one run. The present memory at the same gain, the paired control, recovered **8/16**. Both used 12,800 integration steps per cue. On the same cues the Hopfield network on the present pair memory recovers 15/16 and nearest-word lookup 16/16. [Predictions](error-driven-learning/fourth) · [Static references](parallel-storage-branches.md#shared-protocol)

| Memory | Gain | Steps per cue | Exact words | Coverage | Initially correct bits kept | Flips corrected | Omitted bits recovered | Exact clean probes | All four clean words held | Weakest anchored score |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|
| Margin 4,096, selected | 4 | 12,800 | 11/16 | 16/16 | 167/192 | 26/32 | 30/32 | 3/4 | no | 0.000737 |
| Present, paired control | 4 | 12,800 | 8/16 | 16/16 | 147/192 | 27/32 | 26/32 | 2/4 | no | 0.068711 |

The table uses the primary step. Every symbol of both arms repeated at the refined step with 25,600 steps per cue, and both weakest scores repeated to the last printed digit. Every answer was complete. The fourth library was run once, with these two arms only, after the selection had been pushed at `aef1963`.

**Paired by cue ID.** Seven cues were exact in both arms. Four were exact only with the selected arm: 002, 008, 014 and 015. One was exact only with the control: 016. Four were exact in neither. The difference is three words out of sixteen.

**By target word.** The control's eight exact cues are the eight cues of the complementary pair, words 1 and 2. The selected arm recovered 3, 4, 4 and 0 cues of words 1 to 4. It recovered every cue of word 3 and no cue of word 4.

**Clean probes.** With the selected arm, clean word 4 decoded as `1110100101010101`, which is no stored word and differs from word 4 in five bits. Words 1, 2 and 3 were exact. With the control, clean words 3 and 4 decoded as words 1 and 2. Neither arm held all four clean words at $t=40$.

**The memory.** Training at margin 4,096 converged in 217 passes on the fourth library. The total weight of a position lies between 0.854 and 1.243 times the present one. The links between bit centers have 0.905 of the present root-mean-square strength and 0.929 of its largest row sum, so neither strength ratio exceeds one. The distance from the present memory is 0.115. The depths of the four words are 70.47, 70.47, 70.47 and 67.23. Word 4, the one that was lost, is the shallowest. Under the present memory the depths are 116, 116, 56 and 48.

**Static reading of the same memories.** The static reading of the present memory recovers 15/16 scheduled cues and 81.66% of all 43,680 corruptions, which equals the two figures fixed in the shared protocol. The static reading of the selected memory recovers 16/16 scheduled cues and 93.89% of all corruptions, and it holds all four clean words. As frozen, these two memories are the only ones for which a report was made on the fourth library.

**Reading.** On this library the error-driven memory recovered three more words than the present memory at the same gain and the same number of steps, and it recovered a word outside the complementary pair. It did not reach the static reading of its own memory, 16/16, and it lost one stored word. Its weakest anchored score is 0.000737, so at least one symbol was read very close to the decision line, about 700 times the dead band. Over all four libraries the selected arm recovered 11, 13, 0 and 11 words, 35 of 64, and the present memory at gain 4 recovered 8 on each, 32 of 64. The failure on the third library is part of this result.

**Verification.** The simulator was built twice more from the unchanged source in a private directory, and its controls passed on both builds. Both builds gave identical files, and the archive is one of the two sets. The Lean scorer and the separate tally agree on every count in the table.

## Limits

- **Small and partly used data.** Every figure rests on 16 cues per library and one run per cue. The three development libraries had been used before, and the selection was made on them. The fourth library is one unseen library. The held-out benchmark stays untouched, and nothing here is a claim about the mission criterion. [Mission criterion](../decisions/ADR-100.md)
- **No gain in total on the development libraries.** The selected arm tied with the present memory at the same gain, 24 words each, and it recovered nothing on the third library. Why the third library fails is not explained. The diagnostic DI-01 rules out one explanation and offers no other.
- **Not at rest.** The readout is at $t=40$ only. The error-driven arms at gain 4 have weak anchored scores, and on the original library the selected arm returned eleven exact cues while three of its four clean words had moved. An exact cue here is a reading at one time and no proof of a resting state.
- **Slow at gain 1.** With total weight matched, the error-driven memories have 80% to 93% of the present memory's root-mean-square link strength. At gain 1 they corrected fewer flips than the present memory and recovered 8 and 2 words against 17. No gain between 1 and 4 and none above 4 was run.
- **The oscillator stays below the static reading.** The static reading of the selected memory allows 14, 12, 15 and 16 scheduled cues on the four libraries. One run reached 11, 13, 0 and 11.
- **One gate, static.** The gate reads the memory with the word held. A gate that tests the running oscillator was not tried. Margin 8 in reversed order was not run on the oscillator.
- **More than the agreement between positions changes.** A position that learns more gets stronger links to its own shoulders and to the background as well. The experiment does not separate this from the change in the agreement between positions.
- **Order was tested where it matters least.** At margin 4,096 the reversed order changed no symbol. At margin 8 the order changes the memory and its static reading, and that case was not run on the oscillator.
- **Lean covers the algebra.** The statements concern finite sums and the bit centers alone. They model neither the 128-site grid nor a trajectory. DI-01 was added after the results were known.
- **Internal review only.** The protocol, the implementation and the results were checked by the assistant acting as internal reviewer. No outside reviewer checked them, and independent Gate 1 remains open. [Review gates](../verification/review-gates.md)
- **Comparator.** A better pair memory improves the classical comparator too. The static reading of the selected memory is above the oscillator on three of the four libraries. [Comparator](../decisions/ADR-133.md)

## Reproduce the runs

Build the [Lean simulator](../../scripts/experiments/first-trained-recall.lean) in a private directory. An arm is named with its steps per time unit, and its files go to a folder named after both. The memory mode writes the training reports and static readings.

```sh
run_dir=$(mktemp -d)
scorer=scripts/experiments/recall-scoring.lean
lake lean scripts/experiments/error-driven-memory.lean -- -DwarningAsError=true
lean -c "$run_dir/pilot.c" scripts/experiments/first-trained-recall.lean
leanc -O3 -o "$run_dir/pilot" "$run_dir/pilot.c"
"$run_dir/pilot" --check
"$run_dir/pilot" --error-driven-synthetic
arms="present-gain-quarter:20 present-gain-1:80 present-gain-4:320 margin-8-gain-1:80 margin-8-gain-4:320"
arms="$arms margin-4096-gain-1:80 margin-4096-gain-4:320 margin-4096-reversed-gain-1:80 margin-4096-reversed-gain-4:320"
for pair in original:docs/experiments/first-recall second:docs/experiments/queried-bit-recall/replication \
    third:docs/experiments/third-library; do
  name=${pair%%:*}; lib=${pair#*:}; out="$run_dir/$name"
  mkdir -p "$out"
  lean --run "$scorer" --export-cues "$lib/schedule.tsv" > "$run_dir/$name-cues.tsv"
  awk '{printf "word-%d\t%s\t................\n", NR, $0}' "$lib/words.txt" > "$run_dir/$name-clean.tsv"
  "$run_dir/pilot" --error-driven-memory "$lib/words.txt" "$run_dir/$name-cues.tsv" "$out"
  for spec in $arms; do
    arm=${spec%%:*}; steps=${spec#*:}
    for n in "$steps" $((2 * steps)); do
      "$run_dir/pilot" --error-driven "$arm" "$n" "$lib/words.txt" "$run_dir/$name-cues.tsv" "$out"
    done
    lean --run "$scorer" "$lib/schedule.tsv" "$out/$arm/steps-$steps/direct.tsv"
    lean --run "$scorer" "$run_dir/$name-clean.tsv" "$out/$arm/steps-$steps/direct-clean.tsv"
  done
  for memory in present margin-8 margin-8-reversed margin-4096 margin-4096-reversed; do
    lean --run "$scorer" "$lib/schedule.tsv" "$out/memory/$memory/static.tsv"
  done
  lean --run "$scorer" --compare-durations "$lib/schedule.tsv" \
    "$out/present-gain-4/steps-320/direct.tsv" "$out/margin-4096-gain-4/steps-320/direct.tsv"
  python3 scripts/tally-error-driven-recall.py "$lib" "$out"
  diff -r "$out" "docs/experiments/error-driven-learning/$name"
done
```

The paired scorer labels its two inputs by training duration. Here the first input is the control and the second is the new arm. The static prediction files carry the endpoint label `40` because the scorer's format requires it. A static reading has no time. The last line of the loop compares the new files with the archive. The controls can be compared with the earlier archives in the same way.

```sh
for name in original second; do
  for spec in quarter:20 1:80 4:320; do
    gain=${spec%%:*}; steps=${spec#*:}
    for n in "$steps" $((2 * steps)); do
      diff -r "$run_dir/$name/present-gain-$gain/steps-$n" \
        "docs/experiments/longer-effective-time/$name/gain-$gain/steps-$n"
    done
  done
done
for n in 320 640; do
  diff -r "$run_dir/third/present-gain-4/steps-$n" "docs/experiments/second-harmonic-term/third/gain-4/steps-$n"
done
```

The confirmation used the selected arm, the paired control and their two memory reports only.

```sh
name=fourth; lib=docs/experiments/fourth-library; out="$run_dir/$name"
mkdir -p "$out"
lean --run "$scorer" --export-cues "$lib/schedule.tsv" > "$run_dir/$name-cues.tsv"
awk '{printf "word-%d\t%s\t................\n", NR, $0}' "$lib/words.txt" > "$run_dir/$name-clean.tsv"
for arm in margin-4096-gain-4 present-gain-4; do
  for n in 320 640; do
    "$run_dir/pilot" --error-driven "$arm" "$n" "$lib/words.txt" "$run_dir/$name-cues.tsv" "$out"
  done
  lean --run "$scorer" "$lib/schedule.tsv" "$out/$arm/steps-320/direct.tsv"
  lean --run "$scorer" "$run_dir/$name-clean.tsv" "$out/$arm/steps-320/direct-clean.tsv"
done
for memory in margin-4096 present; do
  "$run_dir/pilot" --error-driven-memory "$lib/words.txt" "$run_dir/$name-cues.tsv" "$out" "$memory"
  lean --run "$scorer" "$lib/schedule.tsv" "$out/memory/$memory/static.tsv"
done
lean --run "$scorer" --compare-durations "$lib/schedule.tsv" \
  "$out/present-gain-4/steps-320/direct.tsv" "$out/margin-4096-gain-4/steps-320/direct.tsv"
python3 scripts/tally-error-driven-recall.py "$lib" "$out"
diff -r "$out" docs/experiments/error-driven-learning/fourth
```

The diagnostic DI-01 has its own executable.

```sh
lean --run scripts/experiments/deepest-word-under-error-driven-memory.lean --check
for lib in docs/experiments/first-recall docs/experiments/queried-bit-recall/replication \
    docs/experiments/third-library; do
  lean --run scripts/experiments/deepest-word-under-error-driven-memory.lean "$lib/words.txt"
done
```

## Continuous integration

The Lean workflow was dispatched by hand on this branch, because it runs by itself on `main` only. It rejects admitted proofs and custom axioms, builds the library, runs the two audit files and runs the whole collection of research checks, which now includes the control of the DI-01 executable.

| Run | Commit | What the commit holds | Result |
|---|---|---|---|
| 49131751784 | `25f8d5a` | Implementation and post-implementation check | Passed |
| 49142623263 | `86ef926` | Development runs, selection, DI-01 and the confirmation | Passed |

The commit that adds this section changes this page only. The documentation check was run locally before every commit that touched Markdown and passed each time. The text of the frozen protocol and of the bounded review is unchanged since `523e988`, except that the path of the Lean file in the checks made before the freeze became a link.
