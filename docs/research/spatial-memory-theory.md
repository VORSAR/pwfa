# Spatial memory theory: what Houben's amplitude equations offer PWFA

The literature check of 2026-11-28 found one source on memory recall in a spatially extended medium, and read only its abstract. On 2026-11-29 the spatial-coupling branch read the paper in full. This note records what the paper models, what it derives, what PWFA would need for the result to apply, and what the paper leaves out. [Earlier literature check](one-run-correction-in-the-literature.md) · [Branch protocol](../experiments/parallel-one-run-branches.md) · [Houben (2025)](https://arxiv.org/abs/2506.13576)

## What was read

Version 3 of the preprint, dated 17 October 2025, was read from start to end. It has four pages. The reading covered the abstract, the introduction, equations (1) to (3) with their coefficients, the section on pattern dynamics, the conclusions, both figures with their captions, and footnotes 29 to 31. The works it cites were not opened. No supplementary material or code was opened. The paper has no journal reference on its listing page.

## The model

**One real field.** The state is a scalar activity $u(\mathbf r,t)$ over a region of space. Each location has its own local dynamics $f(u)$ and receives a weighted sum of $g(u)$ from other locations, scaled by one global coupling strength $\gamma$. Footnote 29 says the scalar case is for simplicity and that the results extend to more components.

**One coupling that holds both space and memory.** The connectivity between two locations is a spatial kernel times the sum of the stored patterns' products, divided by the number of patterns $M$. The kernel is non-negative, depends on distance only and has unit integral. Each stored pattern has unit norm and zero mean. The paper states that "nearly orthogonal memory patterns will be assumed".

**A resting state near its threshold.** The uniform state $u=u_0$ is assumed to lose stability to a stored pattern once the coupling exceeds a critical value. The derivation works just above that value, where patterns are small and change slowly. It takes $u_0=0$ and takes $f$ and $g$ to be odd about it.

## What it derives

**Amplitude equations.** Each stored pattern gets an amplitude that varies slowly in space and time. Equation (3) gives its rate of change as a linear growth term, a cubic interaction among the amplitudes, and a diffusion term. The paper notes that these have the form known for periodic patterns, with two additions: the stored patterns can feed each other's growth, and they can diffuse into each other.

**Settling.** The amplitude equations follow a potential, so on the slow scales the system tends to a state that no longer changes.

**Selection.** In a uniform region one pattern grows to a fixed size and the others are suppressed. The paper says that for small enough distance from threshold "the only stable equilibria will be single pattern states". States in which several patterns share the same amplitude are unstable. Figure 1 compares a simulation of the full system holding three patterns with the amplitude equations.

**Fronts and domains.** A kernel of finite range gives a finite diffusion rate. A recalled pattern can then spread into an unpatterned region as a travelling front, and the paper gives the front speed as $\varepsilon\sqrt{2\alpha_{kk}D_{kk}}$. Figure 2 shows one such front in one space dimension. The paper also states that regions holding different patterns can sit side by side, and that a stronger memory can invade a weaker one. These two statements come without a figure.

## What PWFA would need for the result to apply

Each row compares an assumption the paper states with the present PWFA retrieval design. The right-hand column describes PWFA from its own records. It is this note's reading and is not a claim made by the paper.

| Assumption in the paper | PWFA today |
|---|---|
| The state is a real activity that can be small, with a uniform resting state. | Each site is a phase on the unit circle. Nothing can be small. Under the recovered lag a uniform state does not rest. It turns at the coupling strength times $-\sin\alpha$. |
| A location is driven by the activity of the other location alone. | A site is driven by the sine of the phase difference between the two sites, shifted by a lag. |
| The system sits just above an instability threshold, and patterns grow from small size. | No threshold has been identified. A cue is presented at full size, with bits at ±90°, and is read at a fixed time. |
| The spatial kernel multiplies the stored patterns. There is one coupling, and its range limits which stored pairs act. | The structural kernel holds no memory and is added to the learned field. The learned field uses every stored pair at any distance. |
| Stored patterns have zero mean and are nearly orthogonal. | The stored pair values include a uniform positive part, because every pair of background sites stores one. Each development library contains a word and its complement. |
| Recall is shown as growth from a small start. | The benchmark asks for an exact 16-bit word from a cue with two flipped and two omitted bits. |

The fourth row matters most for this branch. The form in which the kernel multiplies the stored pairs was option B when the learned retrieval field was chosen, and the owner selected option A, equal weight for every pair. The paper's fronts and domains belong to option B. Switching on the PWFA structural coupling adds a memory-free pull beside the learned field. That is a different mechanism, and the paper makes no statement about it. [Learned field](../decisions/ADR-128.md) · [Structural baseline](../decisions/ADR-076a.md)

The turning of a uniform state in the first row is a checked statement of the structural phase law. The paper's model has no counterpart to it. [Structural phase law](../../PWFA/TorusOscillator.lean)

Lean also checks the first two rows for one site with a given neighbourhood phase. The pull on the site is $\sin(\varphi-\theta-\alpha)$. At the recovered lag an in-phase site turns at least nine times faster than a bit a quarter turn away is pulled back. At zero lag an in-phase site does not turn and the pull is purely restoring. These are rates at one instant for one idealised site. They are not a result about recall. [Lean statements](../../scripts/experiments/structural-lag-rates.lean)

## What the paper does not cover

- Phase oscillators, a phase lag, and rotating or drifting states.
- A spatial coupling that carries no memory and acts beside a learned coupling.
- Correction of a full-size corrupted cue. The abstract says the equations capture pattern completion. The body shows growth from a small start and selection among stored patterns. It gives no count of errors that can be corrected, no basin size and no capacity.
- Strongly related patterns, such as a word and its complement.
- An instability in which patterns jump to a large size at onset. The conclusions say this case needs the expansion carried to higher order.
- The settings behind its two figures. The pages give no $f$, $g$, kernel or system size for them.

## Reading for PWFA

The paper offers a worked theory for a medium in which short-range connections carry the memory. In that medium recall spreads as a front, one stored pattern wins in each region, and different regions can hold different patterns. That is close in spirit to the vision of information as spatial and temporal patterns. It would bear on PWFA only if the learned coupling were limited by distance and the state could be written as a small departure from a resting state. Neither holds in the present design. [Vision statement](../vision/vision-statement.md)

The paper gives no reason to expect that switching on the present structural coupling helps or harms recall. That question is empirical and is measured on this branch. In that measurement no setting with the structural coupling on kept all four stored words. [Experiment](../experiments/one-run-recall-with-spatial-coupling.md#results-at-t40)

## How the source was checked

| Source | Checked on 2026-11-29 | Used for |
|---|---|---|
| Houben, *Amplitude equations of associative memory patterns in spatially distributed systems*, arXiv:2506.13576, version 3 | Author manuscript, all four pages read | Model, assumptions, amplitude equations, selection, fronts, stated limits |

No other source was opened for this note. The quotations are from the model section and the pattern-dynamics section of that manuscript. [Evidence register](evidence-register.md)
