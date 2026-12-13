import Std

/-!
# First trained 16-bit recall development run

The [frozen protocol](../../docs/experiments/first-trained-recall.md) specifies
the one library, equations, inputs and scoring boundary for this experiment.
This executable reads training words and **visible** cues. The separate Lean
scorer has the evaluation targets and corruption labels. Angles are in radians.
The [held-training comparison](../../docs/experiments/held-word-training.md)
changes the phase history during training and reuses the original retrieval path.
The [structural retrieval comparison](../../docs/experiments/structural-coupling-at-retrieval.md)
uses each trained matrix in both retrieval conditions.
The [queried-bit experiment](../../docs/experiments/recall-with-queried-bit-hidden.md)
uses the same oscillator to reconstruct each position from a separately prepared cue.
The [complement-weight comparison](../../docs/experiments/complement-balanced-training.md)
changes only the coefficients of the four held episode matrices.
The [alphabet comparison](../../docs/experiments/one-run-recall-at-the-comparison-alphabet.md)
changes only the signed bit angle, in training and retrieval together.
The [gain comparison](../../docs/experiments/one-run-recall-with-longer-effective-time.md)
changes only the learned gain at retrieval and shortens the step in proportion.
The [second-harmonic experiment](../../docs/experiments/one-run-recall-with-a-second-harmonic-term.md)
adds a pull between bit centers at retrieval and raises the learned gain in named arms.
The [spatial-coupling experiment](../../docs/experiments/one-run-recall-with-spatial-coupling.md)
makes the structural lag a parameter of the retrieval operator and ties the step to the gain.
The [competing-patterns experiment](../../docs/experiments/one-run-recall-with-competing-patterns.md)
keeps the four held episode summaries apart and weights them by their match with the field.
-/

namespace FirstRecall

private def nx := 16
private def ny := 8
private def sites := nx * ny
private def pi := 3.14159265358979323846
private def structuralLag := pi / 2 - 0.1
private def vector (n : Nat) (f : Nat → Float) : FloatArray := Id.run do
  let mut a := FloatArray.emptyWithCapacity n
  for i in [:n] do a := a.push (f i)
  return a

-- Grid nodes and bit centers coincide on the origin-aligned 16×8 grid.
private def center (bit : Nat) := 2 + 4 * (bit % 4) + nx * (1 + 2 * (bit / 4))

private def axisDistance (n a b : Nat) : Float :=
  let d := max a b - min a b
  (min d (n-d)).toFloat / n.toFloat

private def distanceSq (a b : Nat) : Float :=
  let x := axisDistance nx (a % nx) (b % nx)
  let y := axisDistance ny (a / nx) (b / nx)
  x*x + y*y

-- The factor e converting the structural bump to a peak-one bump cancels
-- under row normalization. For the encoder the value at the peak matters.
private def bump (s : Float) : Float :=
  if s < 1 then Float.exp (-s / (1-s)) else 0

-- The bit angle is the primary quarter turn unless an arm states another.
private def prepare (symbols : String) (amplitude : Float := pi/2) : FloatArray := Id.run do
  let mut a := vector sites fun _ => 0
  for (c, bit) in symbols.toList.zipIdx do
    if c != '?' then
      let angle := if c == '1' then amplitude else -amplitude
      for i in [:sites] do
        a := a.set! i (a[i]! + angle * bump (64 * distanceSq i (center bit)))
  return a

private def structuralWeights : FloatArray := Id.run do
  let raw i j := bump (16 * distanceSq i j)
  let mass := (vector sites (raw 0)).foldl (· + ·) 0
  return vector (sites*sites) fun k => raw (k / sites) (k % sites) / mass

private structure Entry where
  site : Nat
  re : Float
  im : Float
private abbrev Coupling := Array (Array Entry)

-- Structural weights carry exp(-iα); the frozen learned matrix has zero lag
-- and a single source-area factor 1/N (ADR-128/129). Both include the diagonal.
-- WF-02: α defaults to the recovered lag, so every earlier mode is unchanged.
private def coupling (weights : FloatArray) (learned : Option FloatArray) (gain : Float)
    (structuralStrength : Float := 1) (lag : Float := structuralLag) :
    Coupling := Id.run do
  let mut rows := #[]
  for i in [:sites] do
    let mut row := #[]
    for j in [:sites] do
      let k := i*sites+j
      -- IS-01 scales a normalized structural row without scaling the learned field.
      let w := structuralStrength * weights[k]!
      let l := match learned with
        | some m => gain * m[k]! / sites.toFloat
        | none => 0
      if w != 0 || l != 0 then
        row := row.push ⟨j, w*Float.cos lag + l, -w*Float.sin lag⟩
    rows := rows.push row
  return rows

private structure Phases where
  co : FloatArray
  si : FloatArray
  deriving Inhabited

private def phases (a : FloatArray) : Phases :=
  ⟨vector sites (fun i => Float.cos a[i]!), vector sites (fun i => Float.sin a[i]!)⟩

-- Imaginary part of conjugate(z_i) times the combined structural and
-- learned mean. The resulting real number is the angular velocity.
private def velocity (op : Coupling) (z : Phases) : FloatArray := Id.run do
  let mut speeds := FloatArray.emptyWithCapacity sites
  for row in op do
    let i := speeds.size
    let mut re := 0.0
    let mut im := 0.0
    for e in row do
      let c := z.co[e.site]!
      let s := z.si[e.site]!
      re := re + e.re*c - e.im*s
      im := im + e.re*s + e.im*c
    speeds := speeds.push (z.co[i]! * im - z.si[i]! * re)
  return speeds

private def advance (a v : FloatArray) (dt : Float) : FloatArray :=
  vector sites fun i => a[i]! + dt*v[i]!

-- SH-01: the second-harmonic pull acts between the sixteen bit centers only.
-- Each center adds `rate` times the sum of sin 2(θ_j - θ_i) over the other
-- fifteen, formed as twice the sine times the cosine of the difference.
-- Shoulder and background sites keep the speed they were given.
private def secondHarmonic (z : Phases) (rate : Float) (speeds : FloatArray) : FloatArray := Id.run do
  let mut speeds := speeds
  for bit in [:16] do
    let i := center bit
    let mut pull := 0.0
    for other in [:16] do
      if other != bit then
        let j := center other
        let sine := z.si[j]! * z.co[i]! - z.co[j]! * z.si[i]!
        let cosine := z.co[j]! * z.co[i]! + z.si[j]! * z.si[i]!
        pull := pull + 2 * sine * cosine
    speeds := speeds.set! i (speeds[i]! + rate * pull)
  return speeds

-- SH-05: the gain multiplies the added term as it multiplies the learned
-- field. `strength` is the total 15ε on one center, in units of the memory.
private def harmonicRate (gain strength : Float) : Float :=
  gain * (strength / 15) / sites.toFloat

-- SH-06: a zero rate skips the added term, so every earlier mode is unchanged.
private def speed (op : Coupling) (z : Phases) (second : Float) : FloatArray :=
  if second == 0 then velocity op z else secondHarmonic z second (velocity op z)

-- The same midpoint snapshot supplies both the final update and the pair
-- statistic. Every new phase is represented on the unit circle via sin/cos.
private def step (op : Coupling) (a : FloatArray) (dt : Float) (second : Float := 0) :
    FloatArray × Phases :=
  let mid := phases (advance a (speed op (phases a) second) (dt/2))
  (advance a (speed op mid second) dt, mid)

private def accumulate (sum : FloatArray) (mid : Phases) : FloatArray := Id.run do
  let mut sum := sum
  for i in [:sites] do
    let c := mid.co[i]!
    let s := mid.si[i]!
    for j in [:sites] do
      let k := i*sites+j
      sum := sum.set! k (sum[k]! + (c*mid.co[j]! + s*mid.si[j]!))
  return sum

-- ADR-124 through ADR-127 give each of four full windows equal weight.
-- All four have the same duration and constant dt in a single condition.
private def train (words : List String) (op : Coupling) (duration resolution : Nat) :
    FloatArray := Id.run do
  let steps := duration*resolution
  let dt := 1 / resolution.toFloat
  let mut sum := vector (sites*sites) fun _ => 0
  for w in words do
    let mut a := prepare w
    for _ in [:steps] do
      let (next, mid) := step op a dt
      sum := accumulate sum mid
      a := next
  return vector sum.size fun k => sum[k]! / (words.length*steps).toFloat

-- In a held episode every midpoint has the same prepared phases. Integer
-- numerators weight each complete matrix, including background sites.
-- The denominator is their sum, so the learned gain has the same scale.
private def heldMean (terms : List (String × Nat)) (amplitude : Float := pi/2) :
    FloatArray := Id.run do
  let mut sum := vector (sites*sites) fun _ => 0
  let mut total := 0
  for (word, count) in terms do
    let field := phases (prepare word amplitude)
    for _ in [:count] do sum := accumulate sum field
    total := total + count
  return vector sum.size fun k => sum[k]! / total.toFloat

-- ADR-124 gives each held episode one vote in the original control.
private def trainHeld (words : List String) (amplitude : Float := pi/2) : FloatArray :=
  heldMean (words.map fun w => (w, 1)) amplitude

-- BW-01: readWords supplies four distinct binary words. For the experimental
-- arm only, both members of the unique complementary pair get one sixth.
-- Each remaining word gets two sixths, regardless of training-file order.
private def balancedTerms (words : List String) : Option (List (String × Nat)) := do
  let terms := words.map fun w =>
    let opposite := w.map fun c => if c == '0' then '1' else '0'
    (w, if words.contains opposite then 1 else 2)
  guard (terms.countP (fun t => t.2 == 1) == 2)
  return terms

#guard balancedTerms ["010", "000", "011", "111"] ==
  some [("010", 2), ("000", 1), ("011", 2), ("111", 1)]
#guard (balancedTerms ["000", "001", "010", "011"]).isNone
#guard (balancedTerms ["000", "111", "010", "101"]).isNone

private def validMemory (m : FloatArray) : Bool := Id.run do
  for i in [:sites] do
    if Float.abs (m[i*sites+i]! - 1) > 1e-10 then return false
    for j in [:sites] do
      let v := m[i*sites+j]!
      if !v.isFinite || Float.abs v > 1+1e-10 || Float.abs (v-m[j*sites+i]!) > 1e-10 then
        return false
  return true

private def decode (a : FloatArray) : String := Id.run do
  if !(a.foldl (fun ok t => ok && t.isFinite) true) then return "FAILED"
  let mut bits := ""
  for b in [:16] do
    let score := Float.sin (a[center b]! - a[0]!)
    bits := bits.push (if score > 0.000001 then '1' else if score < -0.000001 then '0' else '?')
  return bits

private def evolveCue (op : Coupling) (symbols : String) (resolution : Nat)
    (amplitude : Float := pi/2) (second : Float := 0) : FloatArray := Id.run do
  let mut a := prepare symbols amplitude
  let dt := 1 / resolution.toFloat
  for _ in [:40*resolution] do a := (step op a dt second).1
  return a

private def retrieve (op : Coupling) (symbols : String) (resolution : Nat)
    (amplitude : Float := pi/2) : String :=
  decode (evolveCue op symbols resolution amplitude)

-- CA-04: the weakest anchored signal among the sixteen decoded positions.
private def weakest (a : FloatArray) : Float :=
  (List.range 16).foldl (fun m b =>
    let score := Float.abs (Float.sin (a[center b]! - a[0]!))
    if score < m then score else m) 1

-- QB-01: restart with the original cue for every bit and omit that bit
-- before encoding. Only its own decoded symbol enters the assembled word.
private def assembleContext (predict : String → String) (symbols : String) : String := Id.run do
  let original := symbols.toList
  let mut answer := ""
  for j in [:original.length] do
    let decoded := predict (String.ofList (original.set j '?'))
    if decoded == "FAILED" then return "FAILED"
    answer := answer.push decoded.toList[j]!
  return answer

-- ET-02: an arm multiplies the control gain of 1/4 and the control step count
-- by the same whole number. Gain times step keeps its archived value, and no
-- arm can run at another step.
private def gainArms : List (String × Nat) :=
  [("gain-quarter", 1), ("gain-1", 4), ("gain-2", 8), ("gain-4", 16), ("gain-8", 32),
   ("gain-16", 64)]

private def armGain (multiple : Nat) : Float := 0.25 * multiple.toFloat

#guard gainArms.map (fun arm => armGain arm.2) == [0.25, 1, 2, 4, 8, 16]
#guard gainArms.map (fun arm => 20 * arm.2) == [20, 80, 160, 320, 640, 1280]
#guard gainArms.map (fun arm => 40 * arm.2) == [40, 160, 320, 640, 1280, 2560]
#guard gainArms.all fun arm => armGain arm.2 / (20 * arm.2).toFloat == 0.25 * 0.05

#guard assembleContext id "10?0" == "????"
#guard assembleContext (fun _ => "10?0") "0110" == "10?0"
#guard assembleContext (fun q => if q == "0?10" then "FAILED" else "1111") "0110" == "FAILED"
#guard assembleContext (fun q => match q with
  | "?10?" => "1???"
  | "0?0?" => "?0??"
  | "01??" => "??1?"
  | "010?" => "???0"
  | _ => "FAILED") "010?" == "1010"

private def check (p : Bool) (msg : String) : IO Unit :=
  unless p do throw (IO.userError msg)

-- The synchronized trajectory and isolated positive pair torque catch sign,
-- area, phase lag, and angular-update errors before running a whole library.
private def controls : IO Unit := do
  let clean := "0011010011110001"
  let mixed := "?01101001111000?"
  check (decode (prepare clean) == clean && decode (prepare mixed) == mixed &&
    (prepare clean)[0]! == 0) "encoding / anchored sign"
  let uniform := vector sites fun _ => 0
  let op := coupling structuralWeights none 0
  let expected := -Float.sin structuralLag
  let (a, mid) := step op uniform 0.05
  check ((velocity op (phases uniform)).foldl (fun ok x => ok && Float.abs (x-expected) < 1e-12) true &&
    Float.abs (a[0]! - 0.05*expected) < 1e-12 &&
    Float.abs (mid.si[0]! - Float.sin (0.025*expected)) < 1e-12) "synchronized midpoint"
  let memory := vector (sites*sites) fun k =>
    if k == 1 || k == sites || k / sites == k % sites then 1 else 0
  let two := phases (uniform.set! 1 (pi/2))
  let pair := coupling (vector (sites*sites) fun _ => 0) (some memory) 0.25
  let v := velocity pair two
  let rate := 0.25 / sites.toFloat
  check (Float.abs (v[0]!-rate) < 1e-12 && Float.abs (v[1]!+rate) < 1e-12) "isolated pair"
  let sample := accumulate (vector (sites*sites) fun _ => 0) two
  check (validMemory sample && Float.abs sample[1]! < 1e-12 && sample[2]! == 1) "sample alignment"

  -- SR-02 isolates the structural contribution, with a nonzero learned
  -- torque. Removing both interactions must leave an arbitrary cue still.
  let combined := velocity (coupling structuralWeights (some memory) 0.25) two
  let structural := velocity op two
  check ((List.range sites).all fun i => Float.abs (combined[i]! - v[i]! - structural[i]!) < 1e-12)
    "retrieval contributions add"
  for strength in ([0.0, 0.25, 0.5, 0.75] : List Float) do
    let scaled := velocity (coupling structuralWeights (some memory) 0.25 strength) two
    check ((List.range sites).all fun i =>
      Float.abs (scaled[i]! - (v[i]! + strength*structural[i]!)) < 1e-12)
      s!"structural strength {strength} must preserve the full learned torque"
  let noInteraction := coupling (vector (sites*sites) fun _ => 0) none 0
  let initial := prepare mixed
  check ((step noInteraction initial 0.05).1 == initial) "zero-coupling cue retention"

  -- HT-01 checks four distinct words. At the first three centers their
  -- signed agreements give +1/2, -1/2 and 0 for the three different pairs.
  -- The neighboring bump site also contributes at its actual prepared phase.
  let held := trainHeld ["0000000000000000", "0010000000000000",
                         "1100000000000000", "0100000000000000"]
  let pairAt (a b : Nat) := held[center a * sites + center b]!
  check (validMemory held && Float.abs (pairAt 0 1 - 0.5) < 1e-12 &&
    Float.abs (pairAt 1 2 + 0.5) < 1e-12 && Float.abs (pairAt 0 2) < 1e-12 &&
    Float.abs (held[center 0 + 1]! - Float.cos (pi/2 * bump 0.25)) < 1e-12)
    "held full-field training mean"

  -- BW-02: for these four words, the two first bit centers agree in
  -- both complementary fields and disagree in both others. Equal weighting
  -- gives zero there; the selected coefficients give (1+1-2-2)/6.
  let library := ["0000000000000000", "1111111111111111", "1000000000000000", "0100000000000000"]
  let some terms := balancedTerms library | throw (IO.userError "expected one complement pair")
  let some reversed := balancedTerms library.reverse | throw (IO.userError "lost complement on reversal")
  let weighted := heldMean terms
  let k := center 0 * sites + center 1
  check (validMemory weighted && Float.abs ((trainHeld library)[k]!) < 1e-12 &&
    Float.abs (weighted[k]! + 1/3) < 1e-12 && reversed == terms.reverse)
    "complement weights, normalization and ordering"

  -- CA-02: at the comparison alphabet a prepared cue still decodes at once.
  -- For the HT-01 words the first three centers agree in 3, 1 and 2 of the
  -- four fields, so they store 3/4, 1/4 and 1/2. A center stores cos 45° with
  -- the origin. An isolated unlike pair pulls together at ±45° and feels no
  -- pull at ±90°.
  let quarter := pi/4
  check (decode (prepare clean quarter) == clean && decode (prepare mixed quarter) == mixed)
    "comparison alphabet encoding"
  let heldQuarter := trainHeld ["0000000000000000", "0010000000000000",
                                "1100000000000000", "0100000000000000"] quarter
  let quarterPair (a b : Nat) := heldQuarter[center a * sites + center b]!
  check (validMemory heldQuarter && Float.abs (quarterPair 0 1 - 0.75) < 1e-12 &&
    Float.abs (quarterPair 1 2 - 0.25) < 1e-12 && Float.abs (quarterPair 0 2 - 0.5) < 1e-12 &&
    Float.abs (heldQuarter[center 0 * sites]! - Float.cos quarter) < 1e-12)
    "held memory at the comparison alphabet"
  let unlike (amplitude : Float) := phases ((uniform.set! 0 amplitude).set! 1 (-amplitude))
  let pullQuarter := velocity pair (unlike quarter)
  let pullHalf := velocity pair (unlike (pi/2))
  check (Float.abs (pullQuarter[0]! + rate) < 1e-12 && Float.abs (pullQuarter[1]! - rate) < 1e-12 &&
    Float.abs pullHalf[0]! < 1e-12 && Float.abs pullHalf[1]! < 1e-12)
    "pair pull at the two alphabets"

  -- ET-02: with structural strength zero the velocity of every arm is the
  -- control velocity times the gain ratio, and one step of every arm at its
  -- own step size lands where one control step lands. The cue must be moving
  -- for the comparison to mean anything. An isolated pair at gain 16 turns
  -- at 16/128.
  let controlOp := coupling structuralWeights (some held) 0.25 0
  let controlSpeed := velocity controlOp (phases initial)
  let controlStep := (step controlOp initial 0.05).1
  check ((List.range sites).any fun i => Float.abs controlSpeed[i]! > 1e-3) "moving control cue"
  for (arm, multiple) in gainArms do
    let ratio := multiple.toFloat
    let op := coupling structuralWeights (some held) (armGain multiple) 0
    let speed := velocity op (phases initial)
    let next := (step op initial (1 / (20 * multiple).toFloat)).1
    check ((List.range sites).all fun i =>
      Float.abs (speed[i]! - ratio * controlSpeed[i]!) < 1e-12 &&
      Float.abs (next[i]! - controlStep[i]!) < 1e-12)
      s!"{arm} must scale the control velocity and repeat the control step"
  let fast := velocity (coupling (vector (sites*sites) fun _ => 0) (some memory) 16) two
  check (Float.abs (fast[0]! - 16 / sites.toFloat) < 1e-12 &&
    Float.abs (fast[1]! + 16 / sites.toFloat) < 1e-12) "isolated pair at gain 16"

  -- SH-01: the added term vanishes on a prepared word and on a prepared cue,
  -- where every center is at ±90° or 0°. With gain 4 and total strength 1, a
  -- center displaced by u among fifteen at rest returns at (4/128) sin 2u, and
  -- each of the others follows it at a fifteenth of that. In a prepared word a
  -- bit displaced toward 0° is pushed back toward its own position.
  let isCenter (i : Nat) := (List.range 16).any (center · == i)
  let still := vector sites fun _ => 0
  let harmonic := harmonicRate 4 1
  check ([clean, mixed].all fun w =>
      (speed noInteraction (phases (prepare w)) harmonic).foldl
        (fun ok x => ok && Float.abs x < 1e-12) true)
    "second harmonic on a prepared cue"
  let u := 0.3
  let lone := speed noInteraction (phases (still.set! (center 0) u)) harmonic
  check ((List.range sites).all fun i =>
      if i == center 0 then Float.abs (lone[i]! + Float.sin (2*u) / 32) < 1e-12
      else if isCenter i then Float.abs (lone[i]! - Float.sin (2*u) / 480) < 1e-12
      else lone[i]! == 0)
    "one displaced center among fifteen"
  let moved := (prepare clean).set! (center 0) (-(pi/2 - u))
  let restoring := speed noInteraction (phases moved) harmonic
  check (Float.abs (restoring[center 0]! + Float.sin (2*u) / 32) < 1e-12)
    "a displaced bit returns to its position"

  -- For an arbitrary field the term equals the sine of the doubled difference
  -- taken from the angles, and every site that is no bit center keeps exactly
  -- the speed of the learned field. A zero rate reproduces that field exactly.
  let rough := vector sites fun i => initial[i]! + 0.2 * Float.sin (1 + 3 * i.toFloat)
  let quarterGain := coupling (vector (sites*sites) fun _ => 0) (some held) 0.25 0
  let learnedOnly := velocity quarterGain (phases rough)
  let withTerm := speed quarterGain (phases rough) (harmonicRate 0.25 1)
  check ((List.range sites).all fun i =>
      if isCenter i then
        let direct := (List.range 16).foldl (fun sum b =>
          if center b == i then sum else sum + Float.sin (2 * (rough[center b]! - rough[i]!))) 0
        Float.abs (withTerm[i]! - learnedOnly[i]! - harmonicRate 0.25 1 * direct) < 1e-12
      else withTerm[i]! == learnedOnly[i]!)
    "second harmonic between bit centers only"
  check (speed quarterGain (phases rough) 0 == learnedOnly &&
    (step quarterGain rough 0.05 0).1 == (step quarterGain rough 0.05).1)
    "zero strength leaves the learned field alone"

  -- SH-05: the gain multiplies the whole retrieval velocity, the added term
  -- included. One step at gain 4 and step 1/320 equals one at gain 1/4 and 1/20.
  let fourGain := coupling (vector (sites*sites) fun _ => 0) (some held) 4 0
  let slow := (step quarterGain rough 0.05 (harmonicRate 0.25 1)).1
  let fast := (step fourGain rough (0.05/16) (harmonicRate 4 1)).1
  check (((List.range sites).all fun i => Float.abs (slow[i]! - fast[i]!) < 1e-12) &&
      ((List.range 16).all fun b => Float.abs (slow[center b]! - rough[center b]!) > 1e-6))
    "gain as a clock with the added term"

  -- WF-05: at zero lag and at the recovered lag a synchronized field turns at
  -- -s sin α. One site set a quarter turn ahead of or behind an otherwise
  -- uniform field keeps its own weight w in the row, so it turns at
  -- -s (w sin α ± (1-w) cos α). The lag never reaches the learned pull, and
  -- the learned pull is proportional to the gain.
  let selfWeight := structuralWeights[5*sites+5]!
  check (selfWeight > 0 && selfWeight < 1) "structural self weight"
  for lag in ([0.0, structuralLag] : List Float) do
    for strength in ([0.25, 1.0] : List Float) do
      let spatial := coupling structuralWeights none 0 strength lag
      check ((velocity spatial (phases uniform)).foldl
        (fun ok x => ok && Float.abs (x + strength*Float.sin lag) < 1e-12) true)
        s!"synchronized rate at lag {lag} and strength {strength}"
      for side in ([1.0, -1.0] : List Float) do
        let turned := velocity spatial (phases (uniform.set! 5 (side*pi/2)))
        let expected := -strength *
          (selfWeight*Float.sin lag + side*(1-selfWeight)*Float.cos lag)
        check (Float.abs (turned[5]! - expected) < 1e-12)
          s!"quarter-turn rate at lag {lag}, strength {strength}, side {side}"
      let alone := velocity (coupling structuralWeights none 0 1 lag) two
      for gain in ([0.25, 4.0] : List Float) do
        let both := velocity (coupling structuralWeights (some memory) gain strength lag) two
        check ((List.range sites).all fun i =>
          Float.abs (both[i]! - (gain/0.25)*v[i]! - strength*alone[i]!) < 1e-12)
          s!"learned pull at lag {lag}, strength {strength}, gain {gain}"
  let ahead := velocity (coupling structuralWeights none 0 1 0) (phases (uniform.set! 5 (pi/2)))
  check (Float.abs (ahead[5]! + (1-selfWeight)) < 1e-12 &&
    (velocity (coupling structuralWeights none 0 1 0) (phases uniform)).foldl
      (fun ok x => ok && x == 0) true) "zero lag restores without turning"
  let explicit := velocity (coupling structuralWeights (some memory) 0.25 1 structuralLag) two
  check ((List.range sites).all fun i => explicit[i]! == combined[i]!)
    "default operator uses the recovered lag"
  let fast := velocity (coupling (vector (sites*sites) fun _ => 0) (some memory) 4) two
  check (Float.abs (fast[0]! - 4/sites.toFloat) < 1e-12 &&
    Float.abs (fast[1]! + 4/sites.toFloat) < 1e-12) "isolated pair at gain 4"

private def wordOK (s : String) (allowMask : Bool) : Bool :=
  s.length == 16 && s.toList.all fun c => c == '0' || c == '1' || (allowMask && c == '?')

private def readLines (path : String) : IO (List String) := do
  return ((← IO.FS.readFile path).splitOn "\n").map (·.dropSuffix "\r" |>.toString)
    |>.filter (!·.isEmpty)

private def writePredictions (output : System.FilePath) (cues : List (String × String))
    (predict : String → String) : IO Unit := do
  let rows := cues.map fun (id, symbols) => id ++ "\t40\t" ++ predict symbols
  IO.FS.writeFile output (String.intercalate "\n" rows ++ "\n")
  IO.eprintln s!"Wrote {output}"

private def writeArm (output : System.FilePath) (op : Coupling) (cues : List (String × String))
    (resolution : Nat) : IO Unit :=
  writePredictions output cues (fun s => retrieve op s resolution)

private def readWords (wordsFile : String) : IO (List String) := do
  let words ← readLines wordsFile
  check (words.length == 4 && words.eraseDups.length == 4 && words.all (wordOK · false))
    "expected four distinct 16-bit training words"
  return words

private def readCues (cuesFile : String) : IO (List (String × String)) := do
  let mut cues := #[]
  for row in ← readLines cuesFile do
    let [id, symbols] := row.splitOn "\t" | throw (IO.userError "expected ID and visible cue")
    check (!id.isEmpty && wordOK symbols true) "invalid visible cue"
    cues := cues.push (id, symbols)
  let ids := cues.toList.map Prod.fst
  check (ids.length == 16 && ids.eraseDups.length == 16) "expected 16 distinct development cue IDs"
  return cues.toList

-- DI-02 is a static information check. It sees only a visible cue and the
-- four training words. An equal best distance is an unresolved prediction.
private def visibleDistance (cue word : String) : Nat :=
  (cue.toList.zip word.toList).countP fun (c, b) => c != '?' && c != b

private def nearest (words : List String) (cue : String) : Option String := do
  let distances := words.map fun w => (w, visibleDistance cue w)
  let best ← (distances.map Prod.snd).min?
  let [(w, _)] := distances.filter (·.2 == best) | none
  return w

#guard nearest ["0000", "1111"] "?010" == some "0000"
#guard nearest ["0000", "1111"] "?01?" == none
#guard nearest ["0000", "1111"] "????" == none

private def run (resolution : Nat) (words : List String) (cues : List (String × String))
    (directory : String) : IO Unit := do
  controls
  let dest : System.FilePath := directory
  IO.FS.createDirAll dest
  let weights := structuralWeights
  let structural := coupling weights none 0
  writeArm (dest / "off.tsv") structural cues resolution
  for duration in [25, 50] do
    let m := train words structural duration resolution
    check (validMemory m) s!"invalid {duration}-unit trained memory"
    writeArm (dest / s!"trained-{duration}.tsv") (coupling weights (some m) 0.25) cues resolution

private def cleanProbes (words : List String) : List (String × String) :=
  words.zipIdx.map fun (w, i) => (s!"word-{i+1}", w)

private def writeProbes (directory : System.FilePath) (label : String) (op : Coupling)
    (words : List String) (cues : List (String × String)) (resolution : Nat) : IO Unit := do
  IO.FS.createDirAll directory
  writeArm (directory / s!"{label}.tsv") op cues resolution
  writeArm (directory / s!"{label}-clean.tsv") op (cleanProbes words) resolution

-- HT-02 changes only the trained matrix. Both the damaged and clean cues
-- are released normally, with structural coupling active all the way to t=40.
private def runHeld (resolution : Nat) (words : List String) (cues : List (String × String))
    (directory : String) : IO Unit := do
  controls
  let held := trainHeld words
  check (validMemory held) "invalid held training memory"
  let op := coupling structuralWeights (some held) 0.25
  writeProbes directory "held" op words cues resolution

-- SR-01: train each matrix once, then pass that very matrix to both
-- retrieval operators. The free training trajectories always use structure.
private def compareRetrieval (resolution : Nat) (words : List String)
    (cues : List (String × String)) (directory : String) : IO Unit := do
  controls
  let weights := structuralWeights
  let trainingOp := coupling weights none 0
  let zeroWeights := vector (sites*sites) fun _ => 0
  let matrices := [("free-25", train words trainingOp 25 resolution),
                   ("free-50", train words trainingOp 50 resolution),
                   ("held", trainHeld words)]
  let dest : System.FilePath := directory
  for (label, memory) in matrices do
    check (validMemory memory) s!"invalid {label} training memory"
    for (arm, spatial) in [("structural-on", weights), ("structural-off", zeroWeights)] do
      let op := coupling spatial (some memory) 0.25
      writeProbes (dest / arm) label op words cues resolution

-- The predeclared strength screen keeps the same held matrix and gain at
-- every point. Zero and one reproduce the paired comparison as controls.
private def compareHeldStrengths (resolution : Nat) (words : List String)
    (cues : List (String × String)) (directory : System.FilePath) : IO Unit := do
  controls
  let held := trainHeld words
  check (validMemory held) "invalid held training memory"
  let weights := structuralWeights
  for (arm, strength) in [("zero", 0.0), ("quarter", 0.25), ("half", 0.5),
                           ("three-quarters", 0.75), ("one", 1.0)] do
    let op := coupling weights (some held) 0.25 strength
    writeProbes (directory / arm) "held" op words cues resolution

-- QB-02: the only difference between the two readouts is the presented
-- cue and which bit is taken from each trajectory. Neither predictor sees
-- the target or the positions that were deliberately flipped.
private def compareContext (resolution : Nat) (words : List String)
    (cues : List (String × String)) (directory : System.FilePath) (balanced : Bool := false) : IO Unit := do
  controls
  let memory ← if balanced then do
    let some terms := balancedTerms words
      | throw (IO.userError "balanced training requires exactly one complementary pair")
    pure (heldMean terms)
  else pure (trainHeld words)
  check (validMemory memory) "invalid held training memory"
  let op := coupling structuralWeights (some memory) 0.25 0
  writeProbes directory "direct" op words cues resolution
  let predict := assembleContext (fun s => retrieve op s resolution)
  writePredictions (directory / "context.tsv") cues predict
  writePredictions (directory / "context-clean.tsv") (cleanProbes words) predict

-- CA-02 and CA-03: one alphabet per arm, for training and retrieval alike.
-- The primary arm repeats the archived equal-weight runs as the control.
private def compareAlphabets (resolution : Nat) (words : List String)
    (cues : List (String × String)) (directory : System.FilePath) : IO Unit := do
  controls
  for (arm, amplitude) in [("primary", pi/2), ("comparison", pi/4)] do
    let memory := trainHeld words amplitude
    check (validMemory memory) s!"invalid held memory at the {arm} alphabet"
    let op := coupling structuralWeights (some memory) 0.25 0
    let dest := directory / arm
    IO.FS.createDirAll dest
    let run := fun s => retrieve op s resolution amplitude
    let probes := cleanProbes words
    writePredictions (dest / "direct.tsv") cues run
    writePredictions (dest / "direct-clean.tsv") probes run
    let predict := assembleContext run
    writePredictions (dest / "context.tsv") cues predict
    writePredictions (dest / "context-clean.tsv") probes predict
    let margin := (cues ++ probes).foldl (fun m (_, s) =>
      let score := weakest (evolveCue op s resolution amplitude)
      if score < m then score else m) 1
    IO.FS.writeFile (dest / "weakest-score.txt") s!"{margin}\n"

-- The gain, second-harmonic and spatial-coupling modes all retrieve here. An
-- arm passes its steps per time unit, its learned gain, the structural
-- strength and lag, and the total second-harmonic strength 15ε. The defaults
-- are the present design: gain 1/4, structural strength zero, the recovered
-- lag and no added term. One trajectory per cue supplies all sixteen symbols
-- and its weakest anchored score. Each mode keeps its own table of arms and
-- its own rule for the steps it accepts.
private def writeOneRun (directory : System.FilePath) (memory : FloatArray) (words : List String)
    (cues : List (String × String)) (resolution : Nat) (gain : Float := 0.25)
    (strength : Float := 0) (lag : Float := structuralLag) (harmonic : Float := 0) : IO Unit := do
  let op := coupling structuralWeights (some memory) gain strength lag
  let rate := harmonicRate gain harmonic
  IO.FS.createDirAll directory
  let mut margin := 1.0
  for (label, roster) in [("direct", cues), ("direct-clean", cleanProbes words)] do
    let mut rows := #[]
    for (id, symbols) in roster do
      let final := evolveCue op symbols resolution (pi/2) rate
      rows := rows.push (id ++ "\t40\t" ++ decode final)
      let score := weakest final
      if score < margin then margin := score
    let output := directory / s!"{label}.tsv"
    IO.FS.writeFile output (String.intercalate "\n" rows.toList ++ "\n")
    IO.eprintln s!"Wrote {output}"
  IO.FS.writeFile (directory / "weakest-score.txt") s!"{margin}\n"

-- ET-03 and ET-05: the arms share one held matrix, structural strength zero
-- and the one-run readout. Only the gain and the step count differ. Each cue
-- is evolved once and supplies both its symbols and its weakest score.
private def compareGains (resolution : Nat) (words : List String)
    (cues : List (String × String)) (directory : System.FilePath)
    (only : Option String := none) : IO Unit := do
  controls
  let arms := gainArms.filter fun arm => only.all (· == arm.1)
  check (!arms.isEmpty) "expected one of the gain arms"
  let memory := trainHeld words
  check (validMemory memory) "invalid held training memory"
  for (arm, multiple) in arms do
    let steps := resolution * multiple
    writeOneRun (directory / arm / s!"steps-{steps}") memory words cues steps
      (gain := armGain multiple)

-- SH-06: the six named arms, each with its learned gain, its total strength
-- 15ε and its primary steps per time unit. The refined size doubles the steps.
-- Gain times step is then the same in every arm.
private def harmonicArms : List (String × Float × Float × Nat) :=
  [("control", 0.25, 0, 20), ("gain-4", 4, 0, 320), ("gain-4-quarter", 4, 0.25, 320),
   ("gain-4-one", 4, 1, 320), ("gain-16-quarter", 16, 0.25, 1280), ("gain-16-one", 16, 1, 1280)]

#guard harmonicArms.all fun (_, gain, _, steps) => steps.toFloat == 80 * gain

-- One named arm per call, so that arms can run side by side. The held memory,
-- the cue and the readout are those of the one-run control. Each trajectory
-- gives its decoded word and its weakest anchored score.
private def runHarmonicArm (arm : String) (steps : Nat) (words : List String)
    (cues : List (String × String)) (directory : System.FilePath) : IO Unit := do
  controls
  let some (_, gain, strength, primary) := harmonicArms.find? (·.1 == arm)
    | throw (IO.userError s!"unknown arm {arm}")
  check (steps == primary || steps == 2*primary)
    s!"arm {arm} runs at {primary} or {2*primary} steps per time unit"
  let memory := trainHeld words
  check (validMemory memory) "invalid held training memory"
  writeOneRun directory memory words cues steps (gain := gain) (harmonic := strength)

-- WF-01 and WF-08: the three controls and four new arms of the frozen
-- spatial-coupling protocol. Nothing outside this table can be run by name.
private structure SpatialArm where
  lag : Float := structuralLag
  strength : Float := 0
  gain : Float := 0.25

private def spatialArms : List (String × SpatialArm) :=
  [("present", {}),
   ("recovered-lag-one", { strength := 1 }),
   ("recovered-lag-quarter", { strength := 0.25 }),
   ("zero-lag-quarter", { lag := 0, strength := 0.25 }),
   ("zero-lag-one", { lag := 0, strength := 1 }),
   ("zero-lag-quarter-gain-4", { lag := 0, strength := 0.25, gain := 4 }),
   ("zero-lag-one-gain-4", { lag := 0, strength := 1, gain := 4 })]

#guard (spatialArms.map Prod.fst).eraseDups.length == 7

-- The gain and spatial arms name no second-harmonic strength. Their rate is
-- then exactly zero at every gain in the two tables, so the shared runner
-- gives them the velocity of the operator unchanged.
#guard (gainArms.map (armGain ·.2) ++ spatialArms.map (·.2.gain)).all (harmonicRate · 0 == 0)

-- WF-03: gain times step is 0.25 × 0.05 at the primary size and half that at
-- the refined size, so the steps per time unit are 80 and 160 times the gain.
private def spatialResolution (gain : Float) (arg : String) : IO Nat := do
  let some r := arg.toNat? | throw (IO.userError "expected steps per unit")
  let primary := (80*gain).toUInt64.toNat
  unless primary > 0 && primary.toFloat == 80*gain && (r == primary || r == 2*primary) do
    throw (IO.userError s!"use {primary} or {2*primary} steps per time unit at gain {gain}")
  return r

-- One trajectory per cue supplies all sixteen symbols and, for WF-04, the
-- weakest anchored score. Held training uses no dynamics, so the lag, the
-- strength and the gain act on retrieval only.
private def runSpatial (resolution : Nat) (words : List String) (cues : List (String × String))
    (directory : System.FilePath) (strength : Float := 0) (lag : Float := structuralLag)
    (gain : Float := 0.25) : IO Unit := do
  controls
  let memory := trainHeld words
  check (validMemory memory) "invalid held training memory"
  writeOneRun directory memory words cues resolution
    (gain := gain) (strength := strength) (lag := lag)

-- PC-02: the match of one episode with the field, measured at the sixteen bit
-- centers. It is half the squared overlap with the word plus half the squared
-- overlap with its mirror image, divided by 16². `e` holds the prepared phases
-- of the word and `z` the present phases.
private def episodeMatch (e z : Phases) : Float := Id.run do
  let mut wordRe := 0.0
  let mut wordIm := 0.0
  let mut mirrorRe := 0.0
  let mut mirrorIm := 0.0
  for b in [:16] do
    let k := center b
    let ec := e.co[k]!
    let es := e.si[k]!
    let zc := z.co[k]!
    let zs := z.si[k]!
    wordRe := wordRe + (ec*zc + es*zs)
    wordIm := wordIm + (ec*zs - es*zc)
    mirrorRe := mirrorRe + (ec*zc - es*zs)
    mirrorIm := mirrorIm + (ec*zs + es*zc)
  return (wordRe*wordRe + wordIm*wordIm + mirrorRe*mirrorRe + mirrorIm*mirrorIm) / 512

-- The same match from its definition: the stored pair alignment of the episode
-- times the present pair alignment, averaged over the 256 pairs of bit centers.
-- Rounding can leave a tiny negative number where the match is zero.
private def summaryMatch (summary : FloatArray) (z : Phases) : Float := Id.run do
  let mut total := 0.0
  for a in [:16] do
    let k := center a
    for b in [:16] do
      let l := center b
      total := total + summary[k*sites+l]! * (z.co[k]!*z.co[l]! + z.si[k]!*z.si[l]!)
  return if total > 0 then total / 256 else 0

-- PC-01 and PC-03: each weight is the root of the match to the power p - 1,
-- divided by the sum, so the weights add up to one. At power one the loop runs
-- no multiplication and every weight is exactly 1/4. PC-06: if every match is
-- zero, or the state is no longer finite, the weights are equal.
private def weightsOf (power : Nat) (matched : Array Float) : FloatArray := Id.run do
  let mut raw := FloatArray.emptyWithCapacity matched.size
  let mut total := 0.0
  for a in matched do
    let m := Float.sqrt a
    let mut x := 1.0
    for _ in [:power-1] do x := x * m
    raw := raw.push x
    total := total + x
  if total > 0 && total.isFinite then
    return vector matched.size fun k => raw[k]! / total
  return vector matched.size fun _ => 1 / matched.size.toFloat

private def episodeWeights (power : Nat) (episodes : Array Phases) (z : Phases) : FloatArray :=
  weightsOf power (episodes.map (episodeMatch · z))

-- The learned field of the weighted memory, from the four prepared fields and
-- without a matrix. Each episode acts through the overlap of the field with
-- the word and the overlap with its mirror image, both over all sites. The
-- result is the gain times the imaginary part of conjugate(z_i) times the field.
private def competingVelocity (gain : Float) (power : Nat) (episodes : Array Phases)
    (z : Phases) : FloatArray := Id.run do
  let weights := episodeWeights power episodes z
  let mut fieldRe := vector sites fun _ => 0
  let mut fieldIm := vector sites fun _ => 0
  for (e, k) in episodes.zipIdx do
    let mut wordRe := 0.0
    let mut wordIm := 0.0
    let mut mirrorRe := 0.0
    let mut mirrorIm := 0.0
    for j in [:sites] do
      let ec := e.co[j]!
      let es := e.si[j]!
      let zc := z.co[j]!
      let zs := z.si[j]!
      wordRe := wordRe + (ec*zc + es*zs)
      wordIm := wordIm + (ec*zs - es*zc)
      mirrorRe := mirrorRe + (ec*zc - es*zs)
      mirrorIm := mirrorIm + (ec*zs + es*zc)
    let share := weights[k]! / (2 * sites.toFloat)
    for i in [:sites] do
      let ec := e.co[i]!
      let es := e.si[i]!
      fieldRe := fieldRe.set! i (fieldRe[i]! +
        share * (ec*wordRe - es*wordIm + ec*mirrorRe + es*mirrorIm))
      fieldIm := fieldIm.set! i (fieldIm[i]! +
        share * (ec*wordIm + es*wordRe + ec*mirrorIm - es*mirrorRe))
  return vector sites fun i => gain * (z.co[i]! * fieldIm[i]! - z.si[i]! * fieldRe[i]!)

-- PC-06: the separately written velocity. It takes the weights from the
-- definition of the match, forms the weighted matrix entry by entry and
-- applies the dense 1/N mean of ADR-128.
private def weightedMemory (weights : FloatArray) (summaries : Array FloatArray) : FloatArray :=
  vector (sites*sites) fun k => Id.run do
    let mut m := 0.0
    for (summary, e) in summaries.zipIdx do m := m + weights[e]! * summary[k]!
    return m

private def matrixWeights (power : Nat) (summaries : Array FloatArray) (z : Phases) : FloatArray :=
  weightsOf power (summaries.map (summaryMatch · z))

private def matrixVelocity (gain : Float) (power : Nat) (summaries : Array FloatArray)
    (z : Phases) : FloatArray := Id.run do
  let memory := weightedMemory (matrixWeights power summaries z) summaries
  let mut speeds := FloatArray.emptyWithCapacity sites
  for i in [:sites] do
    let mut re := 0.0
    let mut im := 0.0
    for j in [:sites] do
      let l := gain * memory[i*sites+j]! / sites.toFloat
      re := re + l * z.co[j]!
      im := im + l * z.si[j]!
    speeds := speeds.push (z.co[i]! * im - z.si[i]! * re)
  return speeds

-- The explicit midpoint step of `step`, for a velocity given as a function.
private def stepWith (speed : Phases → FloatArray) (a : FloatArray) (dt : Float) : FloatArray :=
  advance a (speed (phases (advance a (speed (phases a)) (dt/2)))) dt

private def episodeFields (words : List String) : Array Phases :=
  (words.map fun w => phases (prepare w)).toArray

-- One held summary per word: the equal-weight mean of a single episode.
private def episodeSummaries (words : List String) : Array FloatArray :=
  (words.map fun w => heldMean [(w, 1)]).toArray

-- PC-08: the six new arms and the three power-one replays of PS-06, each with
-- its power, its learned gain and its primary steps per time unit. Nothing
-- outside this table can be run by name.
private def competingArms : List (String × Nat × Float × Nat) :=
  [("power-2-gain-1", 2, 1, 80), ("power-3-gain-1", 3, 1, 80), ("power-5-gain-1", 5, 1, 80),
   ("power-2-gain-4", 2, 4, 320), ("power-3-gain-4", 3, 4, 320), ("power-5-gain-4", 5, 4, 320),
   ("power-1-gain-quarter", 1, 0.25, 20), ("power-1-gain-1", 1, 1, 80),
   ("power-1-gain-4", 1, 4, 320)]

#guard (competingArms.map (·.1)).eraseDups.length == 9
#guard competingArms.all fun (_, _, gain, steps) => steps.toFloat == 80 * gain
#guard (competingArms.filter fun (_, power, _, _) => power != 1).length == 6
#guard (weightsOf 1 #[0.3, 0, 1, 0.01]).toList == [0.25, 0.25, 0.25, 0.25]
#guard (weightsOf 3 #[0, 0, 0, 0]).toList == [0.25, 0.25, 0.25, 0.25]
#guard (weightsOf 3 #[1, 1, 0, 0]).toList == [0.5, 0.5, 0, 0]
#guard (weightsOf 2 #[1, 0.25, 0.25, 0.0625]).toList == [1/2.25, 0.5/2.25, 0.5/2.25, 0.25/2.25]
#guard (weightsOf 3 #[1, 0.25, 0.25, 0.0625]).toList == [0.64, 0.16, 0.16, 0.04]
#guard (weightsOf 5 #[1, 0, 0.25, 0.25]).toList == [1/1.125, 0, 0.0625/1.125, 0.0625/1.125]

private def formatWeights (w : FloatArray) : String :=
  String.intercalate "\t" (w.toList.map toString)

-- One trajectory per cue supplies the sixteen symbols at t = 40, the decoded
-- word at t = 30, the weights at release and at t = 40, and the weakest
-- anchored score. PC-07: the diagnostics hold decoded words and weights only.
private def writeCompetingRun (directory : System.FilePath) (speed : Phases → FloatArray)
    (weights : Phases → FloatArray) (words : List String) (cues : List (String × String))
    (resolution : Nat) : IO Unit := do
  IO.FS.createDirAll directory
  let dt := 1 / resolution.toFloat
  let mut margin := 1.0
  for (label, roster) in [("direct", cues), ("direct-clean", cleanProbes words)] do
    let mut rows := #[]
    let mut notes := #[]
    for (id, symbols) in roster do
      let mut a := prepare symbols
      let released := weights (phases a)
      let mut early := ""
      for n in [:40*resolution] do
        if n == 30*resolution then early := decode a
        a := stepWith speed a dt
      rows := rows.push (id ++ "\t40\t" ++ decode a)
      notes := notes.push (String.intercalate "\t"
        [id, early, decode a, formatWeights released, formatWeights (weights (phases a))])
      let score := weakest a
      if score < margin then margin := score
    IO.FS.writeFile (directory / s!"{label}.tsv") (String.intercalate "\n" rows.toList ++ "\n")
    IO.FS.writeFile (directory / s!"{label}-diagnostics.tsv")
      (String.intercalate "\n" notes.toList ++ "\n")
    IO.eprintln s!"Wrote {directory / s!"{label}.tsv"}"
  IO.FS.writeFile (directory / "weakest-score.txt") s!"{margin}\n"

-- The controls of the frozen protocol for the competing memory. They run with
-- `--check` and before every arm.
private def competingControls : IO Unit := do
  let library := ["0011010011110001", "1100101100001110", "0001101010100001", "0101000001110001"]
  let episodes := episodeFields library
  let summaries := episodeSummaries library
  let present := trainHeld library
  check (summaries.all validMemory && validMemory present) "held episode summaries"
  let mixed := prepare "?01101001111000?"
  let rough := vector sites fun i => mixed[i]! + 0.2 * Float.sin (1 + 3 * i.toFloat)
  let flat := vector sites fun _ => 0
  let fields := [mixed, rough, flat, prepare library[2]!]
  let close (a b : FloatArray) (tolerance : Float := 1e-12) : Bool :=
    a.size == b.size && (List.range a.size).all fun k => Float.abs (a[k]! - b[k]!) < tolerance
  let background := (List.range sites).filter fun j => (prepare "1111111111111111")[j]! == 0
  check (background.length == 80) "eighty background sites"

  -- PC-01 and PC-03: the weights add up to one and lie between zero and one.
  -- At power one they are exactly 1/4. The two ways of taking the match agree.
  for a in fields do
    let z := phases a
    for power in [1, 2, 3, 5] do
      let w := episodeWeights power episodes z
      check (Float.abs (w.foldl (· + ·) 0 - 1) < 1e-12 &&
        (List.range 4).all fun k => w[k]! >= 0 && w[k]! <= 1) s!"weights at power {power}"
      check (close w (matrixWeights power summaries z)) s!"two forms of the match at power {power}"
      -- PC-02: the weighted matrix is a valid memory, and every value stored
      -- with a background site is the present value.
      let memory := weightedMemory w summaries
      check (validMemory memory && background.all fun j => (List.range sites).all fun i =>
        Float.abs (memory[i*sites+j]! - present[i*sites+j]!) < 1e-12 &&
        Float.abs (memory[j*sites+i]! - present[j*sites+i]!) < 1e-12)
        s!"weighted memory at power {power}"
      -- The velocity from the four prepared fields equals the velocity from the
      -- explicit matrix.
      for gain in ([0.25, 1.0, 4.0] : List Float) do
        check (close (competingVelocity gain power episodes z) (matrixVelocity gain power summaries z))
          s!"two forms of the velocity at power {power} and gain {gain}"
    check ((episodeWeights 1 episodes z).toList == [0.25, 0.25, 0.25, 0.25] &&
      (matrixWeights 1 summaries z).toList == [0.25, 0.25, 0.25, 0.25]) "power one weights"
    -- PC-01: at power one both forms equal the present control velocity.
    for gain in ([0.25, 1.0, 4.0] : List Float) do
      let control := velocity (coupling structuralWeights (some present) gain 0) z
      check (close (competingVelocity gain 1 episodes z) control &&
        close (matrixVelocity gain 1 summaries z) control)
        s!"power one is the present memory at gain {gain}"
  check ((velocity (coupling structuralWeights (some present) 0.25 0) (phases rough)).foldl
    (fun moving x => moving || Float.abs x > 1e-3) false) "moving control field"

  -- A prepared clean word has match one with its own episode and with the
  -- episode of its mirror image. Its match with another word is the square of
  -- agreements minus disagreements over sixteen.
  let agreement (a b : String) : Float :=
    let differing := ((a.toList.zip b.toList).countP fun (x, y) => x != y).toFloat
    ((16 - 2 * differing) / 16) ^ 2
  for (word, k) in library.zipIdx do
    let z := phases (prepare word)
    for (other, e) in library.zipIdx do
      check (Float.abs (episodeMatch episodes[e]! z - agreement word other) < 1e-12)
        s!"match of word {k+1} with episode {e+1}"
  check (agreement library[0]! library[1]! == 1 && agreement library[0]! library[2]! == 0.0625)
    "known agreements"
  -- A cue with two flips and nothing omitted has ten more agreements than
  -- disagreements with its word among sixteen positions, so the match is (12/16)².
  let flipped := phases (prepare "1111010011110001")
  check (Float.abs (episodeMatch episodes[0]! flipped - 0.5625) < 1e-12 &&
    Float.abs (episodeMatch episodes[1]! flipped - 0.5625) < 1e-12) "match of a flipped cue"
  -- PC-04: the two episodes of the complementary pair always tie.
  for a in fields do
    let w := episodeWeights 3 episodes (phases a)
    check (w[0]! == w[1]!) "the complementary pair ties"
  -- PC-05: a common turn of the sixteen centers changes no match.
  let turned := (List.range 16).foldl (fun a b => a.set! (center b) (a[center b]! + 0.7)) rough
  check ((List.range 4).all fun e =>
    Float.abs (episodeMatch episodes[e]! (phases turned) - episodeMatch episodes[e]! (phases rough)) < 1e-12)
    "a common turn of the centers"
  -- Known weights. The clean third word differs from each other word in six
  -- positions, so its matches are 1/16, 1/16, 1 and 1/16. The weights are then
  -- 1, 1, 4 and 1 over 7 at power 2, and 1, 1, 16 and 1 over 19 at power 3.
  let third := phases (prepare library[2]!)
  check (agreement library[2]! library[3]! == 0.0625) "agreement of words three and four"
  check (close (episodeWeights 2 episodes third) (vector 4 fun k => #[1/7, 1/7, 4/7, 1/7][k]!) &&
    close (episodeWeights 3 episodes third)
      (vector 4 fun k => #[1/19, 1/19, 16/19, 1/19][k]!)) "weights of a clean word"
  -- The flipped cue above has matches 9/16, 9/16, 0 and 1/4. Their roots are
  -- 3/4, 3/4, 0 and 1/2, which give 3, 3, 0 and 2 over 8 at power 2 and 81, 81,
  -- 0 and 16 over 178 at power 5. A word with no match has no weight.
  check (Float.abs (episodeMatch episodes[2]! flipped) < 1e-12 &&
    Float.abs (episodeMatch episodes[3]! flipped - 0.25) < 1e-12) "other matches of a flipped cue"
  check (close (episodeWeights 2 episodes flipped) (vector 4 fun k => #[0.375, 0.375, 0, 0.25][k]!) &&
    close (episodeWeights 5 episodes flipped)
      (vector 4 fun k => #[81/178, 81/178, 0, 16/178][k]!)) "weights of a flipped cue"

  -- PC-06: the gain multiplies the whole velocity. One step at gain 4 and step
  -- 1/320 lands where one step at gain 1/4 and step 1/20 lands, at power 3.
  let slow := stepWith (competingVelocity 0.25 3 episodes) rough 0.05
  let fast := stepWith (competingVelocity 4 3 episodes) rough (0.05/16)
  check (close slow fast && (List.range 16).all fun b =>
    Float.abs (slow[center b]! - rough[center b]!) > 1e-6) "gain as a clock at power 3"
  -- The midpoint step for a velocity function is the step of the earlier modes.
  let op := coupling structuralWeights (some present) 0.25 0
  check (stepWith (velocity op) rough 0.05 == (step op rough 0.05).1) "one midpoint step"

-- One named arm per call. The step count must be the arm's primary count or
-- twice it. With `explicit` the run uses the separately written velocity.
private def runCompetingArm (arm : String) (steps : Nat) (words : List String)
    (cues : List (String × String)) (directory : System.FilePath) (explicit : Bool) : IO Unit := do
  controls
  competingControls
  let some (_, power, gain, primary) := competingArms.find? (·.1 == arm)
    | throw (IO.userError s!"unknown arm {arm}")
  check (steps == primary || steps == 2*primary)
    s!"arm {arm} runs at {primary} or {2*primary} steps per time unit"
  let summaries := episodeSummaries words
  check (summaries.all validMemory) "invalid held episode summary"
  if explicit then
    writeCompetingRun directory (matrixVelocity gain power summaries)
      (matrixWeights power summaries) words cues steps
  else
    let episodes := episodeFields words
    writeCompetingRun directory (competingVelocity gain power episodes)
      (episodeWeights power episodes) words cues steps

private def resolution (arg : String) : IO Nat := do
  let some r := arg.toNat? | throw (IO.userError "expected steps per unit")
  unless r == 20 || r == 40 do throw (IO.userError "use 20 or 40 steps per time unit")
  return r

end FirstRecall

def main (args : List String) : IO UInt32 := do
  match args with
  | ["--check"] =>
    FirstRecall.controls
    FirstRecall.competingControls
  | ["--visible-lookup", library, cues] =>
    let words ← FirstRecall.readWords library
    for (id, cue) in ← FirstRecall.readCues cues do
      IO.println (id ++ "\t" ++ (FirstRecall.nearest words cue).getD "????????????????")
  | ["--clean", steps, library, output] =>
    let words ← FirstRecall.readWords library
    FirstRecall.run (← FirstRecall.resolution steps) words (FirstRecall.cleanProbes words) output
  | ["--held", steps, words, cues, output] =>
    FirstRecall.runHeld (← FirstRecall.resolution steps) (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output
  | ["--compare-structure", steps, words, cues, output] =>
    FirstRecall.compareRetrieval (← FirstRecall.resolution steps) (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output
  | ["--held-strengths", steps, words, cues, output] =>
    FirstRecall.compareHeldStrengths (← FirstRecall.resolution steps) (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output
  | ["--compare-context", steps, words, cues, output] =>
    FirstRecall.compareContext (← FirstRecall.resolution steps) (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output
  | ["--balanced-context", steps, words, cues, output] =>
    FirstRecall.compareContext (← FirstRecall.resolution steps) (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output true
  | ["--compare-alphabets", steps, words, cues, output] =>
    FirstRecall.compareAlphabets (← FirstRecall.resolution steps) (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output
  | ["--compare-gains", steps, words, cues, output] =>
    FirstRecall.compareGains (← FirstRecall.resolution steps) (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output
  | ["--compare-gains", steps, words, cues, output, arm] =>
    FirstRecall.compareGains (← FirstRecall.resolution steps) (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output (some arm)
  | ["--second-harmonic", arm, steps, words, cues, output] =>
    let some count := steps.toNat? | throw (IO.userError "expected steps per unit")
    FirstRecall.runHarmonicArm arm count (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output
  | ["--spatial-coupling", name, steps, words, cues, output] =>
    let some arm := FirstRecall.spatialArms.lookup name
      | throw (IO.userError s!"unknown arm '{name}'")
    FirstRecall.runSpatial (← FirstRecall.spatialResolution arm.gain steps)
      (← FirstRecall.readWords words) (← FirstRecall.readCues cues) output
      arm.strength arm.lag arm.gain
  | ["--competing-patterns", arm, steps, words, cues, output] =>
    let some count := steps.toNat? | throw (IO.userError "expected steps per unit")
    FirstRecall.runCompetingArm arm count (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output false
  | ["--competing-patterns-matrix", arm, steps, words, cues, output] =>
    let some count := steps.toNat? | throw (IO.userError "expected steps per unit")
    FirstRecall.runCompetingArm arm count (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output true
  | [steps, words, cues, output] =>
    FirstRecall.run (← FirstRecall.resolution steps) (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output
  | _ =>
    IO.eprintln "Usage: first-recall --check | (20|40) WORDS VISIBLE_CUES OUTPUT_DIRECTORY"
    IO.eprintln "       first-recall --held (20|40) WORDS VISIBLE_CUES OUTPUT_DIRECTORY"
    IO.eprintln "       first-recall --compare-structure (20|40) WORDS VISIBLE_CUES OUTPUT_DIRECTORY"
    IO.eprintln "       first-recall --held-strengths (20|40) WORDS VISIBLE_CUES OUTPUT_DIRECTORY"
    IO.eprintln "       first-recall (--compare-context|--balanced-context) (20|40) WORDS VISIBLE_CUES OUTPUT_DIRECTORY"
    IO.eprintln "       first-recall --compare-alphabets (20|40) WORDS VISIBLE_CUES OUTPUT_DIRECTORY"
    IO.eprintln "       first-recall --compare-gains (20|40) WORDS VISIBLE_CUES OUTPUT_DIRECTORY [ARM]"
    IO.eprintln "       first-recall --second-harmonic ARM STEPS WORDS VISIBLE_CUES OUTPUT_DIRECTORY"
    IO.eprintln "       first-recall --spatial-coupling ARM STEPS WORDS VISIBLE_CUES OUTPUT_DIRECTORY"
    IO.eprintln "       first-recall (--competing-patterns|--competing-patterns-matrix) ARM STEPS WORDS VISIBLE_CUES OUTPUT_DIRECTORY"
    IO.eprintln "       first-recall --clean (20|40) WORDS OUTPUT_DIRECTORY | --visible-lookup WORDS VISIBLE_CUES"
    return 2
  return 0
