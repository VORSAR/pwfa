import Std

/-!
# Which shared couplings hold encoded fields on the 16×8 grid?

A kernel is a coupling whose link between two sites depends only on their displacement.
A field is held by a kernel when every site turns at one common rate. That condition is
linear in the links, so the kernels that hold a set of fields form a linear space, and
its dimension is a rank. This executable computes those ranks for the PWFA encoder. The
[research note](../../docs/research/what-a-shared-kernel-holds.md) scopes the calculation
and records the review findings SK-01 through SK-05. The
[general statements](shared-kernel-memory.lean) are proved separately.

The link of a site to itself is left out: it turns every field of unit size rigidly and
holds everything. Ranks are found by elimination in floating point. Every report prints
the smallest pivot it kept and the largest remainder it discarded, so the reader can see
the gap on which each rank rests. Nothing here follows a trajectory or measures recall.
-/

namespace SharedKernelGrid

private def nx := 16
private def ny := 8
private def sites := nx * ny
private def pi := 3.14159265358979323846

-- The encoder of the [recall simulator](first-trained-recall.lean), restated.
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

/-- A field as the cosine and sine of each site's phase. -/
private structure Field where
  co : FloatArray
  si : FloatArray
  deriving Inhabited

-- A 1 is a quarter turn one way, a 0 the other way, and `?` leaves the bit blank.
-- With `oneSite` only the centre of each bit is turned and its shoulders stay flat.
private def encode (symbols : String) (oneSite : Bool := false) : Field := Id.run do
  let mut a := Array.replicate sites (0.0 : Float)
  for (c, bit) in symbols.toList.zipIdx do
    if c != '?' then
      let angle := if c == '1' then pi/2 else -pi/2
      for i in [:sites] do
        let weight := if oneSite then (if i == center bit then 1 else 0)
          else bump (64 * distanceSq i (center bit))
        a := a.set! i (a[i]! + angle * weight)
  return ⟨FloatArray.mk (a.map Float.cos), FloatArray.mk (a.map Float.sin)⟩

-- Index of the displacement from site `i` to site `j` on the torus.
private def displacement (i j : Nat) : Nat :=
  (j % nx + nx - i % nx) % nx + nx * ((j / nx + ny - i / nx) % ny)

-- The rate of site `i` as a linear form in the links: entry `d` multiplies the real
-- part of the link at displacement `d`, entry `sites + d` its imaginary part.
private def rateForm (z : Field) (i : Nat) : FloatArray := Id.run do
  let mut row := FloatArray.mk (Array.replicate (2*sites) 0.0)
  for j in [:sites] do
    let d := displacement i j
    if d != 0 then
      let re := z.co[i]! * z.co[j]! + z.si[i]! * z.si[j]!
      let im := z.co[i]! * z.si[j]! - z.si[i]! * z.co[j]!
      row := row.set! d (row[d]! + im)
      row := row.set! (sites + d) (row[sites + d]! + re)
  return row

private def subScaled (a : FloatArray) (f : Float) (b : FloatArray) : FloatArray := Id.run do
  let mut r := a
  for t in [:a.size] do r := r.set! t (r[t]! - f * b[t]!)
  return r

/-- Rows reduced so far. Each kept row has a one in its own pivot column and zeros in
the pivot columns of the rows kept before it. -/
private structure Echelon where
  pivots : Array (Nat × FloatArray) := #[]
  smallestKept : Float := 1.0e300
  largestDiscarded : Float := 0

private def threshold := 1.0e-7

private def Echelon.add (e : Echelon) (row : FloatArray) : Echelon := Id.run do
  let mut r := row
  for (p, kept) in e.pivots do
    let f := r[p]!
    if f != 0 then r := subScaled r f kept
  let mut column := 0
  let mut big := 0.0
  for t in [:r.size] do
    if r[t]!.abs > big then
      big := r[t]!.abs
      column := t
  if big > threshold then
    let pivot := r[column]!
    let scaled := FloatArray.mk (r.data.map (· / pivot))
    return { e with pivots := e.pivots.push (column, scaled), smallestKept := min e.smallestKept big }
  else
    return { e with largestDiscarded := max e.largestDiscarded big }

-- A field is held when every site turns at the rate of site 0.
private def Echelon.hold (e : Echelon) (z : Field) : Echelon := Id.run do
  let first := rateForm z 0
  let mut out := e
  for i in [1:sites] do
    out := out.add (subScaled (rateForm z i) 1 first)
  return out

private def holdAll (fields : List Field) (start : Echelon := {}) : Echelon :=
  fields.foldl Echelon.hold start

-- Links between distinct sites: a real and an imaginary part for each displacement.
private def links := 2 * (sites - 1)

/-- Dimension of the space of kernels, self-link aside, that hold every field given. -/
private def Echelon.room (e : Echelon) : Nat := links - e.pivots.size

-- Two significant digits, as in 5.8e-1.
private def scientific (x : Float) : String :=
  if x == 0 then "0" else
    let exponent := Float.floor (Float.log10 (Float.abs x))
    let tenths := (x.abs / Float.pow 10 exponent * 10).round.toUInt64.toNat
    let (tenths, exponent) := if tenths == 100 then (10, exponent + 1) else (tenths, exponent)
    s!"{if x < 0 then "-" else ""}{tenths / 10}.{tenths % 10}e{exponent.toInt64}"

private def describe (name : String) (count : Nat) (e : Echelon) : String :=
  s!"{name}: fields={count} conditions={count * (sites - 1)} rank={e.pivots.size} " ++
  s!"kernels={e.room} smallest_kept={scientific e.smallestKept} " ++
  s!"largest_discarded={scientific e.largestDiscarded}"

private def blank := String.ofList (List.replicate 16 '?')

private def oneBit (bit : Nat) (c : Char) : String :=
  String.ofList ((List.range 16).map fun t => if t == bit then c else '?')

private def flip (word : String) (positions : List Nat) : String :=
  String.ofList (word.toList.zipIdx.map fun (c, t) =>
    if positions.contains t then (if c == '0' then '1' else '0') else c)

-- Every word at most two symbols from a base word. The rate of a site is a polynomial
-- of degree two in the sixteen signs, so a kernel that holds these 137 words holds all.
private def withinTwo (base : String) : List String := Id.run do
  let mut out := [base]
  for a in [:16] do
    out := flip base [a] :: out
    for b in [a+1:16] do
      out := flip base [a, b] :: out
  return out.reverse

private def wordOf (f : Nat → Nat → Bool) : String :=
  String.ofList ((List.range 16).map fun bit => if f (bit % 4) (bit / 4) then '1' else '0')

private def bitOf (pattern index : Nat) : Bool := (pattern >>> index) % 2 == 1

-- Sixteen bits lie in four rows of four. Three families of regular words.
private def sameInEveryRow : List String :=
  (List.range 16).map fun p => wordOf fun x _ => bitOf p x
private def sameInEveryColumn : List String :=
  (List.range 16).map fun p => wordOf fun _ y => bitOf p y
private def periodTwoAlongRows : List String :=
  (List.range 256).map fun p => wordOf fun x y => bitOf p (x % 2 + 2 * y)

-- The structural kernel of the simulator: a normalised bump with the recovered lag.
private def structuralLag := pi / 2 - 0.1

private def structuralLinks : FloatArray × FloatArray := Id.run do
  let raw := (Array.range sites).map fun d => bump (16 * distanceSq 0 d)
  let mass := raw.foldl (· + ·) 0
  let re := raw.map fun w => w / mass * Float.cos structuralLag
  let im := raw.map fun w => -(w / mass) * Float.sin structuralLag
  return (FloatArray.mk re, FloatArray.mk im)

-- Rate of every site under a kernel given by the real and imaginary parts of its links.
private def rates (k : FloatArray × FloatArray) (z : Field) : Array Float :=
  (Array.range sites).map fun i => Id.run do
    let mut re := 0.0
    let mut im := 0.0
    for j in [:sites] do
      let d := displacement i j
      re := re + k.1[d]! * z.co[j]! - k.2[d]! * z.si[j]!
      im := im + k.1[d]! * z.si[j]! + k.2[d]! * z.co[j]!
    return z.co[i]! * im - z.si[i]! * re

-- How far the field is from turning rigidly: fastest site minus slowest site.
private def spread (v : Array Float) : Float :=
  v.foldl max (-1.0e300) - v.foldl min 1.0e300

private def check (p : Bool) (msg : String) : IO Unit :=
  unless p do throw <| IO.userError msg

private def controls : IO UInt32 := do
  -- Encoder: three turned sites for a bit, with the shoulder angle of the simulator.
  let one := encode (oneBit 5 '1')
  let turned := (List.range sites).filter fun i => one.si[i]! != 0
  check (turned == [center 5 - 1, center 5, center 5 + 1]) "a bit must turn its centre and two shoulders"
  let shoulder := pi / 2 * Float.exp (-1.0 / 3.0)
  check ((one.si[center 5 + 1]! - Float.sin shoulder).abs < 1e-12 &&
    (one.co[center 5 - 1]! - Float.cos shoulder).abs < 1e-12) "shoulder angle"
  check ((one.co[center 5]!).abs < 1e-12 && (one.si[center 5]! - 1).abs < 1e-12) "centre angle"
  -- Displacements: every site sees each displacement once.
  check ((List.range sites).all fun i =>
    ((List.range sites).map (displacement i)).mergeSort == List.range sites) "displacement index"
  check (displacement 17 17 == 0 && displacement 0 1 == 1 && displacement 1 0 == nx - 1 &&
    displacement 0 nx == nx) "displacement values"
  -- Elimination on a matrix of known rank two.
  let rows := [#[1.0, 2, 3], #[2, 4, 6], #[0, 1, 1], #[1, 3, 4]].map FloatArray.mk
  check ((rows.foldl Echelon.add {}).pivots.size == 2) "elimination must find rank two"
  -- A uniform field is held by every kernel.
  let flat := holdAll [encode blank]
  check (flat.pivots.size == 0 && flat.room == links) "a uniform field imposes no condition"
  -- Moving a word one bit along its row moves the field four sites. A kernel treats
  -- the two alike, so the moved word must impose no new condition.
  let word := "0011010011110001"
  let moved := String.ofList ((List.range 16).map fun bit =>
    word.toList[(bit % 4 + 3) % 4 + 4 * (bit / 4)]!)
  let alone := holdAll [encode word]
  let both := alone.hold (encode moved)
  check (moved != word && both.pivots.size == alone.pivots.size)
    "a translate must impose no new condition"
  -- A kernel with one link, checked against the rate formula written out by hand.
  let re := FloatArray.mk ((Array.range sites).map fun d => if d == 1 then 0.5 else 0)
  let im := FloatArray.mk ((Array.range sites).map fun d => if d == 1 then -0.25 else 0)
  let v := rates (re, im) one
  let i := center 5 - 1
  -- Site i is a shoulder at angle ψ and its right neighbour is the centre at a quarter turn.
  let expected := 0.5 * Float.sin (pi/2 - shoulder) - 0.25 * Float.cos (pi/2 - shoulder)
  check ((v[i]! - expected).abs < 1e-12) "rate of a shoulder under one link"
  -- The linear form agrees with the rate for the same kernel.
  let form := rateForm one i
  let viaForm := (List.range sites).foldl (fun t d => t + form[d]! * re[d]! + form[sites + d]! * im[d]!) 0
  check ((viaForm - v[i]!).abs < 1e-12) "linear form must agree with the rate"
  -- The two marks: no kernel beyond the self-link holds either in both states.
  let single := holdAll [encode (oneBit 0 '0') true, encode (oneBit 0 '1') true]
  IO.println (describe "one-site mark, both states" 2 single)
  check (single.room == 0) "a one-site mark in both states must leave no kernel"
  let triple := holdAll [encode (oneBit 0 '0'), encode (oneBit 0 '1')]
  IO.println (describe "encoded bit alone, both states" 2 triple)
  check (triple.room == 0) "an encoded bit in both states must leave no kernel"
  let oneState := holdAll [encode (oneBit 0 '1')]
  IO.println (describe "encoded bit alone, one state" 1 oneState)
  check (oneState.room == links - (sites - 1)) "one field imposes one condition per site but one"
  IO.println "shared-kernel controls passed"
  return 0

private def readWords (path : String) : IO (List String) := do
  let lines := ((← IO.FS.readFile path).splitOn "\n").map (·.dropSuffix "\r" |>.toString)
    |>.filter (!·.isEmpty)
  check (lines.all fun w => w.length == 16 && w.toList.all fun c => c == '0' || c == '1')
    "expected words of sixteen symbols over 0 and 1"
  return lines

-- Four decimal places, as in 0.5781.
private def fixed (x : Float) : String :=
  let scaled := (x.abs * 10000).round.toUInt64.toNat
  let digits := toString (scaled % 10000)
  s!"{if x < 0 then "-" else ""}{scaled / 10000}.{String.ofList (List.replicate (4 - digits.length) '0')}{digits}"

private def structuralReport (words : List String) : IO Unit := do
  let structural := structuralLinks
  IO.println s!"structural kernel: spread of site rates on a uniform field = {scientific (spread (rates structural (encode blank)))}"
  for word in words do
    IO.println s!"structural kernel: spread of site rates on {word} = {fixed (spread (rates structural (encode word)))}"

private def report (libraries : List String) : IO UInt32 := do
  let mut union : List String := []
  let mut first : List String := []
  for path in libraries do
    let words ← readWords path
    if first.isEmpty then first := words
    union := union ++ words
    IO.println (describe s!"library {path}" words.length (holdAll (words.map (encode ·))))
  let together := holdAll (union.map (encode ·))
  IO.println (describe "all libraries together" union.length together)
  -- Every word: the 137 words within two symbols of a base word decide all 65,536.
  let base := String.ofList (List.replicate 16 '0')
  let near := withinTwo base
  let every := holdAll (near.map (encode ·))
  IO.println (describe "137 words that decide every word" near.length every)
  let everyAndLibraries := holdAll (union.map (encode ·)) every
  IO.println (describe "those 137 words and all libraries" (near.length + union.length) everyAndLibraries)
  for (name, family) in [("same in every row", sameInEveryRow),
      ("same in every column", sameInEveryColumn), ("period two along rows", periodTwoAlongRows)] do
    IO.println (describe s!"family: {name}" family.length (holdAll (family.map (encode ·))))
  structuralReport first
  return 0

private def structural (library : String) : IO UInt32 := do
  structuralReport (← readWords library)
  return 0

end SharedKernelGrid

def main (args : List String) : IO UInt32 := do
  match args with
  | ["--check"] => SharedKernelGrid.controls
  | "--report" :: libraries => SharedKernelGrid.report libraries
  | ["--structural", library] => SharedKernelGrid.structural library
  | _ =>
    IO.eprintln "Usage: shared-kernel-grid --check | --report WORDS... | --structural WORDS"
    return 2
