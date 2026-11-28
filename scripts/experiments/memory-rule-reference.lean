import Std

/-!
# Static references for different ways of storing the four words

The [research note](../../docs/research/storage-rules-for-recall.md) scopes these
calculations and records the review findings ST-01 through ST-04. Every decoder here
works on sixteen signed symbols with integer arithmetic and never runs the phase
solver. The [earlier references](pair-memory-reference.lean) fix the present pair
memory and the nearest-word row. The [primary endpoint](../../docs/decisions/ADR-122.md)
counts whole words, and ties or unresolved positions count as misses.
-/

namespace MemoryRuleReference

private def bits := 16

-- A presented 1 is +1, a presented 0 is -1 and an omitted position is 0.
private def spins (s : String) : Array Int :=
  s.toList.toArray.map fun c => if c == '1' then 1 else if c == '0' then -1 else 0

private def render (x : Array Int) : String :=
  String.ofList (x.toList.map fun v => if v > 0 then '1' else if v < 0 then '0' else '?')

private def opposite (w : String) : String := w.map fun c => if c == '0' then '1' else '0'

-- A word and its mirror image give the same pattern up to sign. Keep one of them.
private def distinct (words : List String) : List String :=
  words.foldl (fun kept w => if kept.contains w || kept.contains (opposite w) then kept
    else kept ++ [w]) []

private def dot (a b : Array Int) : Int := Id.run do
  let mut t := 0
  for i in [:bits] do t := t + a[i]! * b[i]!
  return t

-- Present rule: signed agreement between positions, summed over all four words.
private def agreement (patterns : List (Array Int)) : Array Int := Id.run do
  let mut m := Array.replicate (bits*bits) (0 : Int)
  for s in patterns do
    for i in [:bits] do
      for j in [:bits] do
        m := m.set! (i*bits+j) (m[i*bits+j]! + s[i]! * s[j]!)
  return m

private def without (xs : List α) (i : Nat) : List α :=
  (xs.zipIdx.filter fun (_, k) => k != i).map Prod.fst

-- Determinant by expansion along the first row. The matrices here are at most 4 by 4.
private partial def det : List (List Int) → Int
  | [] => 1
  | row :: rest =>
    (row.zipIdx.map fun (v, j) =>
      (if j % 2 == 0 then v else -v) * det (rest.map fun r => without r j)).foldl (· + ·) 0

-- Entry (i, j) of the adjugate: the signed determinant with row j and column i removed.
private def adjugate (g : List (List Int)) : List (List Int) :=
  (List.range g.length).map fun i => (List.range g.length).map fun j =>
    (if (i + j) % 2 == 0 then 1 else -1) * det ((without g j).map fun r => without r i)

-- Decorrelating rule: the projection onto the span of the stored patterns,
-- multiplied by the determinant of their overlap matrix so that every entry is
-- an integer. The determinant is positive when the patterns are independent.
private def decorrelating (patterns : List (Array Int)) : Option (Array Int) := do
  let gram := patterns.map fun a => patterns.map fun b => dot a b
  guard (det gram > 0)
  let adj := adjugate gram
  let mut m := Array.replicate (bits*bits) (0 : Int)
  for (a, row) in patterns.zip adj do
    for (b, weight) in patterns.zip row do
      for i in [:bits] do
        for j in [:bits] do
          m := m.set! (i*bits+j) (m[i*bits+j]! + weight * a[i]! * b[j]!)
  return m

private def rowField (m x : Array Int) (j : Nat) : Int := Id.run do
  let mut h := 0
  for a in [:bits] do
    if a != j then h := h + m[j*bits+a]! * x[a]!
  return h

-- Error-driven rule: go through the words in order and strengthen the links of a
-- position only while that position is not yet held with the stated margin.
private def errorDriven (patterns : List (Array Int)) (margin : Int) : Array Int := Id.run do
  let mut m := Array.replicate (bits*bits) (0 : Int)
  for _ in [:2000] do
    let mut settled := true
    for s in patterns do
      for i in [:bits] do
        if s[i]! * rowField m s i <= margin then
          settled := false
          for j in [:bits] do
            if j != i then
              let step := s[i]! * s[j]!
              m := m.set! (i*bits+j) (m[i*bits+j]! + step)
              m := m.set! (j*bits+i) (m[j*bits+i]! + step)
    if settled then break
  return m

-- Pattern memory: each stored pattern keeps its own overlap with the other
-- positions, and its say grows as that overlap to the given odd-like power.
-- Power one is the pair memory with one share per distinct pattern.
private def patternField (patterns : List (Array Int)) (power : Nat) (x : Array Int)
    (j : Nat) : Int := Id.run do
  let mut h := 0
  for s in patterns do
    let mut overlap : Int := 0
    for a in [:bits] do
      if a != j then overlap := overlap + s[a]! * x[a]!
    let size := overlap.natAbs ^ power
    h := h + (if overlap < 0 then -(size : Int) else (size : Int)) * s[j]!
  return h

-- Asynchronous sign updates in index order until a full sweep changes nothing.
-- A zero field leaves a position as it is.
private def settle (field : Array Int → Nat → Int) (cue : String) : String := Id.run do
  let mut x := spins cue
  for _ in [:60] do
    let mut changed := false
    for j in [:bits] do
      let h := field x j
      let s := if h > 0 then 1 else if h < 0 then -1 else x[j]!
      if s != x[j]! then
        x := x.set! j s
        changed := true
    if !changed then break
  return render x

private def visibleDistance (cue word : String) : Nat :=
  (cue.toList.zip word.toList).countP fun (c, b) => c != '?' && c != b

private def nearest (words : List String) (cue : String) : String := Id.run do
  let distances := words.map fun w => (w, visibleDistance cue w)
  let some best := (distances.map Prod.snd).min? | return render (Array.replicate bits 0)
  match distances.filter (·.2 == best) with
  | [(w, _)] => return w
  | _ => return render (Array.replicate bits 0)

private def corrupt (w : String) (m1 m2 f1 f2 : Nat) : String :=
  String.ofList (w.toList.zipIdx.map fun (c, i) =>
    if i == m1 || i == m2 then '?'
    else if i == f1 || i == f2 then (if c == '1' then '0' else '1') else c)

#guard det [[2, 1], [1, 3]] == 5
#guard adjugate [[2, 1], [1, 3]] == [[3, -1], [-1, 2]]
#guard det [[1, 2, 3], [0, 1, 4], [5, 6, 0]] == 1
#guard distinct ["01", "10", "11", "01"] == ["01", "11"]
#guard without [1, 2, 3] 1 == [1, 3]

private def check (p : Bool) (msg : String) : IO Unit :=
  unless p do throw (IO.userError msg)

private def decoders (words : List String) : IO (List (String × (String → String))) := do
  let all := words.map spins
  let kept := (distinct words).map spins
  let some projected := decorrelating kept
    | throw (IO.userError "stored patterns are not independent")
  let present := agreement all
  let driven1 := errorDriven all 1
  let driven8 := errorDriven all 8
  return [
    ("Nearest stored word", nearest words),
    ("Pair memory, present rule", settle (rowField present)),
    ("Pair memory, decorrelating rule", settle (rowField projected)),
    ("Pair memory, error-driven rule, margin 1", settle (rowField driven1)),
    ("Pair memory, error-driven rule, margin 8", settle (rowField driven8)),
    ("Pattern memory, power 2", settle (patternField kept 2)),
    ("Pattern memory, power 3", settle (patternField kept 3)),
    ("Pattern memory, power 5", settle (patternField kept 5))]

-- Is every stored word left unchanged by a decoder when presented clean?
private def holdsAll (words : List String) (decode : String → String) : Bool :=
  words.all fun w => decode w == w

private def controls : IO Unit := do
  let library := ["0011010011110001", "1100101100001110", "0001101010100001", "0101000001110001"]
  let kept := (distinct library).map spins
  check (kept.length == 3) "a word and its mirror image count once"
  let some projected := decorrelating kept | throw (IO.userError "expected independent patterns")
  let gram := kept.map fun a => kept.map fun b => dot a b
  -- The scaled projection returns each stored pattern multiplied by the determinant.
  check (kept.all fun s => (List.range bits).all fun i =>
    (List.range bits).foldl (fun t j => t + projected[i*bits+j]! * s[j]!) 0 == det gram * s[i]!)
    "decorrelating rule reproduces every stored pattern"
  let table ← decoders library
  let held := table.map fun (name, decode) => (name, holdsAll library decode)
  check (held.lookup "Pair memory, decorrelating rule" == some true) "decorrelating rule holds all four words"
  check (held.lookup "Pair memory, error-driven rule, margin 1" == some true) "error-driven rule holds all four words"
  check (held.lookup "Pattern memory, power 3" == some true) "pattern memory holds all four words"
  -- The present rule does not hold the fourth word of this library.
  check (held.lookup "Pair memory, present rule" == some false) "present rule loses a stored word here"
  -- Power one of the pattern memory is the agreement matrix of the distinct patterns.
  let x := spins (corrupt "0001101010100001" 0 5 9 14)
  check ((List.range bits).all fun j => patternField kept 1 x j == rowField (agreement kept) x j)
    "pattern memory at power one equals the pair memory"
  IO.println "Storage-rule controls passed"

private def readLines (path : String) : IO (List String) := do
  return ((← IO.FS.readFile path).splitOn "\n").map (·.dropSuffix "\r" |>.toString)
    |>.filter (!·.isEmpty)

private def readWords (path : String) : IO (List String) := do
  let words ← readLines path
  check (words.length == 4 && words.eraseDups.length == 4 &&
    words.all fun w => w.length == bits && w.toList.all fun c => c == '0' || c == '1')
    "expected four distinct 16-bit words"
  return words

private def percent (hits cases : Nat) : String :=
  let n := (hits * 10000 + cases / 2) / cases
  let frac := n % 100
  s!"{n / 100}.{if frac < 10 then "0" else ""}{frac}%"

-- Every target, unordered pair of omissions and unordered pair of flips outside
-- the omissions, each counted once.
private def enumerate (words : List String) : IO Unit := do
  let table ← decoders words
  let mut hits := Array.replicate (table.length * 4) 0
  let mut cases := 0
  for (w, k) in words.zipIdx do
    for m1 in [:bits] do
      for m2 in [m1+1:bits] do
        for f1 in [:bits] do
          for f2 in [f1+1:bits] do
            if f1 == m1 || f1 == m2 || f2 == m1 || f2 == m2 then continue
            let cue := corrupt w m1 m2 f1 f2
            cases := cases + 1
            for ((_, decode), d) in table.zipIdx do
              if decode cue == w then hits := hits.modify (d*4+k) (· + 1)
  IO.println s!"Target-labelled cases: {cases}"
  for ((name, decode), d) in table.zipIdx do
    let row := (List.range 4).map fun k => hits[d*4+k]!
    let all := row.foldl (· + ·) 0
    IO.println s!"{name}: {all}/{cases} ({percent all cases}); per word {row}; holds all clean words: {holdsAll words decode}"

private def roster (words : List String) (scheduleFile : String) : IO Unit := do
  let table ← decoders words
  let mut hits := Array.replicate table.length 0
  let mut rows := 0
  for row in ← readLines scheduleFile do
    let [_, target, labels] := row.splitOn "\t" | throw (IO.userError "expected ID, target and labels")
    let cue := String.ofList ((target.toList.zip labels.toList).map fun (c, l) =>
      if l == 'M' then '?' else if l == 'F' then (if c == '1' then '0' else '1') else c)
    rows := rows + 1
    for ((_, decode), d) in table.zipIdx do
      if decode cue == target then hits := hits.modify d (· + 1)
  for ((name, _), d) in table.zipIdx do
    IO.println s!"{name}: {hits[d]!}/{rows}"

end MemoryRuleReference

def main (args : List String) : IO UInt32 := do
  match args with
  | ["--check"] => MemoryRuleReference.controls
  | ["--enumerate", library] =>
    MemoryRuleReference.enumerate (← MemoryRuleReference.readWords library)
  | ["--roster", library, schedule] =>
    MemoryRuleReference.roster (← MemoryRuleReference.readWords library) schedule
  | _ =>
    IO.eprintln "Usage: memory-rule-reference --check | --enumerate WORDS | --roster WORDS SCHEDULE"
    return 2
  return 0
