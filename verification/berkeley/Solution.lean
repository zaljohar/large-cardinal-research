import Verify

set_option autoImplicit false
open Bk

-- D7. The exact closed tableau and semantic consequences.
theorem frozenProof : ZFProves Test.singleSentence :=
  by exact Bk.zf_proves_no_proto

theorem frozenEntails : ZFEntails Test.singleSentence :=
  by exact Bk.zf_entails_no_proto

theorem frozenComplete (φ : Formula Empty) : ZFProves φ ↔ ZFEntails φ :=
  by exact Bk.zf_completeness φ

theorem frozenSound (φ : Formula Empty) : ZFProves φ → ZFEntails φ :=
  by exact Bk.ZFProves.sound

-- D1-D3. Arbitrary membership structures, assignments and scheme inputs.
section
variable {V α : Type} [Membership V V]

theorem frozenFinite : Bk.Audit.FinZF V ↔ ModelsZFAxioms V :=
  by exact Bk.Audit.finite_iff_ZF

theorem frozenModels : ModelsZFAxioms V ↔ ModelsZF V :=
  by exact Bk.modelsZFAxioms_iff

theorem frozenSeparation (φ : Formula (Option α)) (v : α → V) :
    (ZFFormula.separation φ).holds v ↔
      ∀ a : V, ∃ b : V, ∀ x, x ∈ b ↔ x ∈ a ∧ φ.holds (extendEnv v x) :=
  by exact Bk.ZFFormula.holds_separation φ v

theorem frozenReplacement (φ : Formula (Option (Option α))) (v : α → V) :
    (ZFFormula.replacement φ).holds v ↔
      ∀ a : V, (∀ x, x ∈ a → ∃ y, ∀ z, φ.holds (extendEnv (extendEnv v x) z) ↔ z = y) →
        ∃ b : V, ∀ y, y ∈ b ↔ ∃ x, x ∈ a ∧ φ.holds (extendEnv (extendEnv v x) y) :=
  by exact Bk.ZFFormula.holds_replacement φ v

-- D4. One domain and membership relation throughout.
theorem frozenProto (m : ModelsZFAxioms V) :
    letI := m.modelsZF.interface
    ¬ ∃ δ : V, ProtoBerkeley δ :=
  by exact Bk.ModelsZFAxioms.no_proto m

theorem frozenBerkeley (m : ModelsZFAxioms V) :
    letI := m.modelsZF.interface
    ¬ ∃ δ : V, BerkeleyCardinal δ :=
  by exact Bk.ModelsZFAxioms.no_berkeley m

theorem frozenClub (m : ModelsZFAxioms V) :
    letI := m.modelsZF.interface
    ¬ ∃ δ : V, ClubBerkeley δ :=
  by exact Bk.ModelsZFAxioms.no_club m
end

section
variable {V : Type} [ZF V]

theorem frozenMeaning (v : Empty → V) :
    Test.singleSentence.holds v ↔ ∀ δ : V, ¬ WeakProto δ :=
  by exact Bk.Test.single_meaning v

theorem frozenFiniteProto (d : V) :
    Bk.Audit.ProtoWith Bk.Audit.FinElementary d ↔ ProtoBerkeley d :=
  by exact Bk.Audit.finite_iff_proto

-- D5. Internal induction and recursion on the model's own omega.
theorem frozenInduction (p : V → Prop) (dp : D₁ p)
    (h0 : p ∅) (hs : ∀ n, n ∈ omega V → p n → p (succ n)) :
    ∀ n, n ∈ omega V → p n :=
  by exact Bk.omega_induction p dp h0 hs

theorem frozenRecursion (x n : V) (f : V → V) (df : T₁ f) (hn : n ∈ omega V) :
    app (omegaRec x f) (succ n) = f (app (omegaRec x f) n) :=
  by exact Bk.omegaRec_succ df hn
end
