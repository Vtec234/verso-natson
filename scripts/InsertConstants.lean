import Lake.Util.Version

/-!
Inserts `import $MOD` headers and `{docstring $NAME}` directives into `CarlesonBlueprint.lean`
for all constants read from `constant-lists/$TOOLCHAIN.txt`,
where `$TOOLCHAIN` is the latest version less than or equal to that in `lean-toolchain`
for which such a file exists.

Usage (from the repository root): `lean --run scripts/InsertConstants.lean`
-/

def constantListsDir : System.FilePath := "constant-lists" / "leanprover"
def targetLean : System.FilePath := "CarlesonBlueprint.lean"

open Lake

def findConstantList (version : ToolchainVer) : IO System.FilePath := do
  let mut best : Option (ToolchainVer × System.FilePath) := none
  for entry in ← constantListsDir.readDir do
    unless entry.fileName.endsWith ".txt" do continue
    let ver := ToolchainVer.ofString <|
      "leanprover/" ++ (entry.fileName.dropSuffix ".txt").toString
    if (best.map (·.1)).all (· < ver) && ver ≤ version then
      best := some (ver, entry.path)
  match best with
  | some (ver, path) =>
    if ver != version then
      IO.eprintln s!"note: constant list for toolchain '{version}' not found, falling back to latest constant list '{path}'"
    return path
  | none =>
    throw <| IO.userError s!"no constant list for toolchain '{version}' found"

/-- Parses a constant-list line `$MOD | $NAME` into `(mod, name)`. -/
def parseListLine (line : String) : IO (String × String) :=
  match line.splitOn " | " with
  | [mod, name] => pure (mod.trimAscii.toString, name.trimAscii.toString)
  | _ => throw <| IO.userError s!"cannot parse constant-list line '{line}' (expected '$MOD | $NAME')"

def main : IO UInt32 := do
  let some version ← ToolchainVer.ofDir? "." |
    IO.eprintln "could not parse toolchain version in ./lean-toolchain"
    return 1
  let listFile ← findConstantList version
  let lines ← IO.FS.Stream.ofHandle (← IO.FS.Handle.mk listFile .read) |>.lines
  let entries ← Array.toList <$> lines.mapM parseListLine
  let content ← IO.FS.readFile targetLean
  if (content.splitOn "\n{docstring ").length > 1 then
    throw <| IO.userError s!"{targetLean} already contains `\{docstring ...}` directives (constants already inserted?)"
  let mut seenMods : Array String := #[]
  let mut imports := ""
  for (mod, _) in entries do
    unless seenMods.contains mod do
      seenMods := seenMods.push mod
      imports := imports ++ s!"import {mod}\n"
  let body := if content.endsWith "\n" then content else content ++ "\n"
  let directives := String.join <| entries.map fun (_, name) => s!"\n\{docstring {name}}\n"
  IO.FS.writeFile targetLean (imports ++ body ++ directives)
  IO.println s!"{targetLean}: inserted {entries.length} constants from {listFile}"
  return 0
