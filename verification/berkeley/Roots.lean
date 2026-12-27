import LeanExport.Basic

open Lean

-- Preserve string and natural-number name components, including macro scopes.
def pieces : Name → List Json
  | .anonymous => []
  | .str p s => pieces p ++ [toJson s]
  | .num p n => pieces p ++ [toJson n]

def main : IO Unit := do
  initSearchPath (← findSysroot)
  let env ← importModules #[{ module := `Verify }] {}
  let mut roots : Array Name := #[]
  let mut modules : Array Name := #[]
  let file ← IO.FS.Handle.mk "evidence/module-roots.jsonl" .write
  let expected : List String := ["Action","Agenda","Arena","Axioms","Candidates","Compilation","Conclusion","Control","Countermodel","Def","DefTac","Derivation","Embeddings","Escape","FiniteNames","FirstOrder","Fragment","Ketonen","KetonenBase","Landings","LocalRows","Lower","Models","Omega","Ordinal","Rank","Recursion","Responses","Saturation","Sentence","Sets","Single","Tableau","Thin","ThinHeights","TransitiveHull","TwoMaps","Upper","Verify"]
  for m in env.header.moduleNames, d in env.header.moduleData do
    unless expected.contains m.toString do continue
    modules := modules.push m
    for ci in d.constants do
      let kind := if ci.isUnsafe then "unsafe" else if ci.isPartial then "partial" else "safe"
      file.putStrLn (Json.compress (Json.mkObj [
        ("module", toJson m.toString), ("name", toJson (pieces ci.name)),
        ("kind", toJson kind), ("theorem", toJson ci.isTheorem),
        ("internal", toJson ci.name.isInternal)]))
      if !ci.isUnsafe && !ci.isPartial then
        roots := roots.push ci.name
  file.flush
  unless modules.size == 39 && !roots.isEmpty do
    throw <| IO.userError s!"Unexpected module inventory {modules.size}"
  IO.FS.writeFile "evidence/modules.txt" (String.join (modules.toList.map fun m => m.toString ++ "\n"))
  LeanExport.dumpEnv env (some roots.toList)
