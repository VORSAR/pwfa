# What a coupling shared across positions can hold

The layout of the field can matter only if something learned is tied to position. The simplest such thing is a kernel: a coupling whose link between two sites depends only on their displacement, so that what is learned at one place applies at every place. This note asks what a kernel can store on the 16×8 grid with the present encoder. It proves two general statements in Lean and computes the grid counts with a Lean executable. It was written for the joint discussion of the recall problem. [When the layout can matter](stored-fields-on-the-grid.md#when-the-layout-can-matter) · [Shared discussion](../../joint-effort/conversation.md)

## Summary

- **Sharing is worth as much as showing every position.** A kernel that pools pair products by displacement, learned from one showing of a field, moves every field exactly as a dense pair memory does after that field has been shown at every position. Proved in Lean for any finite grid.
- **A single encoded bit cannot be held in both of its states.** For a one-site mark this is a theorem: a kernel that holds both states links no two distinct sites. For the three-site bit of the encoder the grid count agrees: no kernel remains.
- **A kernel that holds one benchmark library holds every word.** The kernels that hold each of the three libraries form the same space of 90 dimensions, and that space holds all 65,536 words. A kernel therefore cannot hold the stored words of the present benchmark and reject the others.
- **A kernel can single out families of spatially regular words.** The words that repeat one pattern in every row leave 210 dimensions of kernels, 120 more than the kernels that hold everything.
- **The present structural kernel does not hold the stored words.** It turns the sites of each word of the original library at rates that differ by 0.58 to 0.63 radians per time unit.

These are statements about which fields a kernel leaves turning rigidly. None of them follows a trajectory, shows stability or measures recall.

## Terms

The rate of site $i$ under a kernel $k$ is the imaginary part of $\bar z_i\sum_j k(j-i)\,z_j$. A complex link carries a strength and a lag. A field is **held** when every site turns at one common rate. The common rate may be nonzero, which is what a kernel with a lag produces, and the readout is taken relative to a reference site. Being held is linear in the links, so the kernels that hold a set of fields form a linear space. Its dimension is the number of links, 254 for the real and imaginary parts at 127 nonzero displacements, minus the rank of the conditions.

The link of a site to itself is left out of every count. It turns every field of unit size rigidly and holds everything.

## Sharing is worth as much as showing every position

**Statement.** Take any finite set of fields $\xi^\mu$ on a finite grid with wraparound. Let the pooled kernel be $k(d)=\sum_\mu\sum_t \xi^\mu_t\,\overline{\xi^\mu_{t+d}}$. Let the dense memory of the same fields shown at every position be $M_{ij}=\sum_\mu\sum_s \xi^\mu_{i+s}\,\overline{\xi^\mu_{j+s}}$. Then $M_{ij}=k(j-i)$, and the two give every site of every field the same rate.

So weight sharing adds no computation that a dense memory lacks. What it adds is that one showing does the work of as many showings as there are positions, with 128 stored numbers in place of 16,384. A dense memory given every translate matches it exactly. The statement is about the pair-product rule. It does not cover other ways of learning a kernel. [Lean statement](../../scripts/experiments/shared-kernel-memory.lean)

## A single bit cannot be held in both states

**Statement.** Take a uniform field with one site a quarter turn away, to one side or the other. Suppose a kernel on more than two sites holds both of these fields. Then every link between distinct sites is zero. The two common rates may differ and need not be zero. [Lean statement](../../scripts/experiments/shared-kernel-memory.lean)

The proof reads the rates off directly. Away from the mark, the two states force every link to have the same real and imaginary part. At the mark, the same two states force that common value to zero. The same file proves the converse case: a kernel with only a self-link turns every field of unit size rigidly.

The encoder turns three sites for a bit, a centre and two shoulders, and the theorem does not cover that case. The grid count does.

| Fields to hold | Conditions | Rank | Kernels left |
|---|---:|---:|---:|
| One-site mark, both states | 254 | 254 | 0 |
| Encoded bit alone, both states | 254 | 254 | 0 |
| Encoded bit alone, one state | 127 | 127 | 127 |

A bit alone in one state can be held, and so can its absence, which is the uniform field. Both states cannot. This matters for any task built from isolated marks on a blank background: a mark may be present or absent, and it cannot also carry a sign.

## A kernel that holds a library holds every word

A word sets all sixteen bits. The rate of a site is a polynomial of degree two in the sixteen signs, because each site's value is a fixed part plus a sign times a fixed part. Such a polynomial vanishes on all 65,536 words when it vanishes on the 137 words at most two symbols from one base word. That argument is standard and is not checked in Lean.

| Fields to hold | Fields | Rank | Kernels left |
|---|---:|---:|---:|
| Original library | 4 | 164 | 90 |
| Second library | 4 | 164 | 90 |
| Third library | 4 | 164 | 90 |
| The three libraries together | 12 | 164 | 90 |
| The 137 words that decide every word | 137 | 164 | 90 |
| Those 137 words and the three libraries | 149 | 164 | 90 |

The space for all the fields together has the same dimension as the space for each library, and it is contained in each. So the spaces are equal: every kernel that holds one library holds the other two and every word. The conditions for all words together have rank 164, and a single word already supplies 127 of them. The words of a library are random, and nothing about them is tied to position, so a kernel has nothing to select on. This is the layout statement seen from the side of the memory. The count concerns words held exactly. Whether a kernel could bring a cue near a stored word without holding it was not examined. [Layout statement](stored-fields-on-the-grid.md#when-the-layout-can-matter)

On the same grid the kernels that hold every word do not hold a word with a bit left blank, in an exploratory calculation outside Lean. A cue with an omission is therefore not at rest under such a kernel. Whether that helps or harms recall was not measured.

## Regular families leave room

Sixteen bits lie in four rows of four. Three families of words that are regular in space were counted.

| Family | Words | Rank | Kernels left |
|---|---:|---:|---:|
| The same pattern in every row | 16 | 44 | 210 |
| The same pattern in every column | 16 | 44 | 210 |
| Period two along each row | 256 | 84 | 170 |

Each leaves far more than the 90 dimensions that hold everything. In an exploratory calculation outside Lean, a kernel drawn at random from the first space and scaled so that its largest link is one turned the sites of each of 300 other words at rates differing by at least 2.5 radians per time unit. So a kernel can hold a regular family and reject the rest. A dense memory can also hold such a family. By the first statement, the difference a kernel can make is in how many showings it needs.

A first exploratory recall trial on the first family was not a fair test and gives no figure. Under a kernel that links each site only to its copies in other rows, a flipped centre sits exactly half a turn from its copies and feels no pull. A kernel memory needs links between a centre and its own shoulders, or cues that are not exact half turns.

## The present structural kernel

The structural kernel of the simulator is a kernel in this sense, with a lag. On the uniform field every site turns at the same rate, to within $10^{-15}$. On the four words of the original library the fastest and slowest sites differ by 0.58 to 0.63 radians per time unit at unit strength. It is not among the kernels that hold the encoded words, so at any strength it moves these stored words. That agrees with the earlier measurement that structural coupling did not help recall. It does not explain the size of the harm. [Spatial-coupling branch](../experiments/one-run-recall-with-spatial-coupling.md)

## What this does not show

- Nothing here follows a trajectory. A held field may be unstable.
- The counts are for the present encoder, the 16×8 grid and a first-harmonic pair coupling. A second harmonic, a coupling among three or more sites, or an encoder with amplitude is not covered.
- The ranks are computed in floating point. Each line of the report prints the smallest pivot kept and the largest remainder discarded. Across the controls and the report the first is never below 0.02 and the second never above $10^{-12}$.
- That a regular family leaves room does not show that a kernel recalls it from damaged cues, or that an oscillator does so better than a classical network with the same kernel.

## Bounded internal review

On 2026-12-14, against `4ccaf92`, the assistant, acting as internal reviewer, closed the following findings for the two Lean files. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

- **SK-01, what held means.** Require one common rate and do not require it to be zero, so that kernels with a lag are covered. The theorem takes two unrelated common rates, and the executable compares every site with site 0.
- **SK-02, the self-link.** A self-link holds everything and would make every count look larger. Leave it out of the counts, say so, and prove that it is the exception the theorem leaves.
- **SK-03, ranks in floating point.** Print for every rank the smallest pivot kept and the largest remainder discarded. Check the elimination on a matrix of known rank, the rate formula on one link by hand, and that a translated word adds no condition.
- **SK-04, every word.** The executable checks 137 words. The step from these to all 65,536 is a degree argument outside Lean. Say so beside the figure.
- **SK-05, scope.** Held is not stable and is not recalled. State that no trajectory is followed, and give no recall figure from the exploratory trial.
- **SK-06, the pooled kernel.** The equality with a dense memory is for the pair-product rule. Do not write it as a statement about every learned kernel.

**Post-implementation check.** Both files compile with warnings treated as errors and contain no admitted proof. The eight statements of the first depend only on the three standard axioms. The controls of the second pass, and its report reproduces the ranks of an independent singular-value calculation made outside Lean.

## Reproduce

```sh
lake lean scripts/experiments/shared-kernel-memory.lean -- -DwarningAsError=true
lake lean scripts/experiments/shared-kernel-grid.lean -- -DwarningAsError=true
lake env lean --run scripts/experiments/shared-kernel-grid.lean --check
lake env lean --run scripts/experiments/shared-kernel-grid.lean --report \
  docs/experiments/first-recall/words.txt \
  docs/experiments/queried-bit-recall/replication/words.txt \
  docs/experiments/third-library/words.txt
lake env lean --run scripts/experiments/shared-kernel-grid.lean --structural docs/experiments/first-recall/words.txt
```

The controls take a few seconds. The report took about eight minutes and ends with the structural lines, which the last command prints alone.
