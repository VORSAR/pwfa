import Std

/-!
# Which binary word lies deepest under an error-driven memory?

The [experiment page](../../docs/experiments/one-run-recall-with-error-driven-learning.md)
records this diagnostic as DI-01. It was written after the development runs were known. It repeats
the frozen training rule of that page in whole numbers and then compares the depth of the
four stored words with the depth of every one of the 65,536 binary words. The depth of a
word is the sum of its sixteen readings. Nothing here runs the oscillator, and the
calculation selects nothing.
-/

namespace DeepestWord

private def signs (word : String) : Array Int :=
  word.toList.toArray.map fun c => if c == '1' then 1 else -1

private def reading (links s : Array Int) (k : Nat) : Int := Id.run do
  let mut field := 0
  for l in [:16] do
    if l != k then field := field + links[k*16+l]! * s[l]!
  return s[k]! * field

private def depth (links s : Array Int) : Int :=
  (List.range 16).foldl (fun t k => t + reading links s k) 0

-- The frozen rule: test all positions against the memory before the episode, then let
-- every position that is not held take one learning step. No margin is the open gate.
private def train (words : List String) (margin : Option Int) : Array Int × Bool := Id.run do
  let mut links := Array.replicate 256 (0 : Int)
  for _ in [:100000] do
    let mut learned := false
    for word in words do
      let s := signs word
      let notHeld := (List.range 16).filter fun k => match margin with
        | some m => reading links s k <= m
        | none => true
      for k in notHeld do
        learned := true
        for l in [:16] do
          if l != k then
            links := links.modify (k*16+l) (· + s[k]! * s[l]!)
            links := links.modify (l*16+k) (· + s[k]! * s[l]!)
    if !learned then return (links, true)
    if margin.isNone then return (links, true)
  return (links, false)

private def wordOf (n : Nat) : String :=
  String.ofList ((List.range 16).map fun i => if (n >>> (15 - i)) % 2 == 1 then '1' else '0')

private def distance (a b : String) : Nat :=
  (a.toList.zip b.toList).countP fun (x, y) => x != y

private def check (p : Bool) (msg : String) : IO Unit :=
  unless p do throw (IO.userError msg)

-- One stored word is the deepest word of its own memory together with its mirror image,
-- and an open gate over one word gives every position thirty.
private def controls : IO Unit := do
  let word := "0011010011110001"
  let (links, ended) := train [word] none
  check (ended && depth links (signs word) == 480) "one word under the open gate"
  let deeper := (List.range 65536).countP fun n => depth links (signs (wordOf n)) >= 480
  check (deeper == 2 && wordOf 13553 == word) "one stored word and its mirror image lie deepest"
  IO.println "Deepest-word controls passed"

private def report (words : List String) : IO Unit := do
  for (label, margin) in [("present", none), ("margin 8", some 8), ("margin 4096", some (4096 : Int))] do
    let (links, ended) := train words margin
    let stored := words.map fun w => depth links (signs w)
    let most := stored.foldl max stored.head!
    let mut top := most
    let mut best := words.filter fun w => depth links (signs w) == most
    let mut deeper := 0
    for n in [:65536] do
      let w := wordOf n
      let d := depth links (signs w)
      if d > most then deeper := deeper + 1
      if d > top then
        top := d
        best := [w]
      else if d == top && !best.contains w then best := best ++ [w]
    let near := best.map fun w => (words.map (distance w)).foldl min 16
    IO.println s!"{label}: training ended {ended}; stored depths {stored}; deepest {top} at {best} ({near} bits from the nearest stored word); binary words deeper than every stored word: {deeper}"

end DeepestWord

def main (args : List String) : IO UInt32 := do
  match args with
  | ["--check"] => DeepestWord.controls
  | [library] =>
    let words := ((← IO.FS.readFile library).splitOn "\n").filter (!·.isEmpty)
    DeepestWord.report words
  | _ =>
    IO.eprintln "Usage: deepest-word --check | WORDS"
    return 2
  return 0
