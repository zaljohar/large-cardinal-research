import Solution

set_option autoImplicit false
open Bk

-- D1. Cases are exhaustive even when the set of variable names is infinite.
theorem languageAudit {α : Type} (φ : Formula α) :
    (∃ i j, φ = Formula.eq i j) ∨ (∃ i j, φ = Formula.mem i j) ∨
    (∃ a, φ = Formula.neg a) ∨ (∃ a b, φ = Formula.and a b) ∨
    (∃ a, φ = Formula.all a) := by
  cases φ with
  | eq i j => exact .inl ⟨i,j,rfl⟩
  | mem i j => exact .inr (.inl ⟨i,j,rfl⟩)
  | neg a => exact .inr (.inr (.inl ⟨a,rfl⟩))
  | and a b => exact .inr (.inr (.inr (.inl ⟨a,b,rfl⟩)))
  | all a => exact .inr (.inr (.inr (.inr ⟨a,rfl⟩)))

section
variable {V α : Type} [Membership V V]

theorem quantifierAudit (a : Formula (Option α)) (v : α → V) :
    (Formula.all a).holds v ↔ ∀ x : V, a.holds (extendEnv v x) := by
  simp only [Formula.holds]

-- D2. List every constructor explicitly. Adding a new axiom breaks this proof.
theorem axiomAudit {φ : Formula α} (h : ZFAxiom φ) :
    φ = ZFFormula.extensionality ∨ φ = ZFFormula.empty ∨
    φ = ZFFormula.pair ∨ φ = ZFFormula.union ∨ φ = ZFFormula.power ∨
    φ = ZFFormula.infinity ∨ φ = ZFFormula.foundation ∨
    (∃ p, φ = ZFFormula.separation p) ∨ ∃ p, φ = ZFFormula.replacement p := by
  cases h with
  | extensionality => exact Or.inl rfl
  | empty => right; left; rfl
  | pair => right; right; left; rfl
  | union => right; right; right; left; rfl
  | power => right; right; right; right; left; rfl
  | infinity => right; right; right; right; right; left; rfl
  | foundation => right; right; right; right; right; right; left; rfl
  | separation p => right; right; right; right; right; right; right; left; exact ⟨p,rfl⟩
  | replacement p => right; right; right; right; right; right; right; right; exact ⟨p,rfl⟩

-- D3. Instantiate both schemes over every choice of names and assignment.
theorem separationAudit (m : ModelsZFAxioms V) (φ : Formula (Option α)) (v : α → V) :
    ∀ a : V, ∃ b : V, ∀ x, x ∈ b ↔ x ∈ a ∧ φ.holds (extendEnv v x) :=
  (frozenSeparation φ v).mp (m _ (.separation φ) v)

theorem replacementAudit (m : ModelsZFAxioms V)
    (φ : Formula (Option (Option α))) (v : α → V) :
    ∀ a : V, (∀ x, x ∈ a → ∃ y, ∀ z, φ.holds (extendEnv (extendEnv v x) z) ↔ z = y) →
      ∃ b : V, ∀ y, y ∈ b ↔ ∃ x, x ∈ a ∧ φ.holds (extendEnv (extendEnv v x) y) :=
  (frozenReplacement φ v).mp (m _ (.replacement φ) v)

-- D4. Expand the map, domain, formula tests, and critical point on the same V.
theorem embeddingAudit (m : ModelsZFAxioms V) :
    letI := m.modelsZF.interface
    ¬ ∃ δ : V, Bk.Ord δ ∧ ∀ M : V, TransSet M → δ ∈ M →
      ∃ j c : V, (IsFun j M M ∧ ∀ {ι : Type} (φ : Formula ι) (v : ι → V),
        (∀ i, v i ∈ M) → (φ.sat M v ↔ φ.sat M (fun i => app j (v i)))) ∧
        (Ord c ∧ app j c ≠ c ∧ ∀ x, x ∈ c → app j x = x) ∧ c ∈ δ :=
  frozenProto m
end

-- D5. The zero equation complements the frozen induction and successor rules.
theorem zeroAudit {V : Type} [ZF V] (x : V) (f : V → V) (df : T₁ f) :
    app (omegaRec x f) ∅ = x :=
  Bk.omegaRec_zero df

-- D7. Unfold the closed sentence and tableau, then apply soundness.
theorem tableauAudit :
    Tableau.Closed [((Formula.all ((Test.protoF none).neg)).ren (Empty.elim : Empty → Nat)).neg] :=
  frozenProof

theorem meaningAudit :
    ∀ (V : Type) [Membership V V], ModelsZFAxioms V →
      (Formula.all ((Test.protoF none).neg)).holds (Empty.elim : Empty → V) :=
  frozenSound Test.singleSentence tableauAudit

-- D6. The driver checks every report, including all frozen wrappers.
#print axioms languageAudit
#print axioms quantifierAudit
#print axioms axiomAudit
#print axioms separationAudit
#print axioms replacementAudit
#print axioms embeddingAudit
#print axioms zeroAudit
#print axioms tableauAudit
#print axioms meaningAudit
#print axioms frozenProof
#print axioms frozenEntails
#print axioms frozenComplete
#print axioms frozenSound
#print axioms frozenFinite
#print axioms frozenModels
#print axioms frozenSeparation
#print axioms frozenReplacement
#print axioms frozenProto
#print axioms frozenBerkeley
#print axioms frozenClub
#print axioms frozenMeaning
#print axioms frozenFiniteProto
#print axioms frozenInduction
#print axioms frozenRecursion
