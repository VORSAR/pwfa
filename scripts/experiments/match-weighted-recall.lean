import Std

/-!
# Retrieval with episodes weighted by their match: exploratory grid runs

The [findings note](../../docs/research/memory-solution.md) records the scope of this
executable under review entry MR, with findings MR-01 through MR-08. The grid, the encoder,
the midpoint step and the readout repeat those of the project simulator
`first-trained-recall.lean`, which this file does not touch. The one change is in the learned
field. The four held episode statistics are kept apart, and episode `μ` enters the field
with weight `p μ` proportional to `exp (β * J μ)`, where `J μ` is the match of the current
field with that episode's stored pair statistic divided by the squared site count. The
weights sum to one. At `β = 0` every weight is one quarter and the law is the present design.

The runs are development runs on the three development word sets. This executable reads
training words and visible cues only. Targets and corruption labels stay with the scorer.
-/

namespace MatchRecall

private def nx := 16
private def ny := 8
private def sites := nx * ny
private def pi := 3.14159265358979323846
private def structuralLag := pi / 2 - 0.1
private def vector (n : Nat) (f : Nat → Float) : FloatArray := Id.run do
  let mut a := FloatArray.emptyWithCapacity n
  for i in [:n] do a := a.push (f i)
  return a

private def center (bit : Nat) := 2 + 4 * (bit % 4) + nx * (1 + 2 * (bit / 4))

private def axisDistance (n a b : Nat) : Float :=
  let d := max a b - min a b
  (min d (n-d)).toFloat / n.toFloat

private def distanceSq (a b : Nat) : Float :=
  let x := axisDistance nx (a % nx) (b % nx)
  let y := axisDistance ny (a / nx) (b / nx)
  x*x + y*y

private def bump (s : Float) : Float :=
  if s < 1 then Float.exp (-s / (1-s)) else 0

private def prepare (symbols : String) : FloatArray := Id.run do
  let amplitude := pi/2
  let mut a := vector sites fun _ => 0
  for (c, bit) in symbols.toList.zipIdx do
    if c != '?' then
      let angle := if c == '1' then amplitude else -amplitude
      for i in [:sites] do
        a := a.set! i (a[i]! + angle * bump (64 * distanceSq i (center bit)))
  return a

private def decode (a : FloatArray) : String := Id.run do
  if !(a.foldl (fun ok t => ok && t.isFinite) true) then return "FAILED"
  let mut bits := ""
  for b in [:16] do
    let score := Float.sin (a[center b]! - a[0]!)
    bits := bits.push (if score > 0.000001 then '1' else if score < -0.000001 then '0' else '?')
  return bits

/-- The cosine and sine of one held word's prepared field. Their outer products sum to the
episode's stored pair statistic `cos (a i - a j)`. -/
private structure Episode where
  co : FloatArray
  si : FloatArray
deriving Inhabited

private def episode (word : String) : Episode :=
  let a := prepare word
  ⟨vector sites fun i => Float.cos a[i]!, vector sites fun i => Float.sin a[i]!⟩

private def allSites : List Nat := List.range sites
private def centreSites : List Nat := (List.range 16).map center

/-- Sparse rows of the normalized structural kernel of the project simulator. -/
private def structuralRows : Array (Array (Nat × Float)) := Id.run do
  let raw (i j : Nat) := bump (16 * distanceSq i j)
  let mass := (List.range sites).foldl (fun m j => m + raw 0 j) 0
  let mut rows := #[]
  for i in [:sites] do
    let mut row := #[]
    for j in [:sites] do
      if raw i j != 0 then row := row.push (j, raw i j / mass)
    rows := rows.push row
  return rows

private structure Setting where
  beta : Float
  gain : Float
  active : List Nat := allSites
  strength : Float := 0
  lag : Float := 0

-- MR-02. The weights are positive and sum to one for every sharpness.
private def weights (beta : Float) (scores : Array Float) : Array Float :=
  let top := scores.foldl (fun m j => if j > m then j else m) (-1e300)
  let raw := scores.map fun j => Float.exp (beta * (j - top))
  let total := raw.foldl (· + ·) 0
  raw.map (· / total)

/-- Angular velocity of every site, and the episode weights used. Sites outside `active`
are held still by the learned field. -/
private def velocity (eps : Array Episode) (rows : Array (Array (Nat × Float))) (cfg : Setting)
    (a : FloatArray) : FloatArray × Array Float := Id.run do
  let co := vector sites fun i => Float.cos a[i]!
  let si := vector sites fun i => Float.sin a[i]!
  let mut proj : Array (Float × Float × Float × Float) := #[]
  let mut scores : Array Float := #[]
  for e in eps do
    let mut cr := 0.0
    let mut ci := 0.0
    let mut sr := 0.0
    let mut sj := 0.0
    for i in cfg.active do
      cr := cr + e.co[i]! * co[i]!
      ci := ci + e.co[i]! * si[i]!
      sr := sr + e.si[i]! * co[i]!
      sj := sj + e.si[i]! * si[i]!
    proj := proj.push (cr, ci, sr, sj)
    scores := scores.push ((cr*cr + ci*ci + sr*sr + sj*sj) / (sites.toFloat * sites.toFloat))
  let p := weights cfg.beta scores
  let mut v := vector sites fun _ => 0
  for i in cfg.active do
    let mut fr := 0.0
    let mut fi := 0.0
    for k in [:eps.size] do
      let e := eps[k]!
      let (cr, ci, sr, sj) := proj[k]!
      fr := fr + p[k]! * (e.co[i]! * cr + e.si[i]! * sr)
      fi := fi + p[k]! * (e.co[i]! * ci + e.si[i]! * sj)
    v := v.set! i (cfg.gain / sites.toFloat * (co[i]! * fi - si[i]! * fr))
  if cfg.strength != 0 then
    let cl := Float.cos cfg.lag
    let sl := Float.sin cfg.lag
    for i in [:sites] do
      let mut re := 0.0
      let mut im := 0.0
      for (j, w) in rows[i]! do
        re := re + w * co[j]!
        im := im + w * si[j]!
      let along := co[i]! * re + si[i]! * im
      let across := co[i]! * im - si[i]! * re
      v := v.set! i (v[i]! + cfg.strength * (across * cl - along * sl))
  return (v, p)

private def advance (a v : FloatArray) (dt : Float) : FloatArray :=
  vector sites fun i => a[i]! + dt*v[i]!

private def evolve (eps : Array Episode) (rows : Array (Array (Nat × Float))) (cfg : Setting)
    (symbols : String) (resolution : Nat) : FloatArray := Id.run do
  let mut a := prepare symbols
  let dt := 1 / resolution.toFloat
  for _ in [:40*resolution] do
    let mid := advance a (velocity eps rows cfg a).1 (dt/2)
    a := advance a (velocity eps rows cfg mid).1 dt
  return a

/-! ## MR-06. A static counterpart on sixteen symbols -/

private def signs (w : String) : Array Int :=
  (w.toList.map fun c => if c == '1' then (1 : Int) else if c == '0' then -1 else 0).toArray

/-- Sign updates in index order under the same match-weighted field, without self-coupling,
until nothing changes. The match of an episode is its squared overlap over 256. -/
private def staticRecall (words : List String) (beta : Float) (cue : String) : String := Id.run do
  let lib := words.map signs
  let mut x := signs cue
  for _ in [:50] do
    let mut changed := false
    for b in [:16] do
      let overlaps := lib.map fun w => (List.range 16).foldl (fun s i => s + w[i]! * x[i]!) (0 : Int)
      let p := weights beta (overlaps.map fun o => (Float.ofInt o / 16) * (Float.ofInt o / 16)).toArray
      let field := (lib.zip (overlaps.zip p.toList)).foldl (fun h (w, o, q) =>
        h + q * Float.ofInt (w[b]! * (o - w[b]! * x[b]!))) (0 : Float)
      let next : Int := if field > 0 then 1 else if field < 0 then -1 else x[b]!
      if next != x[b]! then
        x := x.set! b next
        changed := true
    if !changed then break
  return String.ofList (x.toList.map fun s => if s == 1 then '1' else if s == -1 then '0' else '?')

/-! ## MR-07. The hypothesis of the well theorem, evaluated in floating point -/

private def overlapOf (a b : String) : Int :=
  ((signs a).toList.zip (signs b).toList).foldl (fun s (u, v) => s + u * v) 0

/-- The envelope `N x` of `match-weighted-well.lean` for target `target`. -/
private def envelope (words : List String) (target : String) (beta x : Float) : Float :=
  words.foldl (fun n w =>
    let o := overlapOf w target
    if o == 16 || o == -16 then n + Float.exp (beta * x)
    else
      let q := Float.ofInt o / 16
      n + Float.exp (beta * (1 + q*q - x))) 0

private def sameCount (words : List String) (target : String) : Nat :=
  words.countP fun w => overlapOf w target == 16 || overlapOf w target == -16

/-- Smallest `k/1000` such that the envelope is below its value at one on all of
`[k/1000, 0.999]`. The envelope is convex, so this set of grid points is an interval. -/
private def wellEdge (words : List String) (target : String) (beta : Float) : Nat := Id.run do
  let top := envelope words target beta 1
  let mut edge := 1000
  for step in [:1000] do
    let k := 999 - step
    if envelope words target beta (k.toFloat / 1000) < top then edge := k else break
  return edge

/-- Whether the trapping statement covers a cue with the given numbers of flipped and omitted
symbols. The cue's match with the target is at least `((16 - omitted - 2 flipped)/16)^2`, and
`partition` at the cue is at least the target's own terms at that match. -/
private def trapsDamage (words : List String) (target : String) (beta : Float)
    (flips omitted : Nat) : Bool :=
  let m := (16 - omitted - 2*flips).toFloat / 16
  let start := m * m
  let floor := (sameCount words target).toFloat * Float.exp (beta * start)
  (List.range 1000).any fun k =>
    let x := k.toFloat / 1000
    x < start && envelope words target beta x < floor

private def damages : List (Nat × Nat) :=
  [(0, 1), (0, 2), (1, 0), (0, 3), (1, 1), (0, 4), (1, 2), (2, 0), (2, 1), (2, 2)]

private def wellReport (words : List String) (beta : Float) : List String :=
  words.zipIdx.map fun (w, i) =>
    let covered := damages.filter fun (f, o) => trapsDamage words w beta f o
    let label := String.intercalate " " (covered.map fun (f, o) => s!"{f}F{o}M")
    s!"word-{i+1}\tbeta={beta}\twell-from={wellEdge words w beta}/1000\ttrapped: {label}"

/-! ## Controls -/

private def check (p : Bool) (msg : String) : IO Unit :=
  unless p do throw (IO.userError msg)

private def controls : IO Unit := do
  let clean := "0011010011110001"
  let mixed := "?01101001111000?"
  check (decode (prepare clean) == clean && decode (prepare mixed) == mixed &&
    (prepare clean)[0]! == 0) "encoding / anchored sign"
  let library := ["0011010011110001", "1100101100001110", "0001101010100001", "0101000001110001"]
  let eps := (library.map episode).toArray
  let rows := structuralRows
  let rough := vector sites fun i => (prepare mixed)[i]! + 0.2 * Float.sin (1 + 3 * i.toFloat)

  -- MR-02. The weights sum to one, are equal at sharpness zero, and favor the best match.
  for beta in ([0.0, 60, 100, 1000] : List Float) do
    let p := (velocity eps rows { beta := beta, gain := 1 } rough).2
    check (Float.abs (p.foldl (· + ·) 0 - 1) < 1e-12 && p.all (· > 0)) s!"weights at sharpness {beta}"
  let flat := (velocity eps rows { beta := 0, gain := 1 } rough).2
  check (flat.all fun q => q == 0.25) "equal weights at sharpness zero"
  let onWord := (velocity eps rows { beta := 100, gain := 1 } (prepare library[2]!)).2
  check (onWord[2]! > 0.99) "a held word gives its own episode nearly all the weight"

  -- MR-01. At sharpness zero the velocity is the present design: gain over sites times the
  -- sum over all sites of the mean stored pair value times the sine of the phase difference.
  let fields := library.map prepare
  let direct := vector sites fun i =>
    (List.range sites).foldl (fun sum j =>
      let stored := fields.foldl (fun m a => m + Float.cos (a[i]! - a[j]!) / 4) 0
      sum + 0.25 / sites.toFloat * stored * Float.sin (rough[j]! - rough[i]!)) 0
  let present := (velocity eps rows { beta := 0, gain := 0.25 } rough).1
  check ((List.range sites).all fun i => Float.abs (present[i]! - direct[i]!) < 1e-12)
    "sharpness zero is the present learned field"
  check ((List.range sites).any fun i => Float.abs present[i]! > 1e-3) "moving control field"

  -- The gain multiplies the whole learned velocity at every sharpness.
  let slow := (velocity eps rows { beta := 100, gain := 0.25 } rough).1
  let fast := (velocity eps rows { beta := 100, gain := 4 } rough).1
  check ((List.range sites).all fun i => Float.abs (fast[i]! - 16 * slow[i]!) < 1e-12)
    "gain scales the velocity"

  -- With the sixteen centers alone, every other site is held still.
  let centres := (velocity eps rows { beta := 100, gain := 1, active := centreSites } rough).1
  check ((List.range sites).all fun i => centreSites.contains i || centres[i]! == 0)
    "inactive sites are held"

  -- The structural term repeats the simulator's control: a synchronized field turns at
  -- minus strength times the sine of the lag, and zero strength adds nothing.
  let uniform := vector sites fun _ => 0
  let none : Array Episode := #[]
  for lag in ([0.0, structuralLag] : List Float) do
    let v := (velocity none rows { beta := 0, gain := 0, strength := 0.25, lag := lag } uniform).1
    check ((List.range sites).all fun i => Float.abs (v[i]! + 0.25 * Float.sin lag) < 1e-12)
      s!"synchronized rate at lag {lag}"

  -- MR-06. The static counterpart returns a clean word and repairs one flipped symbol.
  check (library.all fun w => staticRecall library 10 w == w) "static update holds clean words"
  check (staticRecall library 10 "0111010011110001" == library[0]!) "static update repairs a flip"

  -- MR-07. With one stored word and its mirror image there is no competitor, so the
  -- envelope is below its value at one everywhere and every listed damage is covered.
  let pair := ["0011010011110001", "1100101100001110"]
  check (wellEdge pair pair[0]! 10 == 0 && damages.all fun (f, o) => trapsDamage pair pair[0]! 10 f o)
    "well without competitors"
  check (sameCount library library[0]! == 2 && sameCount library library[2]! == 1) "mirror count"

/-! ## Input and output -/

private def wordOK (s : String) (allowMask : Bool) : Bool :=
  s.length == 16 && s.toList.all fun c => c == '0' || c == '1' || (allowMask && c == '?')

private def readLines (path : String) : IO (List String) := do
  return ((← IO.FS.readFile path).splitOn "\n").map (·.dropSuffix "\r" |>.toString)
    |>.filter (!·.isEmpty)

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
  return cues.toList

private def cleanProbes (words : List String) : List (String × String) :=
  words.zipIdx.map fun (w, i) => (s!"word-{i+1}", w)

private def number (arg : String) : IO Float := do
  let digits := arg.replace "." ""
  let some n := digits.toNat? | throw (IO.userError s!"expected a number, got {arg}")
  let places := match arg.splitOn "." with
    | [_, frac] => frac.length
    | _ => 0
  return n.toFloat / (10.0 ^ places.toFloat)

-- MR-04. Gain times step keeps its archived value: 80 or 160 steps per time unit per unit gain.
private def stepsOK (gain : Float) (steps : Nat) : Bool :=
  steps > 0 && (steps.toFloat == 80 * gain || steps.toFloat == 160 * gain)

private def runArm (cfg : Setting) (steps : Nat) (words : List String)
    (cues : List (String × String)) (directory : System.FilePath) : IO Unit := do
  controls
  check (stepsOK cfg.gain steps) "use 80 or 160 steps per time unit per unit of gain"
  let eps := (words.map episode).toArray
  let rows := structuralRows
  IO.FS.createDirAll directory
  for (label, roster) in [("direct", cues), ("direct-clean", cleanProbes words)] do
    let lines := roster.map fun (id, symbols) =>
      id ++ "\t40\t" ++ decode (evolve eps rows cfg symbols steps)
    IO.FS.writeFile (directory / s!"{label}.tsv") (String.intercalate "\n" lines ++ "\n")
    IO.eprintln s!"Wrote {directory / s!"{label}.tsv"}"

end MatchRecall

def main (args : List String) : IO UInt32 := do
  match args with
  | ["--check"] => MatchRecall.controls
  | ["--well", beta, words] =>
    let b ← MatchRecall.number beta
    for line in MatchRecall.wellReport (← MatchRecall.readWords words) b do IO.println line
  | ["--static", beta, words, cues] =>
    MatchRecall.controls
    let b ← MatchRecall.number beta
    let library ← MatchRecall.readWords words
    for (id, cue) in ← MatchRecall.readCues cues do
      IO.println (id ++ "\t40\t" ++ MatchRecall.staticRecall library b cue)
  | ["--run", beta, gain, steps, siteSet, words, cues, output] =>
    let some count := steps.toNat? | throw (IO.userError "expected steps per unit")
    let active ← match siteSet with
      | "all" => pure MatchRecall.allSites
      | "centres" => pure MatchRecall.centreSites
      | _ => throw (IO.userError "site set is all or centres")
    let b ← MatchRecall.number beta
    let g ← MatchRecall.number gain
    MatchRecall.runArm { beta := b, gain := g, active := active } count
      (← MatchRecall.readWords words) (← MatchRecall.readCues cues) output
  | ["--run-structural", beta, gain, steps, strength, lagName, words, cues, output] =>
    let some count := steps.toNat? | throw (IO.userError "expected steps per unit")
    let lag ← match lagName with
      | "zero" => pure 0.0
      | "recovered" => pure MatchRecall.structuralLag
      | _ => throw (IO.userError "lag is zero or recovered")
    let b ← MatchRecall.number beta
    let g ← MatchRecall.number gain
    let k ← MatchRecall.number strength
    MatchRecall.runArm { beta := b, gain := g, strength := k, lag := lag } count
      (← MatchRecall.readWords words) (← MatchRecall.readCues cues) output
  | _ =>
    IO.eprintln "Usage: match-weighted-recall --check"
    IO.eprintln "       match-weighted-recall --run BETA GAIN STEPS (all|centres) WORDS VISIBLE_CUES OUTPUT_DIRECTORY"
    IO.eprintln "       match-weighted-recall --run-structural BETA GAIN STEPS STRENGTH (zero|recovered) WORDS VISIBLE_CUES OUTPUT_DIRECTORY"
    IO.eprintln "       match-weighted-recall --static BETA WORDS VISIBLE_CUES"
    IO.eprintln "       match-weighted-recall --well BETA WORDS"
    return 2
  return 0
