# The mirrored two-network design as a reference on the same cues

On 2026-11-29 the owner directed that four approaches to one-run correction be tried in parallel branches. This page belongs to the branch `experiment/mirrored-network-reference`. It simulates the published effective equation of Heger and Krischer's mirrored two-network memory on the cues the other branches use. **It is a reference from the literature. It is not the PWFA design**, and it shares no code with the PWFA simulator. Any result here belongs to that design as a whole. [Shared protocol](parallel-one-run-branches.md) · [Literature note](../research/one-run-correction-in-the-literature.md) · [Paper](https://arxiv.org/abs/1604.02085)

## What the paper describes

**How it is built.** The design has two identical groups of $N$ oscillators. Every oscillator in one group has a partner of the same natural frequency in the other group, and the $N$ frequencies all differ. Inside a group the oscillators are not wired pair by pair. Each has one connection to a common node that carries the sum of the group's signals. The strength of this shared coupling varies in time. For the first group it is computed from the signals of the second group and the stored words, and for the second group from the signals of the first. The paper calls the layout MONACO. (Section II, equation (1), Fig. 1, Section VI)

**Where a bit lives.** A bit is the phase difference inside one pair. In step means +1 and half a turn apart means −1. A cue is loaded by coupling each pair directly for a short time, with a positive or a negative sign. A bit is read by multiplying the two signals of a pair and smoothing the product, which gives $\cos\Delta\theta_i$. (Section II, equation (3), Section VI)

**How many connections.** The stored words enter only through the two strength signals. Each is a sum over the $M$ stored words of a squared weighted sum of the $N$ oscillator signals. The wiring therefore grows as $N\cdot M$, where a network wired pair by pair needs $N^2$ connections. The paper says the saving "is not for free". Complexity moves from wires into time. All frequencies and all their differences must be distinct, the number of frequency components in the strength signal grows as $N^2$, and the coupling must be weak. (Section II, equation (4), Section VI, Table III, Appendix A)

**The effective equation.** For weak coupling the paper averages over the fast oscillations and obtains its equation (5) for the phase differences alone:

$$
\frac{d\,\Delta\theta_i}{dt}=-\frac{\epsilon}{N}\,\sin\Delta\theta_i\left(\sum_{j=1}^{N}S_{ij}\cos\Delta\theta_j-\frac{M}{2}\cos\Delta\theta_i\right),\qquad S_{ij}=\sum_{m=1}^{M}\alpha^m_i\alpha^m_j .
$$

The sum over $j$ includes $j=i$, where $S_{ii}=M$. Every resting state that attracts has all phase differences at 0 or π. Each stored word and its complement attract when the stored words do not overlap too much, and other binary patterns can attract as well. The paper derives a number of wrong pixels below which recognition is guaranteed, and reports that recognition usually succeeds well beyond that number. (Section III, equations (5)–(10), Section IV, equation (20), Section V)

**Relation to the vision.** The design computes through a signal shared by all oscillators and through timing, and not through fixed wires between pairs. That is the feature the project's vision cares about. It remains two lumped groups of oscillators with no spatial extent, so it is no wave field. [Vision statement](../vision/vision-statement.md)

**What was read.** The author manuscript, arXiv version 2 of 28 June 2016, was read in full on 2026-11-29: all 18 pages, with sections I–VII, appendices A and B and the three tables. The journal version, Phys. Rev. E 94, 022309, was not opened. The paper's own runs use the full equations (1) with 49 or 52 pairs and three words. This page simulates only equation (5), with 16 pairs and four words. It does not test whether two physical networks of that size would follow equation (5).

## Frozen protocol

**Inputs.** Use the two development libraries with their 16 corrupted cues and four clean probes each. Retrieval receives the visible symbols only, with `?` for an omitted bit. Only the scorer reads targets and corruption labels. [Original library](first-recall/schedule.tsv) · [Second library](queried-bit-recall/replication/schedule.tsv) · [Scoring rule](../decisions/ADR-122.md)

**Model.** Integrate equation (5) with $N=16$ pairs, the $M=4$ stored words of the library and $\epsilon=0.1$, the paper's value. Symbol 1 is $\alpha=+1$ at $\Delta\theta=0$, and symbol 0 is $\alpha=-1$ at $\Delta\theta=\pi$. Every word enters $S$ with weight one, as in the paper's equation (2). A common weight of ¼ would only rescale time. (Sections II and V A)

**Starting values.** The paper starts from the binary values of the cue. Exactly binary values are balance points of equation (5), so a wrong bit placed there never moves. The paper's own runs use the full equations (1), whose fast terms disturb the state. Here a presented 1 starts at $\Delta\theta=\delta$ and a presented 0 at $\pi-\delta$, with $\delta$ equal to 0.05 or 0.2 rad. Both leave $|\cos\Delta\theta|$ at 0.98 or above, inside the band the paper treats as settled. Equation (5) is mirror-symmetric about 0 and π, so the side of the offset does not matter. The offset is our choice. (Sections II and IV A 1)

**Omitted bits.** The paper fills a missing pixel "with +1 or −1 with equal probability". A random fill cannot be reproduced from the visible cue, so the arms cover both fixed outcomes: every omitted bit filled as 0, or every omitted bit filled as 1, each with the offset above. A third treatment starts an omitted bit at $\pi/2$, where $\cos\Delta\theta=0$ and the bit carries no guess. The paper does not describe that start. It is our choice, and it mirrors the PWFA rule that an omitted bit receives no stimulus. (Section II) [Omitted stimulus](../decisions/ADR-119.md)

**Arms.** There are six arms and all are reported. The order of the table is the order of preference in a tie.

| Arm | Offset δ in rad | Omitted bit |
|---|---:|---|
| `offset-0.05-neutral` | 0.05 | starts at π/2 |
| `offset-0.2-neutral` | 0.2 | starts at π/2 |
| `offset-0.05-zeros` | 0.05 | filled as 0 |
| `offset-0.2-zeros` | 0.2 | filled as 0 |
| `offset-0.05-ones` | 0.05 | filled as 1 |
| `offset-0.2-ones` | 0.2 | filled as 1 |

The neutral start comes first because it needs no guess. The smaller offset comes first because it is closer to the paper's binary start. The shared protocol's control, the present design at learned gain ¼, does not exist in this model class. The sanity controls below take its place. The executable accepts only these six arms and the two steps named below.

**Numerics.** Equation (5) keeps every phase difference strictly between 0 and π. Integrate it in the variable $v_i$ defined by $\cos\Delta\theta_i=\tanh v_i$, where it reads

$$
\frac{dv_i}{dt}=\frac{\epsilon}{N}\left(\sum_{j=1}^{N}S_{ij}\tanh v_j-\frac{M}{2}\tanh v_i\right).
$$

The binary values lie at $v=\pm\infty$ and $\pi/2$ lies at exactly zero. In the angle form the distance to a binary value soon falls below rounding error, and rounding would then set the time of any later reversal. The form above avoids that. It is the paper's pattern coordinate $\alpha_i=\cos\Delta\theta_i$ of equation (13) carried one step further. Use the explicit midpoint method with step 0.25 as the primary step and 0.125 as the check. No rate can exceed $(\epsilon/N)(MN+M/2)=0.4125$ per time unit, so the larger step moves no variable by more than 0.104. Treat a rate smaller than $10^{-12}$ in magnitude as zero. Over a whole run that moves no variable by more than $10^{-8}$, and it keeps rounding error from deciding a bit that has exactly no evidence. Require every symbol to agree between the two steps. (Section IV A 1)

Before freezing, these numerical settings were tried on one synthetic four-word library drawn from a private seed. It shares nothing with the three libraries. Only step agreement, step counts and cap hits were printed, and no score. No roster cue was run.

**Stopping rule.** The model has no origin and no $t=40$. Use the paper's rule with the paper's values. Check the state after every step. A run is **settled** at the first step where every $|\cos\Delta\theta_i|$ has been at least 0.9 after each step of the last 500 time units. A run is **capped** after 10,000 time units. The paper states no cap, so that value is ours. We read the paper's sentence as requiring the band to hold throughout the waiting period. The paper also stops early once a stored word is reached. It gives no threshold for that, and this protocol does not use it, which only costs steps. (Section V B)

**Readout.** Decode symbol 1 when $\cos\Delta\theta_i\ge0.9$ and symbol 0 when $\cos\Delta\theta_i\le-0.9$. Leave the symbol unresolved otherwise. A settled run returns a complete word, and unresolved symbols can arise only at the cap. The paper counts a recognition as successful when the projection of the final state on the target, divided by $N$, exceeds 0.99. The primary count here is the exact word under the project's scoring rule. Record the smallest $|\cos\Delta\theta_i|$ at the stop for each cue. Where it exceeds 0.99, the two criteria agree. (Section V B)

**Endpoint and reporting.** The primary endpoint is exact words out of all 16 scheduled cues. Unresolved answers count as misses. Report coverage, initially correct bits retained, flips corrected, omitted bits recovered, clean probes, agreement between the two steps, the number of integration steps per cue and the number of capped runs. The prediction files carry the endpoint label `40` because the scorer requires it. Here it is only a label. Show the Hopfield and nearest-word references on the same cues, with no expectation of equality. [Comparator](../decisions/ADR-133.md)

**Diagnostics that select nothing.** For each final word, record whether it is an attractor by the paper's equation (8), using exact integer arithmetic. For each library, evaluate equation (8) on the four stored words, the quantity $\Sigma_{max}$ of equation (10) and the bound of equation (20).

**Selection.** Select the arm with the most exact words summed over the two development libraries at step 0.25. Break a tie by the order of the arms table.

**Confirmation.** Run the third library once, with the selected arm only, at both steps, on its 16 cues and four clean probes. Report that result as the headline figure. Evaluate nothing on the third library before the arm is selected, including its static criteria. Change no setting after seeing any result. The held-out benchmark stays untouched. [Words](third-library/words.txt) · [Schedule](third-library/schedule.tsv)

**What is known in advance.** Lean shows that in equation (5) a bit displaced by $u$ from a binary value returns to it when its sign times the evidence from the other bits, plus $(M/2)\cos u$, is positive. A Hopfield update flips a bit on any opposing evidence. With $M=4$ this design holds a bit unless the evidence against it exceeds 2. The Hopfield rows are therefore a reference and no prediction. At a binary state the evidence is an even number. A bit with evidence of exactly 2 against it is marginal: it leaves only at third order in its offset, and the stopping rule will usually read it where it started. The paper's bound gives fewer than 1.75 wrong pixels for 16 pixels and four words even when the words are orthogonal. Every scheduled cue has two flips and two omitted bits, so the paper guarantees nothing for these cues. (Section IV B, equations (19) and (20)) [Lean statements](../../scripts/experiments/bit-among-fixed-neighbours.lean)

**Sanity controls.** No archived output exists for this model. The Std-only Lean executable `scripts/experiments/mirrored-network-reference.lean` must pass these controls in its `--check` mode before any roster run.

1. **Balance.** At the exactly binary angles of a stored word every rate of equation (5) is zero to rounding. Started at an offset, a stored word stays put and is read back.
2. **Single bit.** With the other bits at binary values, the rate of one free bit equals the right-hand side of the Lean identity `mirrored_design_rate`, with the evidence computed in integers.
3. **Change of variable.** At arbitrary angles the rate in $v$ times $-\sin\Delta\theta_i$ equals the rate of equation (5) as printed, and a short run of the angle form reaches the same state.
4. **Two forms of the sum.** The pairwise sum over $S_{ij}$ equals the sum over words of projections, the form behind the $N\cdot M$ wiring count.
5. **The paper's closed forms.** For four mutually orthogonal words the eigenvalue at a stored word is $-\epsilon(1-M/(2N))$, and a cue with one wrong pixel is recalled, as equation (19) guarantees.
6. **Symmetry.** The complement of a cue returns the complement of the answer.
7. **No evidence.** A cue with every bit omitted has exactly zero rates in a neutral arm and stays unresolved.
8. **Descent.** The potential of Appendix B never increases along a run.

## Bounded internal review

On 2026-11-29, against `f2f5eaa`, the assistant, acting as internal reviewer, closed the following findings in this design before implementation. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

- **MN-01, model class.** This model has no 128-site field, no origin, no learned gain and no $t=40$. A reader could take its score for a PWFA result. Label the page and every table as a literature reference, say that the `40` in the files is only a label, and attribute any result to the whole design: two networks, modulated shared coupling, the self term, and its own start and stop rules.
- **MN-02, what is simulated.** The paper's evidence comes from the full equations (1). Equation (5) is their average for weak coupling and suitable frequencies. Claim nothing about a physical network or the full equations at 16 pairs.
- **MN-03, binary start.** A wrong bit at an exactly binary value never moves under equation (5). The offset is a free choice that the paper does not fix. Name two offsets, report both, and keep both inside the paper's settled band.
- **MN-04, omitted bits.** The paper's random fill is not a function of the visible cue. Use both fixed fills so that neither is privileged, and label the neutral start as our own addition.
- **MN-05, stopping.** A rule chosen after seeing trajectories could favour an arm. Take the band, the waiting period and ε from the paper, add a cap, state our reading of the rule, and use the same band for the readout. A marginal bit or a slow chain of reversals can outlast the waiting period, so record for every final word whether it is an attractor by equation (8).
- **MN-06, rounding.** In the angle form the distance to a binary value falls below rounding error, π/2 is not an exact number, and a bit with no evidence would be decided by rounding before the cap. Integrate in $v$, set rates below $10^{-12}$ to zero, and require controls that tie this form to equation (5) as printed.
- **MN-07, controls without an archive.** With no archived output, an error of sign or of a factor could pass unnoticed. Require the balance, single-bit, closed-form, symmetry and descent controls before any roster run, and a separately written calculation of every symbol afterwards.
- **MN-08, selection.** Six arms on 32 cues can fit noise. Fix the arms, the tie order and the single confirmation run here. Evaluate nothing on the third library before selection.
- **MN-09, references.** The Hopfield rows use zero self-coupling and flip on any opposing evidence. This design holds a bit against evidence up to $M/2$. Show the rows beside the results and expect no equality. State in advance that the paper's guarantee does not reach cues with four defects.
- **MN-10, sources.** Cite the sections of the manuscript that were read, keep quotations short, and separate the paper's statements from our choices in every paragraph.

This scope authorizes the reference simulation and its comparison with the other branches. It selects no design. [Mission criterion](../decisions/ADR-100.md)

## Results

These are results of a reference model from the literature. They are not PWFA results. The protocol was frozen at `2469526` and the simulator at `427273a` on this branch, before any roster cue was run.

**One run of the mirrored design corrected most wrong bits and scored about as the static Hopfield reference.** On the third library the selected arm recovered **10/16** exact words. It corrected 26 of 32 flips, recovered 29 of 32 omitted bits and kept 173 of 192 initially correct bits. The Hopfield reference recovers 10/16 on the same cues and nearest-word lookup 16/16. [Third library predictions](mirrored-network-reference/third/step-0.25)

### Development libraries, all six arms

The table uses the primary step 0.25. Steps per cue are midpoint steps of the 16-variable system: the mean over the 16 cues, with the least and the most.

| Library | Arm | Exact words | Initially correct bits kept | Flips corrected | Omitted bits recovered | Clean probes | Steps per cue |
|---|---|---:|---:|---:|---:|---:|---:|
| Original | `offset-0.05-neutral` | 8/16 | 162/192 | 25/32 | 29/32 | 3/4 | 2,432 (2,103 to 3,078) |
| Original | `offset-0.2-neutral` | 8/16 | 162/192 | 25/32 | 29/32 | 3/4 | 2,272 (2,074 to 2,654) |
| Original | `offset-0.05-zeros` | 8/16 | 162/192 | 25/32 | 29/32 | 3/4 | 2,573 (2,115 to 3,365) |
| Original | `offset-0.2-zeros` | 8/16 | 162/192 | 25/32 | 29/32 | 3/4 | 2,351 (2,082 to 2,800) |
| Original | `offset-0.05-ones` | 8/16 | 162/192 | 25/32 | 29/32 | 3/4 | 2,433 (2,100 to 3,248) |
| Original | `offset-0.2-ones` | 8/16 | 162/192 | 25/32 | 29/32 | 3/4 | 2,273 (2,070 to 2,731) |
| Second | `offset-0.05-neutral` | 13/16 | 180/192 | 29/32 | 29/32 | 4/4 | 2,400 (2,115 to 3,355) |
| Second | `offset-0.2-neutral` | 13/16 | 180/192 | 29/32 | 29/32 | 4/4 | 2,261 (2,081 to 2,824) |
| Second | `offset-0.05-zeros` | 13/16 | 182/192 | 30/32 | 30/32 | 4/4 | 2,648 (2,133 to 3,811) |
| Second | `offset-0.2-zeros` | 13/16 | 179/192 | 30/32 | 29/32 | 4/4 | 2,492 (2,095 to 4,283) |
| Second | `offset-0.05-ones` | 14/16 | 185/192 | 30/32 | 29/32 | 4/4 | 2,472 (2,152 to 2,981) |
| Second | `offset-0.2-ones` | 14/16 | 185/192 | 30/32 | 29/32 | 4/4 | 2,325 (2,106 to 2,709) |

Every answer was complete, so coverage was 16/16 in every arm. Every run settled by the paper's rule and none reached the cap. Every symbol was the same at step 0.125. On the original library the six arms returned identical answers. On the second library the two offsets gave the same answers except on one cue under the zeros fill, and the treatment of omitted bits changed four cues. [Original library predictions](mirrored-network-reference/original/step-0.25) · [Second library predictions](mirrored-network-reference/second/step-0.25)

**Selection.** Summed over the two libraries, four arms recovered 21 words and the two arms that fill omitted bits as 1 recovered 22. The tie between those two goes to the smaller offset by the order fixed in advance. The selected arm is `offset-0.05-ones`. The margin is one word in 32. It records the rule being applied and is no evidence that filling with 1 is better.

### Confirmation on the third library

The third library was run once, with the selected arm, after the selection.

| Step | Exact words | Coverage | Initially correct bits kept | Flips corrected | Omitted bits recovered | Clean probes | Steps per cue |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 0.25 | 10/16 | 16/16 | 173/192 | 26/32 | 29/32 | 3/4 | 2,696 (2,148 to 4,186) |
| 0.125 | 10/16 | 16/16 | 173/192 | 26/32 | 29/32 | 3/4 | 5,392 (4,296 to 8,372) |

Every symbol agreed between the two steps, and every run settled.

### References on the same cues

| Library | Mirrored design, selected arm | Mirrored design, other arms | Hopfield network, equal weights | Nearest stored word |
|---|---:|---:|---:|---:|
| Original | 8/16 | 8/16 in each | 9/16 | 16/16 |
| Second | 14/16 | 13/16 or 14/16 | 12/16 | 16/16 |
| Third | 10/16 | not run | 10/16 | 16/16 |

The archived PWFA one-run readout recovered 0/16 words on each development library and corrected none of the 32 flips. The reference rows are static calculations. No equality with them was expected, and no difference from the Hopfield row exceeds two words in sixteen. [Archived one-run results](one-run-recall-at-the-comparison-alphabet.md#results-at-t40) · [Static references](parallel-one-run-branches.md#shared-protocol)

### What the design did with each word

**The complementary pair is recalled and the other words mostly are not.** In each library the first two words are complements of each other, so their pair values enter $S$ twice. All eight cues of that pair were recalled in every arm on the development libraries and in the confirmation run. For the other two words the counts were 0/4 and 0/4 on the original library, 3/4 or 4/4 and 1/4 or 2/4 on the second, and 0/4 and 2/4 on the third. Wrong answers were nearly always another stored word: all 8 on the original library, all but one in one arm on the second, and 4 of 6 on the third. These counts come from a separate tally outside Lean.

**Two of the twelve stored words are not resting states.** By the paper's equation (8), the fourth word of the original library and the third word of the third library do not attract. Their clean probes failed: the first slid to another stored word, and the second was still moving when the run stopped. No cue for either word was recalled. All four words of the second library attract, and its clean probes were 4/4. The paper's sufficient condition (10) holds for none of the libraries, and its bound (20) is negative for all three. That bound counts a complementary word as the largest possible overlap, although a complement adds the same pair values as the word itself.

**Four answers were read before the state had come to rest.** Every final word was an attractor by equation (8) except four: cue 002 of the second library under `offset-0.05-zeros`, and cues 007 and 014 and the clean probe of the third word on the third library. These runs met the waiting period while one bit was still leaving slowly, as finding MN-05 anticipated. All four answers were already wrong at the stop. The protocol did not follow them further. No exact word was affected.

**The paper's success test agrees with the exact-word count.** The smallest $|\cos\Delta\theta_i|$ at any stop was 0.9935. With every bit above 0.99, an exact word has a projection above 0.99 and a word with a wrong bit does not.

### Reading

- **One run of this design corrects wrong presented bits.** It corrected 25 to 30 of 32 flips per library. The archived PWFA one-run readout corrected none on the two development libraries.
- **It scores about as a static Hopfield network on the same pair values.** The counts were 8, 14 and 10 against 9, 12 and 10. Sixteen cues cannot rank differences of one or two words.
- **It shares the Hopfield reference's weakness on these libraries.** The pair that counts twice wins, and a stored word outside the pair may not be a resting state at all. [Static reference rates](../research/learned-retrieval-at-time-zero.md#static-references-on-the-two-development-libraries)
- **The start matters little here.** Between the two offsets, one answer in 96 changed. The omitted-bit rule changed the answer on four of the 32 development cues.
- **Cost.** A cue took 2,070 to 4,283 midpoint steps of 16 variables at the primary step, against 800 steps of a 128-site field in the archived PWFA runs. The waiting period of 500 time units sets a floor of 2,000 steps. The figures are shown for completeness and are no matched cost comparison.
- **Scope.** The result belongs to the whole design and to equation (5). It does not show that a physical pair of networks behaves this way at 16 pairs, and it does not show what any single ingredient would do inside the PWFA field. Every figure is a development result. The held-out benchmark and independent Gate 1 remain open.

## Verification

- **Controls.** The eight controls pass in the interpreter and in a native build. Control 5 uses four pixel positions for each of the four orthogonal words. In a scratch copy, a wrong self term, a wrong sign and a zeroed diagonal each made a control or a build-time guard fail.
- **Step agreement.** All 4,160 symbols of the primary-step files are identical at step 0.125: six arms on two libraries and the confirmation run, cues and clean probes.
- **Separate calculation.** A separately written calculation, kept outside the repository, reproduced all 8,320 symbols at both steps. It never forms the matrix $S$ and sums projections on the words instead. The same program integrated equation (5) as printed, in the angles and with the classical Runge–Kutta method at step 0.25, and reproduced all 4,160 primary-step symbols. This calculation is not in Lean.
- **Counts.** The Lean scorer reproduced the exact-word, coverage, flip and omitted-bit counts from the archived files. The executable's `--kept` mode reproduced the retained-bit counts. Its `--criteria` mode produced the statements about equations (8), (10) and (20). The static reference rows were reproduced with the pair-memory executable on all three libraries.
- **Archive.** A fresh native build reproduced every archived file of the two development libraries byte for byte. The third library was run once with the Lean executable. Afterwards it was only rescored, and recomputed once by the separate calculation.
- **Protocol.** No setting was changed after the freeze, and no setting outside the six arms was run. The protocol and review text above are unchanged since `2469526`. Only this section, the results and the reproduce commands were added. One comment in the simulator was corrected after the runs. Its code is unchanged since `427273a`, and the rebuilt executable reproduces the development archive.
- **Checks.** `python3 scripts/check-docs.py` and `bash scripts/check-lean-experiments.sh` pass.

The stop files beside the predictions hold one row per cue: the ID, whether the run settled or was capped, the number of steps, the smallest $|\cos\Delta\theta_i|$ at the stop, and the equation (8) class of the final word.

## Reproduce

The executable needs the pinned Lean toolchain and no project build. Run from the repository root. The loop rebuilds every development file and compares it with the archive. [Lean executable](../../scripts/experiments/mirrored-network-reference.lean) · [Scorer](../../scripts/experiments/recall-scoring.lean)

```sh
mirror=scripts/experiments/mirrored-network-reference.lean
scorer=scripts/experiments/recall-scoring.lean
archive=docs/experiments/mirrored-network-reference
lean --run "$mirror" --check
run_dir=$(mktemp -d)
lean -c "$run_dir/mirror.c" "$mirror" && leanc -O3 -o "$run_dir/mirror" "$run_dir/mirror.c"
for pair in original=docs/experiments/first-recall second=docs/experiments/queried-bit-recall/replication; do
  name=${pair%%=*}; lib=${pair#*=}; out="$run_dir/$name"; mkdir -p "$out"
  lean --run "$scorer" --export-cues "$lib/schedule.tsv" > "$out/cues.tsv"
  awk '{printf "word-%d\t%s\t................\n", NR, $0}' "$lib/words.txt" > "$out/clean.tsv"
  lean --run "$scorer" --export-cues "$out/clean.tsv" > "$out/clean-cues.tsv"
  "$run_dir/mirror" --criteria "$lib/words.txt"
  lean --run scripts/experiments/pair-memory-reference.lean --roster "$lib/words.txt" "$lib/schedule.tsv"
  for step in 0.25 0.125; do
    mkdir -p "$out/step-$step"
    for offset in 0.05 0.2; do
      for fill in neutral zeros ones; do
        arm="$out/step-$step/offset-$offset-$fill"
        "$run_dir/mirror" --recall "$offset" "$fill" "$step" "$lib/words.txt" "$out/cues.tsv" "$arm.tsv" "$arm-stops.tsv"
        "$run_dir/mirror" --recall "$offset" "$fill" "$step" "$lib/words.txt" "$out/clean-cues.tsv" "$arm-clean.tsv" "$arm-clean-stops.tsv"
        lean --run "$scorer" "$lib/schedule.tsv" "$arm.tsv"
        lean --run "$mirror" --kept "$lib/schedule.tsv" "$arm.tsv"
        lean --run "$scorer" "$out/clean.tsv" "$arm-clean.tsv"
      done
    done
    diff -r "$out/step-$step" "$archive/$name/step-$step"
  done
done
```

For the confirmation run, repeat the loop body with `third=docs/experiments/third-library` and the single arm `0.05 ones`.
