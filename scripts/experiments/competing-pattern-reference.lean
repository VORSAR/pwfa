import Std

/-!
# Static references and tallies for the competing-patterns experiment

The [frozen protocol](../../docs/experiments/one-run-recall-with-competing-patterns.md)
asks for a classical reference that works from the same stored information as the
competing memory: a dense associative memory on sixteen signs in which each stored
word pulls every position with its overlap raised to a power, with the complementary
pair counted twice. Review finding PC-04 requires that count, and PC-09 requires the
reference beside every arm. The rows with the pair counted once repeat the
[earlier executable](memory-rule-reference.lean) and exist only to check this one
against the [storage note](../../docs/research/storage-rules-for-recall.md). Every
decoder here uses integer arithmetic and never runs the phase solver. The tallies read
targets and corruption labels, so they belong on the evaluation side with the
[scorer](recall-scoring.lean). The [primary endpoint](../../docs/decisions/ADR-122.md)
counts whole words, and ties or unresolved positions count as misses.
-/

namespace CompetingPatternReference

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

-- Present rule: signed agreement between positions, summed over all four words.
private def agreement (patterns : List (Array Int)) : Array Int := Id.run do
  let mut m := Array.replicate (bits*bits) (0 : Int)
  for s in patterns do
    for i in [:bits] do
      for j in [:bits] do
        m := m.set! (i*bits+j) (m[i*bits+j]! + s[i]! * s[j]!)
  return m

private def rowField (m x : Array Int) (j : Nat) : Int := Id.run do
  let mut h := 0
  for a in [:bits] do
    if a != j then h := h + m[j*bits+a]! * x[a]!
  return h

-- Dense associative memory: every pattern in the list pulls position `j` with
-- its overlap on the other positions raised to the power, keeping the sign of
-- the overlap. A pattern listed twice is counted twice.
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

private def presented (target labels : String) : String :=
  String.ofList ((target.toList.zip labels.toList).map fun (c, l) =>
    if l == 'M' then '?' else if l == 'F' then (if c == '1' then '0' else '1') else c)

#guard distinct ["01", "10", "11", "01"] == ["01", "11"]
#guard presented "0101" ".FM." == "00?1"
#guard corrupt "0000" 0 1 2 3 == "??11"
#guard nearest ["0000", "1111"] "?010" == "0000"
#guard nearest ["0000", "1111"] "?01?" == "????????????????"

private def check (p : Bool) (msg : String) : IO Unit :=
  unless p do throw (IO.userError msg)

private def powers : List Nat := [1, 2, 3, 5]

-- The rows, in the order they are printed. The dense rows count the pair twice
-- first and once afterwards.
private def decoders (words : List String) : List (String × (String → String)) :=
  let all := words.map spins
  let kept := (distinct words).map spins
  [("Nearest stored word", nearest words),
   ("Hopfield network, present pair memory", settle (rowField (agreement all)))] ++
  (powers.map fun p =>
    (s!"Dense associative memory, power {p}, pair counted twice", settle (patternField all p))) ++
  (powers.map fun p =>
    (s!"Dense associative memory, power {p}, pair counted once", settle (patternField kept p)))

private def holdsAll (words : List String) (decode : String → String) : Bool :=
  words.all fun w => decode w == w

private def controls : IO Unit := do
  let library := ["0011010011110001", "1100101100001110", "0001101010100001", "0101000001110001"]
  let all := library.map spins
  let kept := (distinct library).map spins
  check (all.length == 4 && kept.length == 3) "a word and its mirror image count once when asked"
  -- PC-04: at power one, counting the pair twice is the present pair memory and
  -- counting it once is the pair memory of the three distinct patterns.
  let samples := [corrupt "0001101010100001" 0 5 9 14, corrupt "1100101100001110" 3 4 7 12,
    "0101000001110001", "????????????????"]
  for cue in samples do
    let x := spins cue
    check ((List.range bits).all fun j =>
      patternField all 1 x j == rowField (agreement all) x j &&
      patternField kept 1 x j == rowField (agreement kept) x j)
      "power one equals the pair memory"
  -- The pair counted twice doubles its term: with one word and its mirror image
  -- the field is twice the field of the word alone, at every power.
  let pair := [spins "0011010011110001", spins "1100101100001110"]
  let x := spins (corrupt "0011010011110001" 1 2 3 4)
  check (powers.all fun p => (List.range bits).all fun j =>
    patternField pair p x j == 2 * patternField [pair[0]!] p x j) "a mirror image doubles the pull"
  -- A known overlap. Against 0000000000000000 the cue 1100000000000000 agrees
  -- on 14 of the other positions of position 0 and disagrees on one, so the
  -- overlap is 13. For position 2 it is 13 - 2 = 11. The stored sign is -1.
  let zero := [spins "0000000000000000"]
  let y := spins "1100000000000000"
  check (patternField zero 3 y 0 == -(13^3 : Int) && patternField zero 3 y 2 == -(11^3 : Int) &&
    patternField zero 2 y 0 == -(13^2 : Int) && patternField zero 1 y 0 == -13) "powered overlap"
  -- A negative overlap keeps its sign at an even power: the mirror image of the
  -- stored word pulls every position toward the mirror image.
  let ones := spins "1111111111111111"
  check (patternField zero 2 ones 0 == (15^2 : Int) && patternField zero 3 ones 0 == (15^3 : Int))
    "sign of a negative overlap"
  let table := decoders library
  let held := table.map fun (name, decode) => (name, holdsAll library decode)
  check (held.lookup "Hopfield network, present pair memory" == some false)
    "the present rule loses a stored word of this library"
  check (held.lookup "Dense associative memory, power 1, pair counted twice" == some false)
    "power one with the pair counted twice is the present rule"
  check (held.lookup "Dense associative memory, power 3, pair counted once" == some true)
    "the earlier pattern memory holds all four words"
  IO.println "Competing-pattern reference controls passed"

private def readLines (path : String) : IO (List String) := do
  return ((← IO.FS.readFile path).splitOn "\n").map (·.dropSuffix "\r" |>.toString)
    |>.filter (!·.isEmpty)

private def wordOK (w : String) (allowUnresolved : Bool) : Bool :=
  w.length == bits && w.toList.all fun c => c == '0' || c == '1' || (allowUnresolved && c == '?')

private def readWords (path : String) : IO (List String) := do
  let words ← readLines path
  check (words.length == 4 && words.eraseDups.length == 4 && words.all (wordOK · false))
    "expected four distinct 16-bit words"
  return words

private def percent (hits cases : Nat) : String :=
  let n := (hits * 10000 + cases / 2) / cases
  let frac := n % 100
  s!"{n / 100}.{if frac < 10 then "0" else ""}{frac}%"

-- Every target, unordered pair of omissions and unordered pair of flips outside
-- the omissions, each counted once.
private def enumerate (words : List String) : IO Unit := do
  let table := decoders words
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

private structure Scheduled where
  id : String
  target : String
  labels : String

private def readSchedule (path : String) : IO (List Scheduled) := do
  let mut rows := #[]
  for row in ← readLines path do
    let [id, target, labels] := row.splitOn "\t"
      | throw (IO.userError "expected ID, target and labels")
    check (wordOK target false && labels.length == bits &&
      labels.toList.all fun l => l == '.' || l == 'F' || l == 'M') "invalid schedule row"
    rows := rows.push ⟨id, target, labels⟩
  let ids := rows.toList.map (·.id)
  check (ids.eraseDups.length == ids.length) "duplicate cue ID in the schedule"
  return rows.toList

-- One decoded word per ID. A failed run has no word and scores no bit.
private def readPredictions (path : String) : IO (List (String × String)) := do
  let mut rows := #[]
  for row in ← readLines path do
    let [id, "40", word] := row.splitOn "\t"
      | throw (IO.userError "expected ID, endpoint 40 and decoded word")
    check (word == "FAILED" || wordOK word true) "invalid decoded word"
    rows := rows.push (id, word)
  let ids := rows.toList.map Prod.fst
  check (ids.eraseDups.length == ids.length) "duplicate cue ID in the predictions"
  return rows.toList

private def roster (words : List String) (scheduleFile : String) : IO Unit := do
  let schedule ← readSchedule scheduleFile
  for (name, decode) in decoders words do
    let missed := schedule.filter fun row => decode (presented row.target row.labels) != row.target
    IO.println s!"{name}: {schedule.length - missed.length}/{schedule.length}; missed {missed.map (·.id)}"

-- Count the positions with a given corruption label that decode as the target.
private def correctAt (row : Scheduled) (decoded : String) (label : Char) : Nat × Nat :=
  let positions := (row.target.toList.zip (row.labels.toList.zip decoded.toList)).filter
    fun (_, l, _) => l == label
  (positions.countP fun (t, _, d) => t == d, positions.length)

#guard correctAt ⟨"a", "0101", ".FM."⟩ "0111" '.' == (2, 2)
#guard correctAt ⟨"a", "0101", ".FM."⟩ "0111" 'F' == (1, 1)
#guard correctAt ⟨"a", "0101", ".FM."⟩ "0111" 'M' == (0, 1)
#guard correctAt ⟨"a", "0101", ".FM."⟩ "0?11" 'F' == (0, 1)

-- PC-07: evaluation side only. An absent or failed prediction earns nothing,
-- and a word with an unresolved position is not complete.
private def tally (words : List String) (scheduleFile predictionFile : String) : IO Unit := do
  let schedule ← readSchedule scheduleFile
  let predictions ← readPredictions predictionFile
  check (predictions.all fun (id, _) => schedule.any (·.id == id)) "unscheduled cue in the predictions"
  let blank := String.ofList (List.replicate bits '?')
  let mut exact := 0
  let mut complete := 0
  let mut kept := (0, 0)
  let mut flips := (0, 0)
  let mut omitted := (0, 0)
  let mut perWord := Array.replicate words.length (0, 0)
  for row in schedule do
    let found := predictions.lookup row.id
    let decoded := match found with
      | some w => if w == "FAILED" then blank else w
      | none => blank
    if !decoded.toList.contains '?' then complete := complete + 1
    if decoded == row.target then exact := exact + 1
    let add (a b : Nat × Nat) := (a.1 + b.1, a.2 + b.2)
    kept := add kept (correctAt row decoded '.')
    flips := add flips (correctAt row decoded 'F')
    omitted := add omitted (correctAt row decoded 'M')
    match words.idxOf? row.target with
    | some k => perWord := perWord.modify k fun (h, n) => (if decoded == row.target then h+1 else h, n+1)
    | none => pure ()
  IO.println s!"Exact words / scheduled cues: {exact}/{schedule.length}"
  IO.println s!"Coverage: {complete}/{schedule.length}"
  IO.println s!"Initially correct bits retained: {kept.1}/{kept.2}"
  IO.println s!"Flips corrected: {flips.1}/{flips.2}"
  IO.println s!"Omitted bits recovered: {omitted.1}/{omitted.2}"
  IO.println s!"Exact words per stored word: {perWord.toList.map fun (h, n) => s!"{h}/{n}"}"

private def hamming (a b : String) : Nat :=
  (a.toList.zip b.toList).countP fun (x, y) => x != y

-- The four clean probes carry the IDs word-1 to word-4 in file order.
private def tallyClean (words : List String) (predictionFile : String) : IO Unit := do
  let predictions ← readPredictions predictionFile
  let mut held := 0
  let mut lost := #[]
  for (w, k) in words.zipIdx do
    let decoded := (predictions.lookup s!"word-{k+1}").getD "FAILED"
    if decoded == w then held := held + 1
    else
      let same := (words.zipIdx.filter fun (v, _) => v == decoded).map fun (_, i) => s!"word {i+1}"
      let note := if decoded == "FAILED" then "failed"
        else s!"{hamming decoded w} positions differ" ++
          (if same.isEmpty then "" else s!", equals stored {same}")
      lost := lost.push s!"word-{k+1} decoded as {decoded} ({note})"
  IO.println s!"Exact clean probes: {held}/{words.length}"
  for line in lost do IO.println line

-- Cue IDs exact in the second file and not in the first, and the reverse.
private def paired (scheduleFile controlFile armFile : String) : IO Unit := do
  let schedule ← readSchedule scheduleFile
  let control ← readPredictions controlFile
  let arm ← readPredictions armFile
  let hit (p : List (String × String)) (row : Scheduled) := p.lookup row.id == some row.target
  let gained := schedule.filter fun row => hit arm row && !hit control row
  let lost := schedule.filter fun row => hit control row && !hit arm row
  let both := schedule.filter fun row => hit control row && hit arm row
  IO.println s!"Exact in both: {both.length}"
  IO.println s!"Gained against the control: {gained.map (·.id)}"
  IO.println s!"Lost against the control: {lost.map (·.id)}"

-- Every symbol that differs between two prediction files, by cue and position.
private def differences (firstFile secondFile : String) : IO Unit := do
  let first ← readPredictions firstFile
  let second ← readPredictions secondFile
  check (first.map Prod.fst == second.map Prod.fst) "the two files list different cue IDs"
  let mut count := 0
  for ((id, a), (_, b)) in first.zip second do
    if a.length != b.length then
      count := count + bits
      IO.println s!"{id}: {a} against {b}"
    else
      for ((x, y), position) in (a.toList.zip b.toList).zipIdx do
        if x != y then
          count := count + 1
          IO.println s!"{id} position {position+1}: {x} against {y}"
  IO.println s!"Differing symbols: {count}"

-- A weight as printed by the simulator, in millionths.
private def millionths (s : String) : Option Nat :=
  match s.splitOn "." with
  | [whole, fraction] =>
    if fraction.length == 6 then (whole ++ fraction).toNat? else none
  | _ => none

#guard millionths "0.250000" == some 250000
#guard millionths "1.000000" == some 1000000
#guard millionths "0.25" == none

private def decimal (n : Nat) : String :=
  let fraction := toString (n % 1000000)
  s!"{n / 1000000}.{String.ofList (List.replicate (6 - fraction.length) '0')}{fraction}"

#guard decimal 250000 == "0.250000"
#guard decimal 1000001 == "1.000001"

-- The weight on the pattern of a word: its own episode and, if the mirror image
-- is stored as well, that episode too.
private def patternWeight (words : List String) (weights : List Nat) (word : String) : Nat :=
  ((words.zip weights).filter fun (w, _) => w == word || w == opposite word).foldl (· + ·.2) 0

#guard patternWeight ["01", "10", "11"] [1, 2, 4] "01" == 3
#guard patternWeight ["01", "10", "11"] [1, 2, 4] "11" == 4

-- The diagnostics fixed in advance, joined with the targets on the evaluation
-- side. Each row holds the cue ID, the decoded word at t = 30 and at t = 40,
-- the four weights at release and the four weights at t = 40.
private def diagnostics (words : List String) (scheduleFile diagnosticsFile : String) : IO Unit := do
  let schedule ← readSchedule scheduleFile
  let mut unsettled := #[]
  let mut leadsAtRelease := 0
  let mut leadsAtEnd := 0
  let mut sumAtRelease := 0
  let mut sumAtEnd := 0
  let mut offTotal := 0
  let mut rows := 0
  for line in ← readLines diagnosticsFile do
    let fields := line.splitOn "\t"
    check (fields.length == 11) "expected ID, two decoded words and eight weights"
    let id := fields[0]!
    let some row := schedule.find? (·.id == id) | throw (IO.userError s!"unscheduled cue '{id}'")
    let some weights := (fields.drop 3).mapM millionths | throw (IO.userError "invalid weight")
    if fields[1]! != fields[2]! then unsettled := unsettled.push id
    let leads (ws : List Nat) : Bool :=
      let own := patternWeight words ws row.target
      words.all fun w => w == row.target || w == opposite row.target || patternWeight words ws w < own
    let released := weights.take 4
    let final := weights.drop 4
    -- PC-03: the four weights add up to one. Each is printed to six decimals,
    -- so a sum may be off by a few millionths.
    for ws in [released, final] do
      let total := ws.foldl (· + ·) 0
      let off := if total > 1000000 then total - 1000000 else 1000000 - total
      if off > offTotal then offTotal := off
    if leads released then leadsAtRelease := leadsAtRelease + 1
    if leads final then leadsAtEnd := leadsAtEnd + 1
    sumAtRelease := sumAtRelease + patternWeight words released row.target
    sumAtEnd := sumAtEnd + patternWeight words final row.target
    rows := rows + 1
  check (rows == schedule.length && rows > 0) "expected one diagnostics row per scheduled cue"
  IO.println s!"Decoded word changed between t=30 and t=40: {unsettled.toList}"
  IO.println s!"Target's pattern holds the largest weight at release: {leadsAtRelease}/{rows}"
  IO.println s!"Target's pattern holds the largest weight at t=40: {leadsAtEnd}/{rows}"
  IO.println s!"Mean weight on the target's pattern at release: {decimal (sumAtRelease / rows)}"
  IO.println s!"Mean weight on the target's pattern at t=40: {decimal (sumAtEnd / rows)}"
  IO.println s!"Largest departure of four recorded weights from a sum of one: {offTotal} millionths"

end CompetingPatternReference

def main (args : List String) : IO UInt32 := do
  match args with
  | ["--check"] => CompetingPatternReference.controls
  | ["--enumerate", library] =>
    CompetingPatternReference.enumerate (← CompetingPatternReference.readWords library)
  | ["--roster", library, schedule] =>
    CompetingPatternReference.roster (← CompetingPatternReference.readWords library) schedule
  | ["--tally", library, schedule, predictions] =>
    CompetingPatternReference.tally (← CompetingPatternReference.readWords library) schedule predictions
  | ["--tally-clean", library, predictions] =>
    CompetingPatternReference.tallyClean (← CompetingPatternReference.readWords library) predictions
  | ["--paired", schedule, control, arm] =>
    CompetingPatternReference.paired schedule control arm
  | ["--differences", first, second] =>
    CompetingPatternReference.differences first second
  | ["--diagnostics", library, schedule, notes] =>
    CompetingPatternReference.diagnostics (← CompetingPatternReference.readWords library) schedule notes
  | _ =>
    IO.eprintln "Usage: competing-pattern-reference --check | --enumerate WORDS | --roster WORDS SCHEDULE"
    IO.eprintln "       competing-pattern-reference --tally WORDS SCHEDULE PREDICTIONS"
    IO.eprintln "       competing-pattern-reference --tally-clean WORDS CLEAN_PREDICTIONS"
    IO.eprintln "       competing-pattern-reference --paired SCHEDULE CONTROL ARM"
    IO.eprintln "       competing-pattern-reference --differences FIRST SECOND"
    IO.eprintln "       competing-pattern-reference --diagnostics WORDS SCHEDULE DIAGNOSTICS"
    return 2
  return 0
