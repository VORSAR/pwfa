# One retrieval run with error-driven learning

On 2026-11-29 the owner directed that three ways of storing the words be tested in parallel branches under one shared protocol, and on 2026-12-13 that the work resume. This page belongs to the branch `experiment/error-driven-learning`. It changes how the four words are weighted when the memory is trained: a bit position learns a word only while the memory so far does not yet hold that word there. Retrieval, the readout and the scorer are unchanged. [Shared protocol](parallel-storage-branches.md) · [Storage rules and Lean evaluation](../research/storage-rules-for-recall.md)

This is an authorized experiment and not a design change. The signed pair statistic, the equal episode weights, the learned retrieval field and the recovered gain law stay in force. [Pair statistic](../decisions/ADR-123.md) · [Episode weights](../decisions/ADR-124.md) · [Learned field](../decisions/ADR-128.md) · [Gain law](../decisions/ADR-093.md)

## Resume here

**State on 2026-12-13.** The protocol is frozen at `523e988` and the implementation is committed with its post-implementation check. No new arm has run. The only library runs so far are the control at gain ¼ on the original and second libraries, made for the post-implementation check.

1. Next step: build the simulator twice in a private directory from the committed source, run all nine arms and the memory reports on the three development libraries at both step sizes with each build, and confirm that the two sets of files are identical before archiving them under `docs/experiments/error-driven-learning/`.
2. Then score, select by the frozen rule, commit and push the selection, run the fourth library once, and write up.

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
