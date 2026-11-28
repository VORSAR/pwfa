import Std

/-!
# The mirrored two-network memory as a reference on the recall cues

The [experiment page](../../docs/experiments/mirrored-network-reference.md) freezes this
protocol and records the review findings MN-01 through MN-10. The file integrates the
effective equation (5) of Heger and Krischer, arXiv:1604.02085, for sixteen oscillator
pairs. It is a reference from the literature. It is not the PWFA design and shares no
code with the PWFA simulator. The [Lean identity](bit-among-fixed-neighbours.lean)
`mirrored_design_rate` gives the single-bit rate that the controls compare against.
The [scorer](recall-scoring.lean) reads the prediction files. Angles are in radians.
-/

namespace MirroredNetworkReference

private def bits := 16
private def pi := 3.14159265358979323846
-- Coupling strength, settled band and waiting period of the paper's Section V.
private def epsilon := 0.1
private def band := 0.9
private def waiting := 500
-- The paper states no cap on the run time. This value is the protocol's own.
private def cap := 10000
-- MN-06. A smaller rate counts as zero, so rounding cannot decide a bit.
private def rateFloor := 1e-12

-- A stored or presented 1 is +1, a 0 is -1 and an omitted position is 0.
private def spins (s : String) : Array Int :=
  s.toList.toArray.map fun c => if c == '1' then 1 else if c == '0' then -1 else 0

private def render (x : Array Int) : String :=
  String.ofList (x.toList.map fun v => if v > 0 then '1' else if v < 0 then '0' else '?')

private def opposite (w : String) : String :=
  w.map fun c => if c == '0' then '1' else if c == '1' then '0' else c

-- The paper's equation (2) with unit weights. The diagonal equals the number of words.
private def pairMatrix (words : List String) : Array Int := Id.run do
  let mut m := Array.replicate (bits*bits) (0 : Int)
  for w in words do
    let s := spins w
    for i in [:bits] do
      for j in [:bits] do
        m := m.set! (i*bits+j) (m[i*bits+j]! + s[i]! * s[j]!)
  return m

private def floats (m : Array Int) : FloatArray :=
  m.foldl (fun acc v => acc.push (Float.ofInt v)) (FloatArray.emptyWithCapacity m.size)

private def tabulate (f : Nat → Float) : FloatArray :=
  (List.range bits).foldl (fun acc i => acc.push (f i)) (FloatArray.emptyWithCapacity bits)

-- The bracket of equation (5) for pair i, given the cosines of all phase differences.
private def bracket (s : FloatArray) (words : Float) (a : FloatArray) (i : Nat) : Float := Id.run do
  let mut sum := 0.0
  for j in [:bits] do sum := sum + s[i*bits+j]! * a[j]!
  return sum - words / 2 * a[i]!

-- Equation (5) as printed: the rate of each phase difference.
private def angleRates (s : FloatArray) (words : Float) (theta : FloatArray) : FloatArray :=
  let a := tabulate fun j => Float.cos theta[j]!
  tabulate fun i => -(epsilon / bits.toFloat) * Float.sin theta[i]! * bracket s words a i

-- The same equation in the variable v with cos Δθ = tanh v. The two binary
-- values lie at infinity and the midpoint π/2 lies at exactly zero.
private def rates (s : FloatArray) (words : Float) (v : FloatArray) : FloatArray :=
  let a := tabulate fun j => Float.tanh v[j]!
  tabulate fun i =>
    let r := epsilon / bits.toFloat * bracket s words a i
    if Float.abs r < rateFloor then 0.0 else r

-- One explicit midpoint step of size h for a rate function.
private def midpoint (f : FloatArray → FloatArray) (h : Float) (x : FloatArray) : FloatArray :=
  let k1 := f x
  let k2 := f (tabulate fun i => x[i]! + h / 2 * k1[i]!)
  tabulate fun i => x[i]! + h * k2[i]!

private def cosines (v : FloatArray) : FloatArray := tabulate fun i => Float.tanh v[i]!

private def weakest (v : FloatArray) : Float :=
  (List.range bits).foldl (fun acc i => min acc (Float.abs (Float.tanh v[i]!))) 1.0

-- Symbol 1 at cos Δθ ≥ 0.9, symbol 0 at cos Δθ ≤ -0.9, unresolved in between.
private def decode (v : FloatArray) : String :=
  String.ofList ((List.range bits).map fun i =>
    let a := Float.tanh v[i]!
    if a >= band then '1' else if a <= -band then '0' else '?')

private inductive Omitted where
  | neutral | zeros | ones

-- A presented 1 starts at Δθ = δ and a presented 0 at π - δ. In the variable v
-- these are ± ln cot(δ/2). An omitted bit starts at π/2 or as a filled symbol.
private def start (delta : Float) (omitted : Omitted) (cue : String) : FloatArray :=
  let v0 := Float.log (1 / Float.tan (delta / 2))
  let symbols := cue.toList.toArray
  tabulate fun i =>
    let c := symbols[i]!
    let c := if c != '?' then c else match omitted with
      | .neutral => '?'
      | .zeros => '0'
      | .ones => '1'
    if c == '1' then v0 else if c == '0' then -v0 else 0.0

private structure Outcome where
  state : FloatArray
  steps : Nat
  settled : Bool

-- The paper's stopping rule: every |cos Δθ| at least 0.9 after each step of
-- the last 500 time units. Otherwise stop at the cap.
private def run (s : FloatArray) (words : Float) (perUnit : Nat) (v0 : FloatArray) : Outcome := Id.run do
  let h := 1 / perUnit.toFloat
  let need := waiting * perUnit
  let mut v := v0
  let mut held := 0
  let mut n := 0
  for _ in [:cap * perUnit] do
    v := midpoint (rates s words) h v
    n := n + 1
    held := if weakest v >= band then held + 1 else 0
    if held >= need then break
  return ⟨v, n, held >= need⟩

-- The left side of the paper's equation (8), doubled, for each bit of a binary word.
private def doubledSupport (m : Array Int) (x : Array Int) : List Int :=
  (List.range bits).map fun i =>
    2 * x[i]! * ((List.range bits).foldl (fun acc j => acc + m[i*bits+j]! * x[j]!) 0)

-- Equation (8): a binary word attracts when every bit's support exceeds M/2.
private def stability (m : Array Int) (count : Nat) (word : String) : String :=
  if word.toList.any (· == '?') then "incomplete" else
    let least := ((doubledSupport m (spins word)).min?).getD 0
    let needed : Int := count
    if least > needed then "attractor" else if least == needed then "marginal" else "unstable"

private def overlap (a b : String) : Int :=
  ((spins a).toList.zip (spins b).toList).foldl (fun acc (p, q) => acc + p * q) 0

-- The sum of absolute overlaps of one stored word with the others. Its largest
-- value over the stored words enters the paper's equations (10) and (20).
private def overlapSum (words : List String) (w : String) : Nat :=
  (words.filter (· != w)).foldl (fun acc u => acc + (overlap w u).natAbs) 0

private def orthogonal := ["1111111100000000", "1111000011110000", "1100110011001100", "1010101010101010"]
private def fixture := ["1111111100000000", "1111000011110001", "1100110011001110", "1010101110101010"]

#guard render (spins "10?0") == "10?0"
#guard opposite "10?1" == "01?0"
#guard (pairMatrix orthogonal)[0]! == 4 && (pairMatrix orthogonal)[1]! == 2
#guard (pairMatrix orthogonal)[6]! == 0 && (pairMatrix orthogonal)[15]! == -4
#guard orthogonal.all fun a => orthogonal.all fun b => a == b || overlap a b == 0
#guard overlapSum orthogonal "1111111100000000" == 0
#guard stability (pairMatrix orthogonal) 4 "1111111100000000" == "attractor"
#guard stability (pairMatrix orthogonal) 4 "0000000011111111" == "attractor"
#guard stability (pairMatrix orthogonal) 4 "0111111100000000" == "unstable"
#guard stability (pairMatrix orthogonal) 4 "1111111?00000000" == "incomplete"
#guard decode (start 0.05 .neutral "10?0101010101010") == "10?0101010101010"
#guard decode (start 0.2 .zeros "10?0101010101010") == "1000101010101010"
#guard decode (start 0.2 .ones "10?0101010101010") == "1010101010101010"

private def check (p : Bool) (msg : String) : IO Unit :=
  unless p do throw (IO.userError msg)

private def close (a b tolerance : Float) : Bool := Float.abs (a - b) <= tolerance

private def retrieve (words : List String) (delta : Float) (omitted : Omitted) (perUnit : Nat)
    (cue : String) : Outcome :=
  run (floats (pairMatrix words)) words.length.toFloat perUnit (start delta omitted cue)

private def flipAt (w : String) (k : Nat) : String :=
  String.ofList (w.toList.zipIdx.map fun (c, i) => if i == k then (if c == '1' then '0' else '1') else c)

-- The potential of the paper's Appendix B in the cosines a.
private def potential (s : FloatArray) (words : Float) (a : FloatArray) : Float := Id.run do
  let mut u := 0.0
  for l in [:bits] do
    for k in [:bits] do u := u + s[k*bits+l]! * a[k]! * a[l]!
    u := u - words / 2 * a[l]! * a[l]!
  return -(epsilon / (2 * bits.toFloat)) * u

-- The eight controls that the frozen protocol requires before any roster run.
private def controls : IO Unit := do
  let m := pairMatrix fixture
  let s := floats m
  let count := fixture.length.toFloat
  let word := fixture[1]!
  let binary (w : String) := tabulate fun i => if (spins w)[i]! > 0 then 0.0 else pi
  -- 1. A stored word is a balance point of equation (5) and stays put.
  let still := angleRates s count (binary word)
  check ((List.range bits).all fun i => Float.abs still[i]! < 1e-12) "balance at a stored word"
  for delta in [0.05, 0.2] do
    let kept := retrieve fixture delta .neutral 4 word
    check (kept.settled && kept.steps == waiting * 4 && decode kept.state == word)
      "a stored word stays put"
  -- 2. One free bit among binary neighbours follows the Lean identity
  -- `mirrored_design_rate`: sin Δ (h + M/2 cos Δ) = h cos θ + M/4 sin 2θ at θ = π/2 - Δ.
  let x := spins (flipAt (flipAt word 3) 9)
  for i in [0, 3, 9, 15] do
    let h := Float.ofInt ((List.range bits).foldl
      (fun acc j => if j == i then acc else acc + m[i*bits+j]! * x[j]!) 0)
    for angle in [0.3, 1.1, 2.0, 2.9] do
      let theta := tabulate fun j => if j == i then angle else if x[j]! > 0 then 0.0 else pi
      let rate := (angleRates s count theta)[i]! * (-(bits.toFloat) / epsilon)
      let t := pi / 2 - angle
      check (close rate (Float.sin angle * (h + count / 2 * Float.cos angle)) 1e-12 &&
        close rate (h * Float.cos t + count / 4 * Float.sin (2 * t)) 1e-12) "single-bit rate"
  -- 3. The variable v carries the same equation as the angles.
  let theta := tabulate fun i => 0.2 + 0.17 * i.toFloat
  let v := tabulate fun i => Float.atanh (Float.cos theta[i]!)
  let byAngle := angleRates s count theta
  let byV := rates s count v
  check ((List.range bits).all fun i => close byAngle[i]! (-(Float.sin theta[i]!) * byV[i]!) 1e-12)
    "change of variable in the rate"
  let mut th := theta
  let mut vv := v
  for _ in [:640] do
    th := midpoint (angleRates s count) (1 / 64) th
    vv := midpoint (rates s count) (1 / 64) vv
  check ((List.range bits).all fun i => close (Float.cos th[i]!) (Float.tanh vv[i]!) 1e-4)
    "change of variable along a run"
  check ((List.range bits).any fun i => Float.abs (Float.cos th[i]! - Float.cos theta[i]!) > 0.1)
    "the comparison run must move"
  -- 4. The pairwise sum equals the sum over words of projections.
  let a := cosines v
  let patterns := fixture.map spins
  check ((List.range bits).all fun i =>
    let projected := patterns.foldl (fun acc p =>
      acc + Float.ofInt p[i]! * (List.range bits).foldl (fun q j => q + Float.ofInt p[j]! * a[j]!) 0.0) 0.0
    close (projected - count / 2 * a[i]!) (bracket s count a i) 1e-12) "projection form"
  -- 5. Orthogonal words: the eigenvalue of equation (9) and the recall that
  -- equation (19) guarantees from one wrong pixel. Four positions per word
  -- keep the interpreted check short.
  let so := floats (pairMatrix orthogonal)
  for w in orthogonal do
    let base := binary w
    for i in [0, 7, 15] do
      let moved := tabulate fun j => base[j]! + (if j == i then 1e-6 else 0.0)
      let slope := ((angleRates so 4 moved)[i]! - (angleRates so 4 base)[i]!) / 1e-6
      check (close slope (-(epsilon * (1 - 4 / (2 * bits.toFloat)))) 1e-6) "eigenvalue at a stored word"
    check (stability (pairMatrix orthogonal) 4 w == "attractor" &&
      stability (pairMatrix orthogonal) 4 (opposite w) == "attractor") "orthogonal words attract"
    for k in [0, 5, 10, 15] do
      let got := retrieve orthogonal 0.05 .neutral 4 (flipAt w k)
      check (got.settled && decode got.state == w) s!"one wrong pixel at {k} of {w}"
  -- 6. The complement of a cue returns the complement of the answer.
  let cue := String.ofList ((flipAt (flipAt word 3) 9).toList.zipIdx.map fun (c, i) =>
    if i == 6 || i == 12 then '?' else c)
  let direct := retrieve fixture 0.2 .neutral 4 cue
  let mirrored := retrieve fixture 0.2 .neutral 4 (opposite cue)
  check (direct.settled && decode mirrored.state == opposite (decode direct.state) &&
    mirrored.steps == direct.steps) "mirror symmetry"
  -- 7. With no evidence every rate is exactly zero and nothing is decoded.
  let blank := start 0.05 .neutral "????????????????"
  let after := midpoint (rates s count) 0.25 blank
  check ((List.range bits).all fun i => (rates s count blank)[i]! == 0.0 && after[i]! == 0.0)
    "no evidence gives zero rates"
  check (decode after == "????????????????") "no evidence stays unresolved"
  -- 8. The potential of Appendix B never increases along a run.
  let mut state := start 0.2 .neutral cue
  let mut energy := potential s count (cosines state)
  let mut drop := 0.0
  for _ in [:2000] do
    state := midpoint (rates s count) 0.25 state
    let next := potential s count (cosines state)
    check (next <= energy + 1e-13) "the potential must not increase"
    drop := drop + (energy - next)
    energy := next
  check (drop > 0.01) "the potential must fall along the control run"
  IO.println "Mirrored-network controls passed"

private def readLines (path : String) : IO (List String) := do
  return ((← IO.FS.readFile path).splitOn "\n").map (·.dropSuffix "\r" |>.toString)
    |>.filter (!·.isEmpty)

private def readWords (path : String) : IO (List String) := do
  let words ← readLines path
  check (words.length == 4 && words.eraseDups.length == 4 &&
    words.all fun w => w.length == bits && w.toList.all fun c => c == '0' || c == '1')
    "expected four distinct 16-bit words"
  return words

-- Retrieval reads visible cues only. Write one prediction row and one stop row per cue.
private def recallFile (words : List String) (delta : Float) (omitted : Omitted) (perUnit : Nat)
    (cuesFile predictionsFile stopsFile : String) : IO Unit := do
  let m := pairMatrix words
  let mut predictions := ""
  let mut stops := ""
  let mut steps : List Nat := []
  let mut kinds : List String := []
  let mut capped := 0
  let mut faintest := 1.0
  for row in ← readLines cuesFile do
    let [id, cue] := row.splitOn "\t" | throw (IO.userError "expected ID and visible cue")
    check (cue.length == bits && cue.toList.all fun c => c == '0' || c == '1' || c == '?')
      s!"cue {id}: expected 16 symbols from 0, 1 and ?"
    let out := retrieve words delta omitted perUnit cue
    let answer := decode out.state
    let kind := stability m words.length answer
    let faint := weakest out.state
    predictions := predictions ++ s!"{id}\t40\t{answer}\n"
    stops := stops ++ s!"{id}\t{if out.settled then "settled" else "capped"}\t{out.steps}\t{faint}\t{kind}\n"
    steps := out.steps :: steps
    kinds := kind :: kinds
    faintest := min faintest faint
    unless out.settled do capped := capped + 1
  IO.FS.writeFile predictionsFile predictions
  IO.FS.writeFile stopsFile stops
  let total := steps.foldl (· + ·) 0
  IO.println s!"Cues {steps.length}; settled {steps.length - capped}; capped {capped}"
  IO.println s!"Integration steps per cue: least {(steps.min?).getD 0}, total {total} over {steps.length} cues, most {(steps.max?).getD 0}"
  IO.println s!"Final words by equation (8): attractor {kinds.count "attractor"}, marginal {kinds.count "marginal"}, unstable {kinds.count "unstable"}, incomplete {kinds.count "incomplete"}"
  IO.println s!"Smallest |cos| at the stop: {faintest}"

-- The paper's static criteria for one library. They read no cue.
private def criteria (words : List String) : IO Unit := do
  let m := pairMatrix words
  let count := words.length
  for w in words do
    let least := ((doubledSupport m (spins w)).min?).getD 0
    IO.println s!"{w}: equation (8) doubled, least left side {least} against {count}: {stability m count w}; overlap sum {overlapSum words w}"
  let worst := ((words.map (overlapSum words)).max?).getD 0
  IO.println s!"Largest overlap sum {worst}; equation (10) doubled asks for {2*worst} < {2*bits - count}: {if 2*worst < 2*bits - count then "met" else "not met"}"
  let bound : Int := 2 * ((bits : Int) - worst) - count
  IO.println s!"Equation (20) guarantees recognition for fewer than {bound}/{4*count} wrong pixels"

-- Presented bits that were correct in the cue and are still correct in the answer.
private def kept (scheduleFile predictionsFile : String) : IO Unit := do
  let mut answers : List (String × String) := []
  for row in ← readLines predictionsFile do
    let [id, _, word] := row.splitOn "\t" | throw (IO.userError "expected ID, endpoint and word")
    answers := (id, word) :: answers
  let mut retained := 0
  let mut presented := 0
  for row in ← readLines scheduleFile do
    let [id, target, labels] := row.splitOn "\t" | throw (IO.userError "expected ID, target and labels")
    let answer := ((answers.lookup id).getD "").toList.toArray
    for ((t, l), i) in (target.toList.zip labels.toList).zipIdx do
      if l == '.' then
        presented := presented + 1
        if answer[i]? == some t then retained := retained + 1
  IO.println s!"Initially correct bits retained: {retained}/{presented}"

end MirroredNetworkReference

open MirroredNetworkReference in
def main (args : List String) : IO UInt32 := do
  match args with
  | ["--check"] => controls
  | ["--criteria", library] => criteria (← readWords library)
  | ["--kept", schedule, predictions] => kept schedule predictions
  | ["--recall", offset, fill, step, library, cues, predictions, stops] =>
    -- Only the six frozen arms and the two frozen steps are accepted.
    let delta? := match offset with
      | "0.05" => some 0.05
      | "0.2" => some 0.2
      | _ => none
    let omitted? := match fill with
      | "neutral" => some Omitted.neutral
      | "zeros" => some Omitted.zeros
      | "ones" => some Omitted.ones
      | _ => none
    let perUnit? := match step with
      | "0.25" => some 4
      | "0.125" => some 8
      | _ => none
    let (some delta, some omitted, some perUnit) := (delta?, omitted?, perUnit?)
      | do
        IO.eprintln "offset must be 0.05 or 0.2, omitted bits neutral, zeros or ones, step 0.25 or 0.125"
        return 2
    recallFile (← readWords library) delta omitted perUnit cues predictions stops
  | _ =>
    IO.eprintln "Usage: mirrored-network-reference --check | --criteria WORDS | --kept SCHEDULE PREDICTIONS"
    IO.eprintln "       mirrored-network-reference --recall (0.05|0.2) (neutral|zeros|ones) (0.25|0.125) WORDS VISIBLE_CUES PREDICTIONS_OUT STOPS_OUT"
    return 2
  return 0
