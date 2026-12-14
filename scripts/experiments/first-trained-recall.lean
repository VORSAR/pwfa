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
The [decorrelating-memory experiment](../../docs/experiments/one-run-recall-with-a-decorrelating-memory.md)
changes only how the memory is formed from the four prepared words.
The [competing-patterns experiment](../../docs/experiments/one-run-recall-with-competing-patterns.md)
keeps the four held episode summaries apart and weights them by their match with the field.
The [error-driven experiment](../../docs/experiments/one-run-recall-with-error-driven-learning.md)
gives every site one learning weight per word and leaves retrieval as it is.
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

-- DM-01: a prepared word has a cosine field and a sine field. The cosine field
-- is common to all fully presented words, and the sine field carries the word.
private def cosineField (word : String) : FloatArray := (phases (prepare word)).co
private def sineField (word : String) : FloatArray := (phases (prepare word)).si

private def dot (u v : FloatArray) : Float := Id.run do
  let mut total := 0.0
  for i in [:sites] do total := total + u[i]! * v[i]!
  return total

private def applyMemory (m v : FloatArray) : FloatArray :=
  vector sites fun i => Id.run do
    let mut total := 0.0
    for j in [:sites] do total := total + m[i*sites+j]! * v[j]!
    return total

private def emptyMemory : FloatArray := vector (sites*sites) fun _ => 0

-- DM-07: every memory of the experiment is a weighted sum of outer products
-- of pattern fields, formed here.
private def addOuter (m : FloatArray) (weight : Float) (v : FloatArray) : FloatArray :=
  vector (sites*sites) fun k => m[k]! + weight * v[k / sites]! * v[k % sites]!

private def assemble (terms : List (Float × FloatArray)) : FloatArray :=
  terms.foldl (fun m (weight, v) => addOuter m weight v) emptyMemory

private def traceOf (m : FloatArray) : Float := Id.run do
  let mut total := 0.0
  for i in [:sites] do total := total + m[i*sites+i]!
  return total

private def scaleMemory (c : Float) (m : FloatArray) : FloatArray :=
  vector m.size fun k => c * m[k]!

private def addMemory (m n : FloatArray) : FloatArray :=
  vector m.size fun k => m[k]! + n[k]!

private def farthest (m n : FloatArray) : Float := Id.run do
  let mut gap := 0.0
  for k in [:m.size] do
    let d := Float.abs (m[k]! - n[k]!)
    if !(d <= gap) then gap := d
  return gap

private def frobenius (m : FloatArray) : Float :=
  Float.sqrt (m.foldl (fun total x => total + x*x) 0)

-- The factor by which a memory returns a pattern: v·Mv / v·v.
private def returnFactor (m v : FloatArray) : Float := dot v (applyMemory m v) / dot v v

-- DM-05 and DM-06: the sequential rule. For each field, form the part the
-- memory does not yet return. Learn it as an outer product with itself over
-- its squared length. A part below the lower threshold teaches nothing, which
-- covers a repeated cosine field and a mirror image. A part between the two
-- thresholds means nearly dependent patterns, and the rule is then undefined.
private def learnAll (fields : List FloatArray) : Except String (FloatArray × List FloatArray) := do
  let mut memory := emptyMemory
  let mut kept := #[]
  for v in fields do
    let returned := applyMemory memory v
    let rest := vector sites fun i => v[i]! - returned[i]!
    let size := dot rest rest
    let whole := dot v v
    if size > 1e-6 * whole then
      memory := addOuter memory (1 / size) rest
      kept := kept.push v
    else if size > 1e-20 * whole then
      throw "the stored patterns are nearly dependent, so the rule is undefined for this library"
  return (memory, kept.toList)

-- Gauss-Jordan inverse with row pivoting, for the small overlap matrix only.
private def invert (g : Array (Array Float)) : Option (Array (Array Float)) := Id.run do
  let r := g.size
  let mut a := (Array.range r).map fun i => (Array.range (2*r)).map fun j =>
    if j < r then g[i]![j]! else if j - r == i then 1.0 else 0.0
  for col in [:r] do
    let mut best := col
    for row in [col+1:r] do
      if Float.abs a[row]![col]! > Float.abs a[best]![col]! then best := row
    if !(Float.abs a[best]![col]! > 1e-12) then return none
    let upper := a[col]!
    a := (a.set! col a[best]!).set! best upper
    let pivot := a[col]![col]!
    let pivotRow := a[col]!.map (· / pivot)
    a := a.set! col pivotRow
    for row in [:r] do
      if row != col then
        let current := a[row]!
        let factor := current[col]!
        a := a.set! row ((Array.range (2*r)).map fun j => current[j]! - factor * pivotRow[j]!)
  return some (a.map fun row => row.extract r (2*r))

#guard (invert #[#[2, 1], #[1, 3]]).map (·.map (·.map fun x => (x*5).round)) ==
  some #[#[3, -1], #[-1, 2]]
#guard (invert #[#[1, 2], #[2, 4]]).isNone

-- The closed form V (VᵀV)⁻¹ Vᵀ over the kept patterns, used only to check
-- the sequential result.
private def closedForm (kept : List FloatArray) : Option FloatArray :=
  let v := kept.toArray
  match invert (v.map fun x => v.map fun y => dot x y) with
  | none => none
  | some inverse => some <| Id.run do
    let mut m := emptyMemory
    for k in [:v.size] do
      for l in [:v.size] do
        let weight := inverse[k]![l]!
        let left := v[k]!
        let right := v[l]!
        m := vector (sites*sites) fun q => m[q]! + weight * left[q / sites]! * right[q % sites]!
    return m

-- The parts from which the named memories are put together. `present` is the
-- pattern sum at the episode weights, `common` its cosine part, `wordTrace`
-- the trace of its sine part, `wordSpan` the projection onto the word patterns
-- and `wholeSpan` the projection onto the common and word patterns together.
private structure Stored where
  cosines : List FloatArray
  sines : List FloatArray
  present : FloatArray
  common : FloatArray
  wordTrace : Float
  wordSpan : FloatArray
  wordKept : List FloatArray
  wholeSpan : FloatArray
  wholeKept : List FloatArray

private def stored (words : List String) : Except String Stored := do
  let weight := 1 / words.length.toFloat
  let cosines := words.map cosineField
  let sines := words.map sineField
  let (wordSpan, wordKept) ← learnAll sines
  let (wholeSpan, wholeKept) ← learnAll ((cosines.zip sines).flatMap fun (a, b) => [a, b])
  return {
    cosines, sines
    present := assemble ((cosines.zip sines).flatMap fun (a, b) => [(weight, a), (weight, b)])
    common := assemble (cosines.map fun a => (weight, a))
    wordTrace := traceOf (assemble (sines.map fun b => (weight, b)))
    wordSpan, wordKept, wholeSpan, wholeKept }

private inductive Rule where
  | held | patterns | words | field | fieldLight
  deriving BEq

private def wordStrength (s : Stored) : Float := s.wordTrace / s.wordKept.length.toFloat
private def fieldStrength (s : Stored) : Float := traceOf s.present / s.wholeKept.length.toFloat

-- The frozen definitions. `patterns` is the setting that gives back the
-- present design. `held` is the existing memory and never passes through here.
private def memoryFor (s : Stored) : Rule → FloatArray
  | .words => addMemory s.common (scaleMemory (wordStrength s) s.wordSpan)
  | .field => scaleMemory (fieldStrength s) s.wholeSpan
  | .fieldLight => scaleMemory (wordStrength s) s.wholeSpan
  | _ => s.present

private def opposite (word : String) : String := word.map fun c => if c == '0' then '1' else '0'

-- The largest turning rate of any site when each listed word is presented clean.
private def restRate (memory : FloatArray) (gain : Float) (words : List String) : Float :=
  let op := coupling emptyMemory (some memory) gain 0
  words.foldl (fun worst w =>
    (velocity op (phases (prepare w))).foldl (fun m x =>
      if Float.abs x > m then Float.abs x else m) worst) 0

-- GP-01: the graded-phase comparison, a classical network with one unit phase per
-- site. It starts at the encoded cue. Each update applies the memory to the cosine
-- and sine parts of the field and gives every site the direction of the result, all
-- sites at once. A site whose result is shorter than 1e-12 keeps its phase. The
-- answer is the angle of every site, read out as an oscillator run is read out.
private def iteratePhases (memory : FloatArray) (symbols : String) (updates : Nat) :
    FloatArray := Id.run do
  let mut z := phases (prepare symbols)
  for _ in [:updates] do
    let re := applyMemory memory z.co
    let im := applyMemory memory z.si
    let size := vector sites fun i => Float.sqrt (re[i]!*re[i]! + im[i]!*im[i]!)
    z := ⟨vector sites (fun i => if size[i]! < 1e-12 then z.co[i]! else re[i]! / size[i]!),
      vector sites (fun i => if size[i]! < 1e-12 then z.si[i]! else im[i]! / size[i]!)⟩
  return vector sites fun i => Float.atan2 z.si[i]! z.co[i]!

-- DM-09: the new memories have no unit diagonal, so the existing validity
-- check does not apply to them. They must be finite and symmetric.
private def soundMemory (m : FloatArray) : Bool := Id.run do
  for i in [:sites] do
    for j in [:sites] do
      let v := m[i*sites+j]!
      if !v.isFinite || !(Float.abs (v-m[j*sites+i]!) <= 1e-10) then return false
  return true

private def returnsWith (m : FloatArray) (factor : Float) (v : FloatArray) : Bool :=
  let image := applyMemory m v
  (List.range sites).all fun i => Float.abs (image[i]! - factor * v[i]!) <= 1e-9

-- DM-02, DM-04, DM-05, DM-07 and DM-09, checked on the library in use before
-- any retrieval. The first failure is returned and stops the run.
private def storedFault (words : List String) (s : Stored) : Option String := Id.run do
  let n := sites.toFloat
  let first := s.cosines.head!
  if !(s.cosines.all fun a => (List.range sites).all fun i => Float.abs (a[i]! - first[i]!) <= 1e-12) then
    return some "the cosine field differs between stored words"
  if !(farthest s.present (trainHeld words) <= 1e-12) then
    return some "the pattern sum at the episode weights is not the held memory"
  let rules := [Rule.patterns, .words, .field, .fieldLight]
  if !(rules.all fun rule => soundMemory (memoryFor s rule)) then
    return some "a stored memory is not finite and symmetric"
  let target := traceOf s.present
  if !(Float.abs (target - n) <= 1e-9 * n) then return some "the present trace is not the number of sites"
  if !(Float.abs (traceOf (memoryFor s .words) - target) <= 1e-9 * n) then
    return some "the words memory does not have the present trace"
  if !(Float.abs (traceOf (memoryFor s .field) - target) <= 1e-9 * n) then
    return some "the field memory does not have the present trace"
  if !(Float.abs (traceOf (memoryFor s .fieldLight) - s.wholeKept.length.toFloat * wordStrength s)
      <= 1e-9 * n) then
    return some "the field-light memory does not have its stated trace"
  if !(farthest (memoryFor s .fieldLight)
      (scaleMemory (wordStrength s / fieldStrength s) (memoryFor s .field)) <= 1e-9) then
    return some "field-light is not the field memory times one number"
  -- Every cosine and sine field, mirror images included, is returned.
  if !((s.cosines ++ s.sines).all (returnsWith (memoryFor s .field) (fieldStrength s))) then
    return some "the field memory does not return every stored pattern"
  if !((s.cosines ++ s.sines).all (returnsWith (memoryFor s .fieldLight) (wordStrength s))) then
    return some "the field-light memory does not return every stored pattern"
  if !(s.sines.all (returnsWith s.wordSpan 1)) then
    return some "the word projection does not return every word pattern"
  -- The sequential result is the closed form, in the reverse order as well.
  for (span, kept, fields) in [(s.wordSpan, s.wordKept, s.sines),
      (s.wholeSpan, s.wholeKept, (s.cosines.zip s.sines).flatMap fun (a, b) => [a, b])] do
    let some closed := closedForm kept | return some "the overlap matrix has no inverse"
    if !(farthest span closed <= 1e-9) then
      return some "the sequential result is not the closed form"
    match learnAll fields.reverse with
    | .error e => return some e
    | .ok (reversed, keptReversed) =>
      if !(keptReversed.length == kept.length && farthest span reversed <= 1e-9) then
        return some "the order of the words changes the sequential result"
  -- Clean words and their mirror images are at rest where the definition says so.
  let everyone := words ++ words.map opposite
  if !(restRate (memoryFor s .field) 4 everyone <= 1e-12) then
    return some "a clean word is not at rest under the field memory"
  if !(restRate (memoryFor s .fieldLight) 4 everyone <= 1e-12) then
    return some "a clean word is not at rest under the field-light memory"
  return none

private def scientific (x : Float) : String :=
  if x == 0 then "0" else
    let exponent := Float.floor (Float.log10 (Float.abs x))
    s!"{x / Float.pow 10 exponent}e{exponent.toInt64}"

-- The strength report fixed in the frozen protocol: ranks, traces, Frobenius
-- norms, the factor by which each kept pattern is returned, and the largest
-- turning rate of a clean stored word at unit gain.
private def strengthReport (words : List String) (s : Stored) : String :=
  let held := trainHeld words
  let rows := [("present", held), ("words", memoryFor s .words), ("field", memoryFor s .field),
    ("field-light", memoryFor s .fieldLight)]
  let common := s.cosines.head!
  let factors (m : FloatArray) :=
    String.intercalate " " ((common :: s.wordKept).map fun v => toString (returnFactor m v))
  let bracket := (common :: s.wordKept).all fun v =>
    returnFactor (memoryFor s .field) v < 4 * returnFactor held v
  String.intercalate "\n" <|
    [s!"Rank of the word patterns: {s.wordKept.length}",
     s!"Rank of the common and word patterns: {s.wholeKept.length}",
     s!"Trace of the cosine part: {traceOf s.common}",
     s!"Trace of the sine part: {s.wordTrace}",
     s!"Strength per pattern, field: {fieldStrength s}",
     s!"Strength per pattern, field-light and word part of words: {wordStrength s}",
     s!"field-light as a multiple of field: {wordStrength s / fieldStrength s}",
     s!"Pattern sum at the episode weights, largest entry difference from the held memory: {scientific (farthest s.present held)}"] ++
    rows.map (fun (name, m) =>
      s!"{name}: trace {traceOf m}, Frobenius norm {frobenius m}, return factors (common, then each kept word pattern) {factors m}") ++
    rows.map (fun (name, m) =>
      s!"{name}: largest turning rate at unit gain, clean words {scientific (restRate m 1 words)}, mirror images {scientific (restRate m 1 (words.map opposite))}") ++
    [s!"field returns every kept pattern with a smaller factor than four times the present memory: {bracket}"]

-- The fixed synthetic library of the controls. Its words are all zeros, all
-- ones, and all zeros with the first or the second bit set. Their bit patterns
-- span the first bit, the second bit and the other fourteen bits together.
private def storedSyntheticLibrary : List String :=
  ["0000000000000000", "1111111111111111", "1000000000000000", "0100000000000000"]

private def storedControls : IO Unit := do
  let words := storedSyntheticLibrary
  let s ← IO.ofExcept ((stored words).mapError IO.userError)
  if let some fault := storedFault words s then throw (IO.userError fault)
  unless s.wordKept.length == 3 && s.wholeKept.length == 4 do
    throw (IO.userError "ranks of the synthetic library")
  -- Hand-worked entries of the word projection. With β = 1 + 2 sin²φ for the
  -- shoulder angle φ, a bit of its own gives 1/β at its center and sin φ/β
  -- between center and shoulder. Two of the fourteen shared bits give
  -- 1/(14β) between centers and sin²φ/(14β) between shoulders.
  let sine := Float.sin (pi/2 * bump 0.25)
  let beta := 1 + 2*sine*sine
  let entry (a b : Nat) := s.wordSpan[a*sites+b]!
  let near (x y : Float) := Float.abs (x - y) < 1e-12
  unless near (entry (center 0) (center 0)) (1/beta) &&
      near (entry (center 0) (center 0 + 1)) (sine/beta) &&
      near (entry (center 2) (center 3)) (1/(14*beta)) &&
      near (entry (center 2) (center 2)) (1/(14*beta)) &&
      near (entry (center 5 + 1) (center 9 - 1)) (sine*sine/(14*beta)) &&
      near (entry (center 0) (center 2)) 0 && near (entry (center 0) (center 1)) 0 &&
      near (entry (center 0) 0) 0 do
    throw (IO.userError "hand-worked entries of the word projection")
  unless near (fieldStrength s) 32 && near s.wordTrace (16*beta) do
    throw (IO.userError "strengths of the synthetic library")
  -- DM-01: under the words memory a clean word is turned, at its shoulders.
  unless restRate (memoryFor s .words) 1 words > 1e-3 do
    throw (IO.userError "a clean word should not be at rest under the words memory")
  -- DM-06: a nearly dependent pattern stops the rule, and an exact repeat or a
  -- mirror image teaches nothing.
  let b := sineField "1000000000000000"
  let nearly := vector sites fun i => b[i]! + (if i == center 5 then 1e-6 else 0)
  let mirror := vector sites fun i => -b[i]!
  unless (learnAll [b, nearly]).toOption.isNone &&
      ((learnAll [b, b, mirror]).toOption.map (·.2.length)) == some 1 do
    throw (IO.userError "dependence thresholds of the sequential rule")
  -- GP-03: the graded-phase comparison on the same library. No update leaves the
  -- cue as encoded. A clean word or its mirror image is not moved by any number of
  -- updates. One flipped and one omitted bit among the fourteen shared bits are
  -- restored: forty updates give the word, and four hundred give the clean field
  -- at every site up to one common turn, which the readout ignores.
  let field := memoryFor s .field
  let cue := "0010000000000?00"
  unless decode (iteratePhases field cue 0) == cue do
    throw (IO.userError "no update must leave the cue as encoded")
  for w in words ++ words.map opposite do
    let start := prepare w
    for updates in [1, 40] do
      let moved := iteratePhases field w updates
      unless (List.range sites).all fun i => Float.abs (moved[i]! - start[i]!) < 1e-9 do
        throw (IO.userError "an update must not move a clean word")
  unless decode (iteratePhases field cue 40) == "0000000000000000" do
    throw (IO.userError "forty updates must restore one flip and one omission")
  let settled := iteratePhases field cue 400
  let clean := prepare "0000000000000000"
  unless (List.range sites).all fun i =>
      Float.abs (Float.sin ((settled[i]! - settled[0]!) - (clean[i]! - clean[0]!))) < 1e-6 &&
      Float.cos ((settled[i]! - settled[0]!) - (clean[i]! - clean[0]!)) > 0 do
    throw (IO.userError "four hundred updates must give the clean field up to a common turn")
-- ED-01: a bit position owns the sites its stimulus reaches. No site is reached
-- by two stimuli, and a site that none reaches is background.
private def owner (site : Nat) : Option Nat :=
  (List.range 16).find? fun bit => bump (64 * distanceSq site (center bit)) > 0

private def owners : Array (Option Nat) := (Array.range sites).map owner

private def bitSigns (word : String) : Array Int :=
  word.toList.toArray.map fun c => if c == '1' then 1 else -1

-- The reading of one position for one word, counted in learning steps: the
-- stored agreement with the other fifteen positions times the word's bits.
private def reading (links signs : Array Int) (k : Nat) : Int := Id.run do
  let mut field := 0
  for l in [:16] do
    if l != k then field := field + links[k*16+l]! * signs[l]!
  return signs[k]! * field

-- `counts` holds the learning steps of every word, in file order, and position.
-- `links` holds the agreement between positions in learning steps.
private structure ErrorMemory where
  counts : Array Nat
  links : Array Int
  passes : Nat
  converged : Bool

private def passCap := 100000

-- The frozen training rule. One episode tests all sixteen positions against the
-- memory as it stood before the episode, and every position that is not held
-- takes one learning step. No margin means an open gate and one pass, which is
-- the present design (ED-03). Training ends after a pass without learning.
private def trainErrorDriven (words : List String) (margin : Option Int) (reversed : Bool)
    (cap : Nat := passCap) : ErrorMemory := Id.run do
  let indexed := words.zipIdx
  let order := if reversed then indexed.reverse else indexed
  let mut links := Array.replicate 256 (0 : Int)
  let mut counts := Array.replicate (words.length*16) 0
  let mut passes := 0
  let mut converged := false
  for _ in [:cap] do
    let mut learned := false
    for (word, w) in order do
      let signs := bitSigns word
      let notHeld := (List.range 16).filter fun k => match margin with
        | some m => reading links signs k <= m
        | none => true
      for k in notHeld do
        learned := true
        counts := counts.modify (w*16+k) (· + 1)
        for l in [:16] do
          if l != k then
            let step := signs[k]! * signs[l]!
            links := links.modify (k*16+l) (· + step)
            links := links.modify (l*16+k) (· + step)
    if !learned then
      converged := true
      break
    passes := passes + 1
    if margin.isNone then
      converged := true
      break
  return ⟨counts, links, passes, converged⟩

private def meanCount (counts : Array Nat) : Float :=
  (counts.foldl (· + ·) 0).toFloat / counts.size.toFloat

-- ED-04: counts become weights with a mean of one eighth over the positions and
-- words. A background site keeps one eighth for every word.
private def siteWeight (counts : Array Nat) (mean : Float) (w site : Nat) : Float :=
  match owners[site]! with
  | some k => counts[w*16+k]!.toFloat / (8 * mean)
  | none => 0.125

-- Every link stores each word's signed pair statistic, weighted by the sum of
-- the weights of its two sites. The statistic is formed as in `accumulate`, so
-- equal counts return the held matrix entry for entry.
private def weightedMemory (words : List String) (counts : Array Nat) : FloatArray := Id.run do
  let mean := meanCount counts
  let mut sum := vector (sites*sites) fun _ => 0
  for (word, w) in words.zipIdx do
    let field := phases (prepare word)
    let weights := vector sites (siteWeight counts mean w)
    for i in [:sites] do
      let c := field.co[i]!
      let s := field.si[i]!
      for j in [:sites] do
        let k := i*sites+j
        sum := sum.set! k (sum[k]! + (weights[i]! + weights[j]!) * (c*field.co[j]! + s*field.si[j]!))
  return sum

-- Links between the sixteen bit centers, in the units of the stored memory.
private def agreement (memory : ErrorMemory) (k l : Nat) : Float :=
  Float.ofInt memory.links[k*16+l]! / (8 * meanCount memory.counts)

-- ED-04: root-mean-square strength and largest row sum of the links between the
-- bit centers, each relative to the reference memory.
private def strengthRatios (memory reference : ErrorMemory) : Float × Float := Id.run do
  let mut squares := 0.0
  let mut referenceSquares := 0.0
  let mut row := 0.0
  let mut referenceRow := 0.0
  for k in [:16] do
    let mut sum := 0.0
    let mut referenceSum := 0.0
    for l in [:16] do
      if l != k then
        let a := agreement memory k l
        let b := agreement reference k l
        squares := squares + a*a
        referenceSquares := referenceSquares + b*b
        sum := sum + Float.abs a
        referenceSum := referenceSum + Float.abs b
    if sum > row then row := sum
    if referenceSum > referenceRow then referenceRow := referenceSum
  return (Float.sqrt (squares / referenceSquares), row / referenceRow)

-- Total weight of each position over the four words, relative to the present
-- memory, where it is one.
private def positionWeights (memory : ErrorMemory) : List Float :=
  let words := memory.counts.size / 16
  (List.range 16).map fun k =>
    ((List.range words).foldl (fun t w => t + memory.counts[w*16+k]!) 0).toFloat /
      (words.toFloat * meanCount memory.counts)

-- The depth of a word is the sum of its sixteen readings.
private def depths (words : List String) (memory : ErrorMemory) : List Int :=
  words.map fun word =>
    (List.range 16).foldl (fun t k => t + reading memory.links (bitSigns word) k) 0

private def smallestReading (word : String) (memory : ErrorMemory) : Int :=
  ((List.range 16).map (reading memory.links (bitSigns word))).foldl min
    (reading memory.links (bitSigns word) 0)

-- Root of the summed squared link differences over the root of the summed
-- squared reference links, off the diagonal.
private def distance (matrix reference : FloatArray) : Float := Id.run do
  let mut differences := 0.0
  let mut squares := 0.0
  for i in [:sites] do
    for j in [:sites] do
      if i != j then
        let d := matrix[i*sites+j]! - reference[i*sites+j]!
        differences := differences + d*d
        squares := squares + reference[i*sites+j]! * reference[i*sites+j]!
  return Float.sqrt (differences / squares)

-- Static reading on the sixteen positions: asynchronous sign updates in index
-- order until a full sweep changes nothing. A zero field leaves a position as
-- it is, and an omitted position starts at zero.
private def settleStatic (links : Array Int) (cue : String) : String := Id.run do
  let mut x : Array Int := cue.toList.toArray.map fun c =>
    if c == '1' then 1 else if c == '0' then -1 else 0
  for _ in [:60] do
    let mut changed := false
    for j in [:16] do
      let mut field : Int := 0
      for a in [:16] do
        if a != j then field := field + links[j*16+a]! * x[a]!
      let next := if field > 0 then 1 else if field < 0 then -1 else x[j]!
      if next != x[j]! then
        x := x.set! j next
        changed := true
    if !changed then break
  return String.ofList (x.toList.map fun v => if v > 0 then '1' else if v < 0 then '0' else '?')

private def corruptWord (word : String) (m1 m2 f1 f2 : Nat) : String :=
  String.ofList (word.toList.zipIdx.map fun (c, i) =>
    if i == m1 || i == m2 then '?'
    else if i == f1 || i == f2 then (if c == '1' then '0' else '1') else c)

-- Every target, unordered pair of omissions and unordered pair of flips outside
-- the omissions, each counted once: 10,920 cues per word.
private def staticRate (words : List String) (links : Array Int) : List Nat := Id.run do
  let mut hits := #[]
  for word in words do
    let mut exact := 0
    for m1 in [:16] do
      for m2 in [m1+1:16] do
        for f1 in [:16] do
          for f2 in [f1+1:16] do
            if f1 == m1 || f1 == m2 || f2 == m1 || f2 == m2 then continue
            if settleStatic links (corruptWord word m1 m2 f1 f2) == word then exact := exact + 1
    hits := hits.push exact
  return hits.toList

-- ED-07: the synthetic word sets of the check made before the freeze. A fixed
-- generator gives a word, its mirror image and two more distinct words.
private def nextState (x : Nat) : Nat :=
  (x * 6364136223846793005 + 1442695040888963407) % 2^64

private def syntheticWord (x : Nat) : String :=
  String.ofList ((List.range 16).map fun i => if (x >>> (40+i)) % 2 == 1 then '1' else '0')

private def syntheticLibrary (seed : Nat) : List String := Id.run do
  let mut x := nextState (nextState seed)
  let first := syntheticWord x
  let mut words := [first, first.map fun c => if c == '0' then '1' else '0']
  for _ in [:1000] do
    if words.length == 4 then break
    x := nextState x
    let candidate := syntheticWord x
    if !words.contains candidate then words := words ++ [candidate]
  return words

-- ED-03 to ED-05: stop before any trajectory if the finished matrix is not the
-- memory that was trained. The reading at every bit center is recomputed from
-- the 128-site matrix and compared with the whole number the gate used.
private def checkErrorMemory (words : List String) (margin : Option Int) (memory : ErrorMemory)
    (matrix : FloatArray) : IO Unit := do
  let owned (k : Nat) := (List.range sites).filter fun i => owners[i]! == some k
  check ((List.range 16).all fun k => (owned k).length == 3 && owners[center k]! == some k)
    "every position owns its center and two shoulder sites"
  check ((List.range sites).countP (owners[·]!.isNone) == 80) "eighty background sites"
  check ((List.range sites).all fun i =>
      ((List.range 16).countP fun bit => bump (64 * distanceSq i (center bit)) > 0) <= 1)
    "no site is reached by two stimuli"
  let mean := meanCount memory.counts
  check (mean > 0) "no learning step was taken"
  let total := (List.range memory.counts.size).foldl
    (fun t p => t + memory.counts[p]!.toFloat / (8 * mean)) 0
  check (Float.abs (total - 8) < 1e-12) "total learning weight must equal the present one"
  let signs := words.map bitSigns
  check ((List.range 16).all fun k => (List.range 16).all fun l =>
      k == l && memory.links[k*16+l]! == 0 ||
      k != l && memory.links[k*16+l]! == (signs.zipIdx.foldl (fun t (s, w) =>
        t + ((memory.counts[w*16+k]! + memory.counts[w*16+l]! : Nat) : Int) * (s[k]! * s[l]!)) (0 : Int)))
    "links must be the counted agreements"
  check (matrix.foldl (fun ok v => ok && v.isFinite) true) "memory must be finite"
  check ((List.range sites).all fun i => (List.range sites).all fun j =>
      Float.abs (matrix[i*sites+j]! - matrix[j*sites+i]!) < 1e-12 &&
      (owners[i]!.isSome || owners[j]!.isSome || Float.abs (matrix[i*sites+j]! - 1) < 1e-12))
    "memory must be symmetric with unit links between background sites"
  check ((List.range 16).all fun k => (List.range 16).all fun l =>
      k == l || Float.abs (matrix[center k * sites + center l]! - agreement memory k l) < 1e-12)
    "links between bit centers must be the scaled counted agreements"
  for (word, s) in words.zip signs do
    let angle := prepare word
    let factor (l : Nat) := (owned l).foldl (fun t j => t + Float.sin angle[j]! * Float.sin angle[j]!) 0
    check ((List.range 16).all fun l => Float.abs (factor l - factor 0) < 1e-12 && factor l > 1)
      "every position must enter the reading with the same factor"
    for k in [:16] do
      let fromGrid := (List.range sites).foldl (fun t j =>
        if owners[j]! == some k then t
        else t + matrix[center k * sites + j]! * Float.sin (angle[j]! - angle[0]!)) 0
      let counted := reading memory.links s k
      let expected := factor 0 * Float.ofInt counted / (8 * mean)
      check (Float.abs (Float.ofInt s[k]! * fromGrid - expected) < 1e-9 * (1 + Float.abs expected))
        s!"reading at position {k+1} of {word} differs between the matrix and the gate"
      if let some m := margin then
        check (!memory.converged || counted > m) s!"position {k+1} of {word} is not held"

-- The synchronized trajectory and isolated positive pair torque catch sign,
-- area, phase lag, and angular-update errors before running a whole library.
private def controls : IO Unit := do
  storedControls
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

  -- ED-03: an open gate and one pass give every position one learning step for
  -- every word. The weighted builder then returns the held matrix entry for
  -- entry, and the training order cannot matter.
  let synthetic := syntheticLibrary 1
  for library in [["0000000000000000", "0010000000000000", "1100000000000000",
                   "0100000000000000"], synthetic] do
    let present := trainErrorDriven library none false
    let matrix := weightedMemory library present.counts
    check (present.counts.all (· == 1) && present.passes == 1 && present.converged)
      "an open gate takes one learning step everywhere"
    check (matrix == trainHeld library && validMemory matrix)
      "an open gate must return the held matrix"
    let backwards := trainErrorDriven library none true
    check (backwards.counts == present.counts && backwards.links == present.links)
      "order cannot matter under equal weights"
    checkErrorMemory library none present matrix

  -- ED-05 and ED-09 on a synthetic word set: training ends in both orders, the
  -- finished matrix carries the readings the gate used, every stored word is at
  -- rest in the static reading, and the order changes what was learned.
  check (synthetic.length == 4 && synthetic.eraseDups.length == 4 &&
    synthetic[1]! == synthetic[0]!.map fun c => if c == '0' then '1' else '0')
    "synthetic word set"
  for margin in ([8, 64] : List Int) do
    for reversed in [false, true] do
      let memory := trainErrorDriven synthetic (some margin) reversed
      check memory.converged s!"training at margin {margin} must end"
      checkErrorMemory synthetic (some margin) memory (weightedMemory synthetic memory.counts)
      check (synthetic.all fun w => settleStatic memory.links w == w)
        "a held word is at rest in the static reading"
  check ((trainErrorDriven synthetic (some 8) false).counts !=
    (trainErrorDriven synthetic (some 8) true).counts)
    "training order changes the error-driven memory"
  -- ED-06: on an empty memory one episode teaches all sixteen positions together
  -- and gives each of them thirty. A single word is then held, and its static
  -- reading restores a flipped bit. An empty memory leaves every symbol as it is.
  let single := trainErrorDriven [synthetic[0]!] (some 8) false
  check (single.passes == 1 && single.converged && (List.range 16).all fun k =>
      single.counts[k]! == 1 && reading single.links (bitSigns synthetic[0]!) k == 30)
    "the first episode gives every position thirty"
  let flipped := String.ofList (synthetic[0]!.toList.set 3
    (if synthetic[0]!.toList[3]! == '1' then '0' else '1'))
  check (settleStatic single.links flipped == synthetic[0]! &&
    settleStatic (Array.replicate 256 0) "?000000000000000" == "?000000000000000")
    "static reading"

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

-- DM-07 and DM-11: the three controls, the present-design setting at the
-- control gains and the six new arms of the frozen decorrelating-memory
-- protocol. Nothing outside this table can be run by name.
private def storedArms : List (String × Rule × Float) :=
  [("present-gain-quarter", .held, 0.25), ("present-gain-1", .held, 1),
   ("present-gain-4", .held, 4),
   ("patterns-present-gain-quarter", .patterns, 0.25), ("patterns-present-gain-1", .patterns, 1),
   ("patterns-present-gain-4", .patterns, 4),
   ("words-gain-1", .words, 1), ("words-gain-4", .words, 4),
   ("field-gain-1", .field, 1), ("field-gain-4", .field, 4),
   ("field-light-gain-1", .fieldLight, 1), ("field-light-gain-4", .fieldLight, 4)]

#guard (storedArms.map (·.1)).eraseDups.length == 12
#guard (storedArms.filter fun arm => arm.2.1 != .held && arm.2.1 != .patterns).length == 6
#guard storedArms.all fun arm => arm.2.2 == 0.25 || arm.2.2 == 1 || arm.2.2 == 4
#guard storedArms.all fun arm => harmonicRate arm.2.2 0 == 0

-- A control uses the existing held memory unchanged. Every other arm forms its
-- memory from the pattern fields and must pass the checks on this library
-- first. The steps are 80 or 160 times the gain, as for the spatial arms. One
-- trajectory per cue supplies all sixteen symbols and its weakest score.
private def runStored (name steps : String) (words : List String)
    (cues : List (String × String)) (directory : System.FilePath) : IO Unit := do
  controls
  let some (rule, gain) := storedArms.lookup name
    | throw (IO.userError s!"unknown arm '{name}'")
  let resolution ← spatialResolution gain steps
  let memory ← match rule with
    | .held => do
      let held := trainHeld words
      check (validMemory held) "invalid held training memory"
      pure held
    | _ => do
      let s ← IO.ofExcept ((stored words).mapError IO.userError)
      if let some fault := storedFault words s then throw (IO.userError fault)
      pure (memoryFor s rule)
  writeOneRun directory memory words cues resolution (gain := gain)

-- GP-02 and GP-04: the graded-phase comparison on the whole-field memory of the
-- decorrelating protocol. The protocol names 40 updates and, as a check that the
-- answer has settled, 400. Nothing else can be run. The files have the layout of
-- an oscillator run so that the same scorer reads them.
private def runPhaseIteration (updates : String) (words : List String)
    (cues : List (String × String)) (directory : System.FilePath) : IO Unit := do
  controls
  let some count := updates.toNat? | throw (IO.userError "expected a number of updates")
  check (count == 40 || count == 400) "the protocol runs 40 or 400 updates"
  let s ← IO.ofExcept ((stored words).mapError IO.userError)
  if let some fault := storedFault words s then throw (IO.userError fault)
  let memory := memoryFor s .field
  IO.FS.createDirAll directory
  let answer := fun symbols => decode (iteratePhases memory symbols count)
  writePredictions (directory / "direct.tsv") cues answer
  writePredictions (directory / "direct-clean.tsv") (cleanProbes words) answer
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
private def competingWeightedMemory (weights : FloatArray) (summaries : Array FloatArray) : FloatArray :=
  vector (sites*sites) fun k => Id.run do
    let mut m := 0.0
    for (summary, e) in summaries.zipIdx do m := m + weights[e]! * summary[k]!
    return m

private def matrixWeights (power : Nat) (summaries : Array FloatArray) (z : Phases) : FloatArray :=
  weightsOf power (summaries.map (summaryMatch · z))

private def matrixVelocity (gain : Float) (power : Nat) (summaries : Array FloatArray)
    (z : Phases) : FloatArray := Id.run do
  let memory := competingWeightedMemory (matrixWeights power summaries z) summaries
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
      let memory := competingWeightedMemory w summaries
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
-- ED-07: the five memories of the frozen protocol, each with its margin and
-- whether the words are presented in reversed order. No margin is the open gate.
private def errorMemories : List (String × Option Int × Bool) :=
  [("present", none, false), ("margin-8", some 8, false), ("margin-8-reversed", some 8, true),
   ("margin-4096", some 4096, false), ("margin-4096-reversed", some 4096, true)]

-- The three controls and six new arms: a memory and a learned gain. Margin 8 in
-- reversed order is a static diagnostic and no arm.
private def errorArms : List (String × String × Float) :=
  [("present-gain-quarter", "present", 0.25), ("present-gain-1", "present", 1),
   ("present-gain-4", "present", 4),
   ("margin-8-gain-1", "margin-8", 1), ("margin-8-gain-4", "margin-8", 4),
   ("margin-4096-gain-1", "margin-4096", 1), ("margin-4096-gain-4", "margin-4096", 4),
   ("margin-4096-reversed-gain-1", "margin-4096-reversed", 1),
   ("margin-4096-reversed-gain-4", "margin-4096-reversed", 4)]

#guard (errorArms.map Prod.fst).eraseDups.length == 9
#guard errorArms.all fun (_, memory, gain) => memory != "margin-8-reversed" &&
  (errorMemories.lookup memory).isSome && (memory == "present" || gain == 1 || gain == 4)

-- Train, build and check one memory. The open gate must return the present
-- held matrix entry for entry (ED-03).
private def buildErrorMemory (words : List String) (name : String) :
    IO (ErrorMemory × FloatArray) := do
  let some (margin, reversed) := errorMemories.lookup name
    | throw (IO.userError s!"unknown memory '{name}'")
  let memory := trainErrorDriven words margin reversed
  let matrix := weightedMemory words memory.counts
  checkErrorMemory words margin memory matrix
  if margin.isNone then
    check (matrix == trainHeld words && validMemory matrix)
      "the open gate must return the present held matrix"
  return (memory, matrix)

-- One named arm per call. Retrieval is the one-run control at structural
-- strength zero, and the step follows the gain as in the earlier branches.
private def runErrorArm (name steps : String) (words : List String)
    (cues : List (String × String)) (directory : System.FilePath) : IO Unit := do
  controls
  let some (memoryName, gain) := errorArms.lookup name
    | throw (IO.userError s!"unknown arm '{name}'")
  let resolution ← spatialResolution gain steps
  let (_, matrix) ← buildErrorMemory words memoryName
  writeOneRun (directory / name / s!"steps-{resolution}") matrix words cues resolution
    (gain := gain)

-- The diagnostics fixed in advance: a training report and the static reading of
-- each memory on the visible cues and the clean words. They select nothing.
private def describeErrorMemories (words : List String) (cues : List (String × String))
    (directory : System.FilePath) (only : Option String := none) : IO Unit := do
  controls
  let names := (errorMemories.map Prod.fst).filter fun name => only.all (· == name)
  check (!names.isEmpty) "expected one of the memories"
  let (present, presentMatrix) ← buildErrorMemory words "present"
  for name in names do
    let (memory, matrix) ← buildErrorMemory words name
    let dest := directory / "memory" / name
    IO.FS.createDirAll dest
    writePredictions (dest / "static.tsv") cues (settleStatic memory.links)
    writePredictions (dest / "static-clean.tsv") (cleanProbes words) (settleStatic memory.links)
    let weights := positionWeights memory
    let (rootMeanSquare, row) := strengthRatios memory present
    let scale := 8 * meanCount memory.counts
    let hits := staticRate words memory.links
    let mut lines := #[s!"memory: {name}",
      s!"passes with learning: {memory.passes}",
      s!"converged: {memory.converged}",
      s!"learning steps in all: {memory.counts.foldl (· + ·) 0}",
      s!"position weight relative to the present memory, smallest and largest: {weights.foldl min weights.head!} {weights.foldl max weights.head!}"]
    for ((word, depth), w) in (words.zip (depths words memory)).zipIdx do
      let smallest := smallestReading word memory
      lines := lines.push s!"word {w+1}: depth {Float.ofInt depth / scale} ({depth} steps), smallest reading {Float.ofInt smallest / scale} ({smallest} steps)"
    lines := lines.push s!"links between bit centers relative to the present memory: root-mean-square {rootMeanSquare}, largest row sum {row}"
    lines := lines.push s!"distance from the present memory: {distance matrix presentMatrix}"
    lines := lines.push s!"static reading over all 43680 corruptions: {hits.foldl (· + ·) 0} exact; per word {hits}; holds all clean words: {words.all fun w => settleStatic memory.links w == w}"
    IO.FS.writeFile (dest / "report.txt") (String.intercalate "\n" lines.toList ++ "\n")
    IO.eprintln s!"Wrote {dest / "report.txt"}"

-- ED-07: the check made before the freeze, on 40 synthetic word sets in both
-- orders. It uses whole numbers only, runs no trajectory and reads no library.
private def syntheticReport : IO Unit := do
  for margin in ([8, 64, 512, 4096, 32768] : List Int) do
    let mut ended := true
    let mut passes := 0
    let mut spread := 0.0
    let mut weightRatio := 0.0
    let mut overMean := 0.0
    let mut firstDeepest := 0
    let mut low := 100.0
    let mut high := 0.0
    let mut rowHigh := 0.0
    for seed in [1:41] do
      let words := syntheticLibrary seed
      let present := trainErrorDriven words none false
      for reversed in [false, true] do
        let memory := trainErrorDriven words (some margin) reversed 200000
        if !memory.converged then ended := false
        if memory.passes > passes then passes := memory.passes
        let depth := depths words memory
        let deepest := depth.foldl max depth.head!
        let shallowest := depth.foldl min depth.head!
        let relative := Float.ofInt (deepest - shallowest) / Float.ofInt deepest
        if relative > spread then spread := relative
        if depth[if reversed then 3 else 0]! == deepest then firstDeepest := firstDeepest + 1
        let weights := positionWeights memory
        let largest := weights.foldl max weights.head!
        let ratio := largest / weights.foldl min weights.head!
        if ratio > weightRatio then weightRatio := ratio
        if largest > overMean then overMean := largest
        let (rootMeanSquare, row) := strengthRatios memory present
        if rootMeanSquare < low then low := rootMeanSquare
        if rootMeanSquare > high then high := rootMeanSquare
        if row > rowHigh then rowHigh := row
    IO.println s!"margin {margin}: every training ended {ended}; most passes {passes}; largest relative spread of word depths {spread}; word trained first deepest in {firstDeepest} of 80"
    IO.println s!"margin {margin}: largest position weight over smallest {weightRatio}, over the mean {overMean}; root-mean-square link strength over present {low} to {high}; largest row sum over present up to {rowHigh}"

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
  | ["--stored-memory", name, steps, words, cues, output] =>
    FirstRecall.runStored name steps (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output
  | ["--phase-iteration", updates, words, cues, output] =>
    FirstRecall.runPhaseIteration updates (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output
  | ["--stored-strength", library] =>
    let words ← FirstRecall.readWords library
    let s ← IO.ofExcept ((FirstRecall.stored words).mapError IO.userError)
    if let some fault := FirstRecall.storedFault words s then throw (IO.userError fault)
    IO.println (FirstRecall.strengthReport words s)
  | ["--competing-patterns", arm, steps, words, cues, output] =>
    let some count := steps.toNat? | throw (IO.userError "expected steps per unit")
    FirstRecall.runCompetingArm arm count (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output false
  | ["--competing-patterns-matrix", arm, steps, words, cues, output] =>
    let some count := steps.toNat? | throw (IO.userError "expected steps per unit")
    FirstRecall.runCompetingArm arm count (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output true
  | ["--error-driven", arm, steps, words, cues, output] =>
    FirstRecall.runErrorArm arm steps (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output
  | ["--error-driven-memory", words, cues, output] =>
    FirstRecall.describeErrorMemories (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output
  | ["--error-driven-memory", words, cues, output, memory] =>
    FirstRecall.describeErrorMemories (← FirstRecall.readWords words)
      (← FirstRecall.readCues cues) output (some memory)
  | ["--error-driven-synthetic"] => FirstRecall.syntheticReport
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
    IO.eprintln "       first-recall --stored-memory ARM STEPS WORDS VISIBLE_CUES OUTPUT_DIRECTORY"
    IO.eprintln "       first-recall --stored-strength WORDS"
    IO.eprintln "       first-recall (--competing-patterns|--competing-patterns-matrix) ARM STEPS WORDS VISIBLE_CUES OUTPUT_DIRECTORY"
    IO.eprintln "       first-recall --error-driven ARM STEPS WORDS VISIBLE_CUES OUTPUT_DIRECTORY"
    IO.eprintln "       first-recall --error-driven-memory WORDS VISIBLE_CUES OUTPUT_DIRECTORY [MEMORY] | --error-driven-synthetic"
    IO.eprintln "       first-recall --clean (20|40) WORDS OUTPUT_DIRECTORY | --visible-lookup WORDS VISIBLE_CUES"
    return 2
  return 0
