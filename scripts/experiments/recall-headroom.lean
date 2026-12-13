import Std

/-!
# How much room the recall test leaves for an advantage

The [research note](../../docs/research/room-for-an-advantage.md) scopes these
calculations and records the review findings YS-01 through YS-08. Every decoder
works on signed symbols with integer arithmetic and never runs the phase solver.
The decoders follow the [earlier storage references](memory-rule-reference.lean):
asynchronous sign updates in index order, a zero field leaves a position as it
is, and ties or unresolved positions count as misses under the
[primary endpoint](../../docs/decisions/ADR-122.md). Libraries are generated here
from a stated seed, and no frozen word set is read by the sampled study.
-/

namespace RecallHeadroom

/-- A word or cue as signed symbols: +1, -1, and 0 for an omitted position. -/
abbrev Symbols := Array Int

private def spins (s : String) : Symbols :=
  s.toList.toArray.map fun c => if c == '1' then 1 else if c == '0' then -1 else 0

private def mirror (w : Symbols) : Symbols := w.map (- ·)

private def dot (a b : Symbols) : Int := Id.run do
  let mut t := 0
  for i in [:a.size] do t := t + a[i]! * b[i]!
  return t

-- A word and its mirror image give the same pattern up to sign. Keep one of them.
private def distinct (words : Array Symbols) : Array Symbols :=
  words.foldl (fun kept w =>
    if kept.contains w || kept.contains (mirror w) then kept else kept.push w) #[]

/-- Determinant of an `n` by `n` integer matrix, stored row by row, by
    fraction-free elimination. Every division is exact. -/
private def det (matrix : Array Int) (n : Nat) : Int := Id.run do
  let mut a := matrix
  let mut sign : Int := 1
  let mut prev : Int := 1
  for k in [:n] do
    if a[k*n+k]! == 0 then
      let mut swap := n
      for i in [k+1:n] do
        if swap == n && a[i*n+k]! != 0 then swap := i
      if swap == n then return 0
      for j in [:n] do
        let held := a[k*n+j]!
        a := a.set! (k*n+j) a[swap*n+j]!
        a := a.set! (swap*n+j) held
      sign := -sign
    let pivot := a[k*n+k]!
    for i in [k+1:n] do
      for j in [k+1:n] do
        a := a.set! (i*n+j) ((a[i*n+j]! * pivot - a[i*n+k]! * a[k*n+j]!) / prev)
    prev := pivot
  return if n == 0 then 1 else sign * a[(n-1)*n+(n-1)]!

private def minor (g : Array Int) (n row col : Nat) : Array Int := Id.run do
  let mut m : Array Int := #[]
  for i in [:n] do
    if i != row then
      for j in [:n] do
        if j != col then m := m.push g[i*n+j]!
  return m

-- Entry (i, j) of the adjugate: the signed determinant with row j and column i removed.
private def adjugate (g : Array Int) (n : Nat) : Array Int := Id.run do
  let mut adj := Array.replicate (n*n) (0 : Int)
  for i in [:n] do
    for j in [:n] do
      let c := det (minor g n j i) (n-1)
      adj := adj.set! (i*n+j) (if (i + j) % 2 == 0 then c else -c)
  return adj

-- Present rule: signed agreement between positions, summed over every stored word.
private def agreement (words : Array Symbols) (n : Nat) : Array Int := Id.run do
  let mut m := Array.replicate (n*n) (0 : Int)
  for s in words do
    for i in [:n] do
      for j in [:n] do
        m := m.set! (i*n+j) (m[i*n+j]! + s[i]! * s[j]!)
  return m

private def overlaps (patterns : Array Symbols) : Array Int := Id.run do
  let k := patterns.size
  let mut g := Array.replicate (k*k) (0 : Int)
  for a in [:k] do
    for b in [:k] do
      g := g.set! (a*k+b) (dot patterns[a]! patterns[b]!)
  return g

-- Decorrelating rule: the projection onto the span of the stored patterns,
-- multiplied by the determinant of their overlap matrix so that every entry is
-- an integer. The determinant is positive exactly when the patterns are independent.
private def decorrelating (patterns : Array Symbols) (n : Nat) : Option (Array Int × Int) := do
  let k := patterns.size
  let gram := overlaps patterns
  let d := det gram k
  guard (d > 0)
  let adj := adjugate gram k
  let m := Id.run do
    let mut m := Array.replicate (n*n) (0 : Int)
    for a in [:k] do
      for b in [:k] do
        let weight := adj[a*k+b]!
        if weight != 0 then
          for i in [:n] do
            let left := weight * patterns[a]![i]!
            for j in [:n] do
              m := m.set! (i*n+j) (m[i*n+j]! + left * patterns[b]![j]!)
    return m
  return (m, d)

private def rowField (m : Array Int) (n : Nat) (x : Symbols) (j : Nat) : Int := Id.run do
  let mut h := 0
  for a in [:n] do
    if a != j then h := h + m[j*n+a]! * x[a]!
  return h

-- Asynchronous sign updates in index order until a full sweep changes nothing.
-- A zero field leaves a position as it is.
private def settle (m : Array Int) (n : Nat) (cue : Symbols) : Symbols := Id.run do
  let mut x := cue
  for _ in [:60] do
    let mut changed := false
    for j in [:n] do
      let h := rowField m n x j
      let s := if h > 0 then 1 else if h < 0 then -1 else x[j]!
      if s != x[j]! then
        x := x.set! j s
        changed := true
    if !changed then break
  return x

private def visibleDistance (cue word : Symbols) : Nat := Id.run do
  let mut d := 0
  for i in [:cue.size] do
    if cue[i]! != 0 && cue[i]! != word[i]! then d := d + 1
  return d

-- The stored word with the fewest disagreements on the visible positions. A tie is a miss.
private def nearestWord (words : Array Symbols) (cue : Symbols) : Option Nat := Id.run do
  let mut best := cue.size + 1
  let mut choice : Option Nat := none
  let mut tied := false
  for k in [:words.size] do
    let d := visibleDistance cue words[k]!
    if d < best then
      best := d
      choice := some k
      tied := false
    else if d == best then tied := true
  return if tied then none else choice

-- The first stored word that disagrees with the cue on exactly the stated number
-- of visible positions. The note argues that no method scores higher.
private def firstFitting (words : Array Symbols) (flips : Nat) (cue : Symbols) : Option Nat := Id.run do
  for k in [:words.size] do
    if visibleDistance cue words[k]! == flips then return some k
  return none

private def corrupt (w : Symbols) (flipped masked : Array Nat) : Symbols := Id.run do
  let mut c := w
  for p in flipped do c := c.set! p (-w[p]!)
  for p in masked do c := c.set! p 0
  return c

private structure Library where
  words : Array Symbols
  present : Array Int
  projected : Array Int

private def makeLibrary (words : Array Symbols) (n : Nat) : Option Library := do
  let (projected, _) ← decorrelating (distinct words) n
  return { words, present := agreement words n, projected }

/-- Exact-word hits of the four rows on the same cues. -/
structure Tally where
  cases : Nat := 0
  best : Nat := 0
  nearest : Nat := 0
  present : Nat := 0
  projected : Nat := 0

private def one (p : Bool) : Nat := if p then 1 else 0

private def score (lib : Library) (n flips target : Nat) (cue : Symbols) (t : Tally) : Tally :=
  let w := lib.words[target]!
  { cases := t.cases + 1
    best := t.best + one (firstFitting lib.words flips cue == some target)
    nearest := t.nearest + one (nearestWord lib.words cue == some target)
    present := t.present + one (settle lib.present n cue == w)
    projected := t.projected + one (settle lib.projected n cue == w) }

/-- Every subset of the listed positions with exactly `k` members, each once. -/
private def subsets : List Nat → Nat → List (List Nat)
  | _, 0 => [[]]
  | [], _ + 1 => []
  | x :: rest, k + 1 => (subsets rest k).map (x :: ·) ++ subsets rest (k + 1)

-- Every target, set of omissions and set of flips outside the omissions, each once.
private def allCues (lib : Library) (n flips masks : Nat) : Array (Nat × Symbols) := Id.run do
  let positions := List.range n
  let mut cues : Array (Nat × Symbols) := #[]
  for target in [:lib.words.size] do
    for masked in subsets positions masks do
      for flipped in subsets (positions.filter (!masked.contains ·)) flips do
        cues := cues.push (target, corrupt lib.words[target]! flipped.toArray masked.toArray)
  return cues

private def enumerate (lib : Library) (n flips masks : Nat) : Tally :=
  (allCues lib n flips masks).foldl (fun t (target, cue) => score lib n flips target cue t) {}

private def drawWord (gen : StdGen) (n : Nat) : Symbols × StdGen := Id.run do
  let mut w := Array.replicate n (1 : Int)
  let mut g := gen
  for i in [:n] do
    let (b, next) := randNat g 0 1
    g := next
    if b == 0 then w := w.set! i (-1)
  return (w, g)

-- With a mirror pair: one word, its mirror image, then further distinct words,
-- redrawing duplicates only, as the development libraries were generated.
private def drawLibrary (gen : StdGen) (n count : Nat) (withMirror : Bool) :
    Array Symbols × StdGen := Id.run do
  let mut g := gen
  let mut words : Array Symbols := #[]
  if withMirror then
    let (first, next) := drawWord g n
    g := next
    words := #[first, mirror first]
  for _ in [:100000] do
    if words.size >= count then break
    let (w, next) := drawWord g n
    g := next
    if !words.contains w then words := words.push w
  return (words, g)

-- The first `count` entries of a uniform shuffle of the positions.
private def drawPositions (gen : StdGen) (n count : Nat) : Array Nat × StdGen := Id.run do
  let mut order := Array.range n
  let mut g := gen
  for t in [:count] do
    let (j, next) := randNat g t (n - 1)
    g := next
    let held := order[t]!
    order := order.set! t order[j]!
    order := order.set! j held
  return (order.extract 0 count, g)

private structure Setting where
  bits : Nat
  words : Nat
  damage : Nat
  withMirror : Bool

-- Sampled study of one setting. Returns the tally and the number of libraries
-- left out because their patterns were not independent.
private def sample (s : Setting) (seed libraries cuesPerWord : Nat) : Tally × Nat := Id.run do
  let mut g := mkStdGen seed
  let mut t : Tally := {}
  let mut skipped := 0
  for _ in [:libraries] do
    let (words, afterWords) := drawLibrary g s.bits s.words s.withMirror
    g := afterWords
    match makeLibrary words s.bits with
    | none => skipped := skipped + 1
    | some lib =>
      for target in [:words.size] do
        for _ in [:cuesPerWord] do
          let (positions, next) := drawPositions g s.bits (2 * s.damage)
          g := next
          let cue := corrupt words[target]! (positions.extract 0 s.damage)
            (positions.extract s.damage (2 * s.damage))
          t := score lib s.bits s.damage target cue t
  return (t, skipped)

private def percent (hits cases : Nat) : String :=
  if cases == 0 then "undefined" else
  let n := (hits * 10000 + cases / 2) / cases
  let frac := n % 100
  s!"{n / 100}.{if frac < 10 then "0" else ""}{frac}%"

-- Difference of two rates in percentage points, from the same number of cases.
private def points (upper lower cases : Nat) : String :=
  if cases == 0 then "undefined" else
  let sign := if upper < lower then "-" else ""
  let gap := if upper < lower then lower - upper else upper - lower
  let n := (gap * 10000 + cases / 2) / cases
  let frac := n % 100
  s!"{sign}{n / 100}.{if frac < 10 then "0" else ""}{frac}"

private def rows (t : Tally) : String :=
  s!"cases {t.cases} | best possible {t.best} ({percent t.best t.cases}) | " ++
  s!"nearest word {t.nearest} ({percent t.nearest t.cases}) | " ++
  s!"Hopfield present rule {t.present} ({percent t.present t.cases}) | " ++
  s!"Hopfield decorrelating rule {t.projected} ({percent t.projected t.cases}) | " ++
  s!"room over present {points t.best t.present t.cases} | " ++
  s!"room over decorrelating {points t.best t.projected t.cases} | " ++
  s!"best possible over nearest word {points t.best t.nearest t.cases}"

#guard det #[2, 1, 1, 3] 2 == 5
#guard det #[1, 2, 3, 0, 1, 4, 5, 6, 0] 3 == 1
#guard det #[0, 1, 1, 0] 2 == -1
#guard det #[1, 2, 2, 4] 2 == 0
#guard adjugate #[2, 1, 1, 3] 2 == #[3, -1, -1, 2]
#guard (subsets [0, 1, 2, 3] 2).length == 6
#guard subsets [0, 1, 2] 3 == [[0, 1, 2]]
#guard points 3 1 4 == "50.00"
#guard points 1 3 4 == "-50.00"

private def check (p : Bool) (msg : String) : IO Unit :=
  unless p do throw (IO.userError msg)

private def controls : IO Unit := do
  -- YS-03: the original development library, enumerated in full, must give the
  -- counts recorded by the earlier executable.
  let original := #["0011010011110001", "1100101100001110", "0001101010100001",
    "0101000001110001"].map spins
  let some lib := makeLibrary original 16 | throw (IO.userError "expected independent patterns")
  let cues := allCues lib 16 2 2
  let t := cues.foldl (fun t (target, cue) => score lib 16 2 target cue t) {}
  check (t.cases == 43680) "enumeration has 43,680 cases"
  check (t.nearest == 41958) "nearest-word count equals the earlier reference"
  check (t.present == 27105) "present-rule count equals the earlier reference"
  check (t.projected == 39338) "decorrelating-rule count equals the earlier reference"
  -- YS-02: the best-possible decoder is right once for every distinct cue.
  let seen := cues.foldl (fun (s : Std.HashSet Symbols) (_, cue) => s.insert cue) {}
  check (t.best == seen.size) "best-possible hits equal the number of distinct cues"
  check (t.best >= t.nearest && t.best >= t.present && t.best >= t.projected)
    "no row exceeds the best-possible row"
  -- YS-04: at a larger size the scaled projection returns each stored pattern
  -- multiplied by the determinant of the overlap matrix.
  let (words, _) := drawLibrary (mkStdGen 20261213) 32 16 true
  let kept := distinct words
  check (kept.size == 15) "a word and its mirror image count once"
  let some (projected, d) := decorrelating kept 32
    | throw (IO.userError "expected independent patterns at 32 bits")
  check (kept.all fun s => (List.range 32).all fun i =>
    (List.range 32).foldl (fun acc j => acc + projected[i*32+j]! * s[j]!) 0 == d * s[i]!)
    "decorrelating rule reproduces every stored pattern at 32 bits"
  -- A library whose patterns are not independent has no decorrelating memory.
  let dependent := #["1111", "1110", "1101", "1100"].map spins
  check ((makeLibrary dependent 4).isNone) "dependent patterns are reported, not stored"
  -- YS-05: damaged positions are distinct and within range.
  let (positions, _) := drawPositions (mkStdGen 7) 16 8
  check (positions.size == 8 && positions.toList.eraseDups.length == 8 &&
    positions.all (· < 16)) "sampled positions are distinct"
  IO.println s!"Headroom controls passed; best possible on the original library: {t.best}/{t.cases}"

private def readWords (path : String) : IO (Array Symbols) := do
  let lines := ((← IO.FS.readFile path).splitOn "\n").map (·.dropSuffix "\r" |>.toString)
    |>.filter (!·.isEmpty)
  let some first := lines.head? | throw (IO.userError "expected at least one word")
  check (lines.eraseDups.length == lines.length && lines.all fun w =>
    w.length == first.length && w.toList.all fun c => c == '0' || c == '1')
    "expected distinct words of equal length over 0 and 1"
  return lines.toArray.map spins

private def enumerateFile (path : String) (damage : Nat) : IO Unit := do
  let words ← readWords path
  let n := words[0]!.size
  let some lib := makeLibrary words n | throw (IO.userError "stored patterns are not independent")
  IO.println s!"{path}: {words.size} words of {n} bits, {damage} flips and {damage} omissions, every case once"
  IO.println (rows (enumerate lib n damage damage))

private def settings : List Setting := Id.run do
  let mut all : List Setting := []
  for withMirror in [true, false] do
    for (bits, damages) in [(16, [2, 3, 4]), (32, [4, 6, 8])] do
      for words in [4, 8, 16] do
        for damage in damages do
          all := all ++ [Setting.mk bits words damage withMirror]
  return all

private def grid (seed libraries cuesPerWord : Nat) : IO Unit := do
  IO.println s!"Sampled study: seed {seed}, {libraries} libraries per setting, {cuesPerWord} cues per stored word"
  for (s, index) in settings.zipIdx do
    let (t, skipped) := sample s (seed + 1000 * index) libraries cuesPerWord
    let kind := if s.withMirror then "with mirror pair" else "no mirror pair"
    IO.println (s!"{s.bits} bits | {s.words} words | {s.damage}+{s.damage} damaged | {kind} | " ++
      s!"libraries left out {skipped} | " ++ rows t)

end RecallHeadroom

def main (args : List String) : IO UInt32 := do
  match args with
  | ["--check"] => RecallHeadroom.controls
  | ["--enumerate", library, damage] =>
    match damage.toNat? with
    | some d => RecallHeadroom.enumerateFile library d
    | none => IO.eprintln "DAMAGE must be a number"; return 2
  | ["--grid", seed, libraries, cues] =>
    match seed.toNat?, libraries.toNat?, cues.toNat? with
    | some s, some l, some c => RecallHeadroom.grid s l c
    | _, _, _ => IO.eprintln "SEED, LIBRARIES and CUES must be numbers"; return 2
  | _ =>
    IO.eprintln "Usage: recall-headroom --check | --enumerate WORDS DAMAGE | --grid SEED LIBRARIES CUES"
    return 2
  return 0
