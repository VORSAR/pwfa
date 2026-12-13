# Solving the memory problem: findings and log

**Status:** research log in progress, started 2026-12-13 on the branch `research/memory-solution`. Nothing here is adopted as the design, and nothing here is independently reviewed. [Mission statement](memory-solution-mission.md) · [Vision statement](../vision/vision-statement.md)

This page holds the working log, the claims ledger, the internal reviews required before each Lean file, and the findings note.

## Resume here

**Last updated:** 2026-12-13, session 2, entry L2.

**Done**

- Branch `research/memory-solution` checked out with upstream set; shared Lean cache linked (the `.lake` symlink is local and must never be committed).
- Mission statement and vision statement read in full.

**In progress**

- Required reading: all listed research, experiment and mathematics pages and the simulator are read (L1). Still to read: the listed decisions (ADR-093 to ADR-133), the Lean verification guide, and the static reference executables.
- Theory: one lead on paper (L2), nothing in Lean yet.

**Next three steps**

1. Read the listed decisions and the Lean guide; reproduce the simulator controls and the static reference figures and record the outputs.
2. Check L2 on the smallest exact case, then write the bounded review and the Lean file for the block-rotation identity and its corollaries.
3. Scout a candidate whose energy is convex in the squared overlaps on sixteen symbols, on the three development sets, before any Lean work on it.

## Log

Entries are numbered `L<n>` in the order the work was done. Each says what was read or tested, what it showed, and what it rules out.

### L0. Setup (2026-12-13)

Fresh start. An earlier session on this branch left no notes. Setup steps completed as listed under "Resume here".

### L1. Required reading, first pass (2026-12-13)

Read in full: the mission and vision statements, `CONTRIBUTING.md`, the roadmap, the review and shared protocol of the four one-run branches, the storage-rules note, the literature note on one-run correction, the time-zero note, the error-correction note, the spatial-memory reading note, the pilot-checks note, the memory and encoding pages, the benchmark and baseline pages, the shared protocol of the three storage branches (the page on main only; no branch was opened), and the simulator source `scripts/experiments/first-trained-recall.lean`. [Roadmap](../roadmap.md) · [Branch review](../experiments/parallel-one-run-review.md) · [Storage rules](storage-rules-for-recall.md) · [Literature note](one-run-correction-in-the-literature.md) · [Time-zero note](learned-retrieval-at-time-zero.md) · [Simulator](../../scripts/experiments/first-trained-recall.lean)

What the simulator does, as read from its source (a reading, not yet re-run):

- 128 sites on a 16×8 grid. Sixteen bit centres, each with two shoulder sites at $\pm(\pi/2)e^{-1/3}$, and 80 background sites at angle 0. The origin is site 0.
- Held memory: $m_{ij}$ is the mean over the four words of $\cos(a_i-a_j)$, where $a$ is the prepared angle field of a word.
- Retrieval with structure off: $\dot\theta_i=(g/N)\sum_j m_{ij}\sin(\theta_j-\theta_i)$. This is a gradient flow of $E=-(g/2N)\sum_{ij}m_{ij}\cos(\theta_i-\theta_j)$.
- Readout at $t=40$: the sign of $\sin(\theta_b-\theta_0)$ at each centre $b$, with a dead band of $10^{-6}$.

Observations from the reading that shape the plan (each is a claim to check, none is checked yet):

1. Because $\cos$ is even, a word and its mirror image give the same $m$. Every library has one complementary pair, so that pair has twice the weight of each other word.
2. Among the bit centres $m$ is the Hopfield matrix of the words. The centres are tied to the background only through the shoulders, because $\cos(\pm\pi/2)=0$.
3. Every state in which all centres are at $\pm 90°$ is an equilibrium of the centre-only dynamics, so a cue with flipped bits and no omitted bits starts exactly on an equilibrium. A wrong bit can move only through what the omitted bits, the shoulders or rounding supply.
4. The project documents treat "no isolated resting states" as a reported property of the Hebbian design. Nothing in the repository proves a statement of that kind, and nothing says whether it also holds for the decorrelating and error-driven pair memories.

### L2. First mathematical lead: energy along a block rotation (2026-12-13, pencil only, not yet in Lean)

Take any real symmetric coupling $C$ on a finite set of oscillators and $E(\theta)=-\tfrac12\sum_{ij}C_{ij}\cos(\theta_i-\theta_j)$. Take an equilibrium $\psi$, a subset $S$, and rotate the oscillators in $S$ rigidly by $\varphi$. Then, by pencil,

$$E(\varphi)=E(0)\,\frac{1+\cos\varphi}{2}+E(\pi)\,\frac{1-\cos\varphi}{2}.$$

The $\sin\varphi$ term is the net torque on the block and vanishes at an equilibrium. If this holds, three things follow for sixteen symbols at $\pm90°$ with any pair memory and first-harmonic coupling:

- Flipping any set of bits of a word gives another equilibrium, and the energy between the two is a straight line in $\cos\varphi$. There is never a barrier between two binary words.
- A word can be a strict energy minimum only if every other binary word that is not its global rotation has strictly higher energy. So at most one word and its mirror image can be isolated resting states, whatever the storage rule.
- Two words of equal energy are joined by a flat line. This would be the "lines of neutrally stable fixed points" reported in the literature, obtained here for every symmetric pair memory and not only the Hebbian one.

This would explain why every variant recovers the complementary pair only (it has twice the weight), and it would say that the decorrelating and error-driven pair memories cannot make four isolated resting states under the present retrieval law either. **Status: conjecture until L3 proves it in Lean and a small exact case confirms it.**

A second pencil result says what would create a barrier. Write $I_\mu=|\tfrac1n\sum_i\xi^\mu_ie^{i\theta_i}|^2$ for the squared overlap with word $\mu$. A pair memory has energy linear in the $I_\mu$. An energy that is convex in the $I_\mu$ (each word's say grows faster than its match) is concave in $\cos\varphi$ along a block rotation, so both ends can be strict minima with a ridge between them. A second-harmonic term does the same by another route. Both are known memory designs in oscillator form and will be reported as such.

## Claims ledger

No claims yet.

## Internal reviews

None yet.

## Owner questions

None yet.

## Objections a hostile reviewer should raise

To be written with the candidate, if one is found.
