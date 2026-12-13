# Mission statement: solving the memory problem

**Status:** owner directive, 2026-12-13. The owner directed that one workstream be given the sole objective of finding a solution to the recall problem, and that whatever it produces be adversarially reviewed for truth and for alignment with the mission. This page is that workstream's charter. It authorizes research on a separate branch and adopts nothing as the design. [Vision statement](../vision/vision-statement.md) · [Roadmap](../roadmap.md) · [Review policy](../decisions/ADR-109.md)

## Purpose

Find a way for PWFA's oscillator memory to recall every stored word. This is the only goal.

## The problem

The memory stores four 16-bit words in the links between oscillators. Shown a damaged word, with two bits flipped and two hidden, it should settle on the right stored word in a single run. Today it recovers only the two words that are mirror images of each other, 8 of 16 test cues, and only with the wave coupling switched off. A Lean calculation points to how the words are stored as the cause. [Review of the four branches](../experiments/parallel-one-run-review.md) · [Storage rules](storage-rules-for-recall.md)

## What counts as a candidate solution

1. In one run, the memory recalls all four stored words from damaged cues and leaves undamaged words unchanged, on all three development word sets.
2. There is a mathematical reason it works: a stated theorem, proved in Lean, saying when a stored word is a stable resting state and, where it can be shown, how much damage it tolerates.
3. The result is placed honestly against the textbook memory network and nearest-word lookup, including whether an advantage over them is possible at all. [Comparator](../decisions/ADR-133.md) · [Mission criterion](../decisions/ADR-100.md)
4. Solutions where the wave dynamics do the work rank first. A known memory network under a new name is reported as that, and not as the answer.

## How to work

- Start with mathematics that already exists. Search the literature, read the papers themselves, and record what each one does and does not cover for this case.
- Where existing results fall short, derive new ones: state the theorem, prove it in Lean, and give the counterexample that marks where it stops holding.
- Test each idea on the smallest exact case before any large simulation.
- Keep a log of every idea tried, including those ruled out and why.

## Adversarial review

Everything this workstream produces will be examined by a separate reviewer whose job is to break it. The review tests two things: whether each claim is true, and whether the result serves the mission in the vision statement. The reviewer will rebuild every proof, rerun every figure, compare each Lean statement with the sentence that describes it, reopen the sources, and look for a simpler explanation of any success. Therefore:

- Make every claim checkable. Say what kind of claim it is, where its evidence is, and the command that reproduces it.
- State each theorem's assumptions in full, and say what the theorem does not show.
- Do not declare the problem solved. Nominate a candidate and list the strongest objections to it.
- An honest report that no solution was found, with what was ruled out and why, is a good outcome. An overstated solution is a failure.

## Limits

- Work on a separate branch. Do not push, and do not merge into main.
- Never open the fourth word set or any held-out data. Leave the three paused storage branches alone. [Storage branches](../experiments/parallel-storage-branches.md)
- Do not change an accepted decision. If a solution needs one changed, write it as a plain multiple-choice question for the owner, with the Lean evidence. [How to ask](../../CONTRIBUTING.md#asking-the-owner-for-a-decision)
- Keep proof, calculation, simulation and conjecture clearly apart. Leave no unproved gaps in Lean. Cite only sources that were opened.
- Follow the project's existing rules for review, records and commits. [Contributing](../../CONTRIBUTING.md)

## What to hand back

A findings note with the best candidate, its theorems and evidence, what was ruled out, the open risks and the recommended next step. [Findings and log](memory-solution.md)

## When to stop

When a candidate meets points 1 to 3 on the development word sets, or when a whole class of approaches can be shown not to work and no lead remains. Confirming on unseen words is a separate step that the owner starts.

## Amendments

- **2026-12-13:** The owner directed that this workstream save its work on a dedicated GitHub branch and that it may use CI to build that work. The limit "Do not push" is replaced by: push only to `research/memory-solution`; never push to or merge into main. Every other limit stands.
