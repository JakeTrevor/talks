#import "@preview/curryst:0.6.0" as cr
#import "@preview/typewind:0.2.0"
#import "@preview/physica:0.9.8": bra, ket
#import "@preview/fletcher:0.6.0" as fl


#import "@preview/touying:0.7.4": *
#import themes.simple: *

#show: simple-theme.with(aspect-ratio: "16-9")

#show raw.where(block: true): it => {
  show "=>": _ => sym.arrow.r.double.long
  show "->": _ => sym.arrow.long
  show "<=": _ => sym.lt.eq
  it
}

#let hidden = _ => []
#let hom = fl.edge.with(in-math: true)

#set math.vec(delim: "[")
#set math.mat(delim: "[")

#let isWeakerThan = (
  eq: sym.subset.eq.sq,
)
#let isWeakerThan = sym.subset.sq

#let isSubsumedBy = (
  eq: sym.prec.eq,
)
#let isSubsumedBy = sym.prec

#show math.equation: it => {
  show "@": it => sym.plus.o
  it
}
#let iso = sym.tilde.equiv

#let title = [Plug and Play]
#let subtitle = [Modular Semantics for Quantum Programming Languages]
#let abstract = [
  The semantics of quantum programming languages can be formalised in many ways. These
  different semantic styles have different analytical properties, and are sometimes
  capable of expressing different things. Often, a language must be given a semantics in
  some relatively more complex terms, because of the inclusion of a particular feature
  (e.g. measurement).

  In this talk, I will present some in-progress work on modularising the semantics of
  quantum programming languages. This allows us to define the semantics of different
  fragments of a language in different terms, and bring the fragments together in a way
  that retains the semantic structure. Doing so can provide material benefits: for
  example, providing simple decision procedures for the equivalence of some programs, even
  when the semantics given to the language would require a much more complex approach.
  This is based off of some ongoing work mechanising the semantics in the Lean theorem
  prover.
]

#title-slide()[
  = #title
  == #subtitle\

  Jacob Trevor\
  j.trevor.1\@research.gla.ac.uk

  School of Computing Science, University of Glasgow, Glasgow\

  #align(center)[https://github.com/jaketrevor/qpl-semantics]
]

// #slide[
//   (A mercenary introduction to)
//   = Quantum
// ]

// == State vectors

// - 1-qubit quantum states are modelled generically by state vectors:

// $
//   ket(psi) = vec(alpha, beta)\
//   alpha, beta in CC\
//   "such that" |alpha|^2 + |beta|^2 = 1
// $

// - $alpha, beta$ are the _amplitudes_ of the state, and dictate the measurement statistics

// == Gates

// - Gate application can be modelled as matrix-vector mutiplicaiton

// $
//   X = mat(0, 1; 1, 0)
// $

// $
//   X ket(psi) = mat(0, 1; 1, 0) vec(alpha, beta) = vec(beta, alpha)
// $

// - Gates are (unitary) matrices

// == Measurement

// - When we measure a qubit, there are two possible outcomes:
//   - $ket(0)$ with probability $|alpha|^2$
//   - $ket(1)$ with probability $|beta|^2$

// - There's no way to represent this as a single state vector

// - State vectors alone are not a good representation for computation involving measurement

// == Density Operators
// - Alternative (more powerful) representation
// - Given a state vector $ket(psi)$, we can turn it into a density operator:
// $
//   ket(psi)bra(psi)
// $
// - i.e. we take the outer product of $ket(psi)$ with itself

// $
//   vec(alpha, beta) mat(overline(alpha), overline(beta)) = mat(
//     alpha overline(alpha), alpha overline(beta);
//     beta overline(alpha), beta overline(beta)
//   )
// $
// #pause
// #align(center)[*The diagonal entries are measurement probabilities*]

// == CPTP maps
// - State vectors are mutated by gate matrices
// - Density operators are mutated by quantum channels
// - Essentially, functions on density operators
// $
//   epsilon : rho -> rho
// $

// - Not just any function;
// - channels are *completely positive trace preserving maps*


// == Choi
// - We can represent channels in a number of different ways;
// - In this talk, I will treat them as _functions_
// #pause
// - In reality, *Choi matrices* are the relevant semantic domain for programs with
//   measurement
//   - Written $X_epsilon$
//   - A single large matrix that represents the channel
//   - An $n$-bit Choi matrix is $2^(4n)$ vs $2^(2n)$ for a gate
// - But I won't go into detail on how it's constructed



= A Tale of Two Semantics



== Gate Matrix (GM) Semantics
Consider the following program snippet:

```
X 0; X 0
```

What does this program _mean?_

#pause
#alternatives[
  - Apply the $X$ gate
  - To qubit 0
  - Twice
][$
  cal(G)_N [|-|] &:" "? -> CC^(2^N times 2^N) \
  cal(G)_N [| G #h(0.2em) arrow(q) |] &= pi_N^(-1) arrow(q) dot arrow.t^N G dot pi_N arrow(q)\
  cal(G)_N [|a ; b |] &= cal(G)_N [| b |] dot cal(G)_N [| a |]
$][$
                  cal(G)_N [|-|] & :" "? -> CC^(2^N times 2^N) \
  cal(G)_1 [| #raw("X 0; X 0")|] & = mat(delim: "[", 1, 0; 0, 1)
$]

#speaker-note[
  - We can consider the semantics of such a program on a fixed bitwidth computer
    - (call the bitdwith $N$)

  - We need an operator that _lifts_ gates to the correct size ($arrow.t$)
    - (padding out on the right)

  - and one which permutes the qubits around so the targets are in order on the left
    ($pi_N$)
    - This operates on _partial permutations_

  - With a little wrote calculation, we see the example above is the identity matrix
    - Hopefully, not surprising.
]

== Advantages of GM Semantics:

- Relatively simple to define (See above)
- Easy(ish) to explain
- Analytically, very nice:
  - Constructive, decidable equality
  - Directly compare matrices; $2^(2n)$ comparisons

== A (slightly) more complicated program

```
X 0;
X 0;
Meas 0
```

#pause

- We can't give this a GM semantics - we need something _stronger_
#pause
- Give a semantics as a CPTP map
  - i.e. a function on density operators

== CPTP Map Semantics

$
  cal(D)_N [|-|] &:" " ? -> rho_N -> rho_N\
  cal(D)_N [|a ; b |] &= cal(D)_N [| b |] compose cal(D)_N [| a |]\
  cal(D)_N [| G #h(0.2em) arrow(q) |] &= "let" G' := pi_N^(-1) arrow(q) dot arrow.t^N G dot pi_N arrow(q)'\
  & "    in" lambda rho. G' rho G'^dagger\
  cal(D)_N [|#raw("Meas q")|] &= lambda rho . sum_(i in "t", "f") P_i rho P_i^dagger
$

== Comparison

*CPTP Map semantics are a little less nice*
- $2^(2n)$ vs $2^(4n)$ comparisons i.e. quadratic slowdown
- harder to mechanise

*But!*
- We can handle programs with measurement
#pause
*A tale as old as time:* to handle more complicated languages, we need more complicated
semantics

== The baby and the bathwater

- Do we have to give up the nice analytic properties of our simple semantics to be able to
  work in more expressive languages?

#pause

I say: No!

- Cut the language up into _features_\*
- Give each some semantics
- Define a way to _glue_ features together
- In a way that lets us derive the semantics of the result

\* we'll define this in a moment

= Fragments and Feature sets

== Language Features

Take a look at this program again:

```
X 0;
X 0;
Meas 0
```

#pause
Two distinct parts:
- `Meas 0` requires CPTP map ($cal(D)$) semantics... #pause
- but `X 0` can be given GM ($cal(G)$) semantics

#pause

*Idea:* Cut this language up into "little languages"

== Prior work

- What follows is essentially a specialisation of Wouter Swierstra's _Data types a la
  Carte_ @dtalc
- Since I am mechanising it, a bit of extra trickery required to make the typechecker
  happy
  - i.e. containers
- This rough ideas was presented in _Generic Datatypes a la Carte_
  @keuchelGenericDatatypesCarte2013
- and Jonas Maier's 2025 Masters Thesis (_Logical Relations a la Carte_) @lralc

== Features

- A language _feature_ is meant to capture "doing one kind of thing"
#pause
So:

Unitary App ($U$) = { $G#h(0.2em) arrow(q)$ }\
Effectful Measurement ($M$) = { $"Meas" q$ }\
Sequencing (Seq) = { \_ ; \_}
#pause

- Each feature becomes a _container_

== Containers in 30 seconds

- Think of a container as consisting of:
1. A constant part
2. A number of holes
#pause
- The "extension of a container into $Y$" tells you how to fill the holes with $Y$s
  - This is a _functor_
#pause
- We are interested in extending the container into more copies of itself...
#pause
- Called the fixed point of a container

== Constant Data
```lean
-- α the type of matrix entries
-- i the bitdwidth of the circuit

inductive uData i α  where
  | app : (h_size : n <= i) -- proof the gate fits
        -> Gate n α         -- the gate to apply
        -> PartialPerm n i  -- the list of targets
        -> uData i α

inductive mData i (α : Type) where
  | meas : Fin i -> mData i α
```

== Containers

```lean
-- Command D n = "A command with constant data D and n holes"
abbrev Command (data : Type) (arity : Nat) : Container
  := {shape := data, pos := fun _ => Fin arity}


def U := Command uData 0
def M := Command mData 0

def Seq := Command Unit 2 -- sequence two commands
```

== Key idea

- We can add feature containers together by taking their _coproduct_ ($plus.o$)
  - The result is another container
- Our AST is now the _fixed point_ of some container

#pause

e.g. the AST of circuit, the language of our second example, can be defined as:
$
  "Circuit" := mu("Seq" @ U @ M)
$

= Semantics = Algebra

== Algebra

- Given a functor $F: cal(C) -> cal(C)$
- An algebra for $F$ is a pair:
$
  (A : cal(C), alpha : F A -> A)
$

#pause

- $A$ is called the carrier
  - think 'set of values'
#pause
- $alpha$ is called the action
  - take expressions $F A$ to values $A$
  - i.e. $alpha$ = evaluation

== Initial Algebra

- Part of what it means for a functor to have a least fixed point is that it has an
  _initial algebra_
#hidden[
  - Every fixpoint generates an algebra
  - The initial algebra (when it exists) has a unique homomorphism into every other
  - i.e. there's a function into every other fixpoint
  - making the one involved with the initial algebra "least"
]

$ (mu F : cal(C), " in" : F (mu F) -> mu F) $
#pause

- An initial algebra lets us define the fold function:

$ "fold" : (alpha : F A -> A) -> (mu F -> A) $

#pause

- $"fold" alpha$ is the unique homomorphism from the initial algebra to $(A, alpha)$

== Semantics = Algebra

- (Collections of) features are containers $C$
- The AST of the resulting language is $mu C$ #pause ($= mu (C."ext")$)
  - (Recall: ext is a functor!)
#pause
- A semantics for $C$ in $cal(X)$ is a function $cal(X)[|-|] : mu C -> cal(X)$
#pause
- As we saw, we can define this by giving $alpha : C."ext" cal(X) -> cal(X)$
  - $alpha$ is the action of an $F$-algebra
#pause

#align(center)[*Semantics for $mu C$ in $cal(X)$ = Model of signature $C."ext"$ in
$cal(X)$*]

== Coproduct models

- If $A$ and $B$ have semantics in the $cal(X)$,
- We can derive an $cal(X)$ model their coproduct too:

#align(center)[
  #cr.prooftree(
    cr.rule(
      [$alpha : A."ext" cal(X) -> cal(X)$],
      [$beta : B."ext" cal(X) -> cal(X)$],
      [$iota[alpha, beta] : (A @ B)."ext" cal(X) -> cal(X)$],
    ),
  )
]

- See Lean for details

#hidden[
  = Subsumption

  == Subsumption

  - Even with a finite collection of features, there's an infinite variety of feature sets
    - $A, A @ A, A @ A @ A, ...$
  - It's also clear that $A$ is somehow inside $A @ B$
    - e.g. {`X 0; X 0`} is inside {`X 0; X 0; M 0`}
  - How do we formalise this notion?

  == Subsumption

  A language _subsumes_ another if there's a semantics preserving transformation from one
  to the other

  $
    A prec.eq[cal(X)] B <=> exists (f : A -> B). cal(X)[|x|] = cal(X)[|f x|]
  $

  #pause

  When the semantics in question is obvious, I'll omit the $[cal(X)]$ e.g.

  $
    A prec.eq B
  $

  == Isomorphisms

  - If there's a semantics preserving function in both directions, then the languages can
    express _exactly the same things_
  - i.e. they are isomorphic (w.r.t. their semantics)
  - We write
  $
    A iso B <=> A prec.eq B and B prec.eq A
  $
  #pause
  - If $A prec.eq B$ but not $B prec.eq A$ then we write $A prec B$
  - intuitively, B can express things A cannot

  == Normal form lemmas

  $
    (1) mu A isSubsumedBy.eq mu (A @ B) && (2) mu (A @ A) isSubsumedBy.eq mu A \ \
    & (3) mu (A @ B) isSubsumedBy.eq mu (B @ A)
  $

  #pause

  - (1) and (2) say $mu A iso mu (A @ A)$
    - Need only consider $mu A$; $mu (A @ A)$ &c. are equivalent
  - (3) gives us $mu (A @ B) iso mu (B @ A)$ #pause
  - Together, these give us a normal form for feature sets
    - Distinct features only
    - "Lexicographic" ordering

  == Embedding lemma
  $
    (1) mu A isSubsumedBy.eq mu (A @ B)
  $

  - *Intuition:* There's an obvious way to embed $A$ into a larger feature set
  #pause
  - *Implication:* Programs in smaller feature sets are valid in larger ones
    - i.e. _syntactic subsumption_
  #pause
  - *Reminder:* $prec.eq$ means we have a SPF from $mu A$ to $mu (A @ B)$
    - So for any program in $mu A$, we can generate the matching program in $mu (A @ B)$
    - e.g. $"emb"_(U @ M) { - }_U$ embed the program "$-$" in $U$ into $U @ M$

  == Aside:
  - I've omitted the proof for these, but there's a verified version in lean
  - the proofs aren't particularly hard or interesting.
]

== Summary so far:

- We can cut a language up into fragments
- We can add the fragments together as we wish
- So long as they all have semantics in the same terms, we can derive semantics the larger
  products

#pause

#align(center)[*What if I don't want to give semantics in the same terms all the time?*]

= Semantic strength

== Semantic strength

*Fact:* If you give me a gate, I can give you a CPTP map:

$
  & e : && "Gate" N && -> rho_N -> rho_N \
  & e   && G        && = lambda rho." "( G) rho ( G^dagger) \
$

#pause

- $cal(D)_N$ is derivable from $cal(G)_N$, so $cal(G)_N$ is weaker than $cal(D)_N$
  ($cal(G)_N isWeakerThan.eq cal(D)_N$)
- Note $cal(G)_N isWeakerThan.eq cal(D)_N$ is the same way around as the type of $e$

- $e$ is the _embedding function_

#pause
#align(center)[*Can we leverage this somehow?*]

== Strengthening

- If a language has a semantics in $cal(X)$,
- and $cal(X) isWeakerThan.eq cal(Y)$,
- then we can use $e$ to _derive_ the semantics in $cal(Y)$

$
  cal(Y)[|-|] = e compose cal(X)[|-|]
$

#pause

#align(center)[
  *Prove things are equal in $cal(X)$, by congruence also equal in
  $cal(Y)$*\

  Lift judgements from simple domains to more complex ones!

]

== Strengthening in practise

- Coproduct models are formed from other models, not folds
  - $"fold" iota[alpha, beta] != iota ["fold" alpha, "fold" beta]$
- So we need a model in each domain ($alpha, beta$)
- These need to be compatible - i.e. this diagram must commute:

#figure[#fl.diagram(
  spacing: 3cm,
  $
    & mu F
    hom("dr", "->", label: "fold" beta)
    hom("dl", "->", label: "fold" alpha, label-side: #left) \
    cal(X)
    hom("rr", "->", label: e)
    && cal(Y)
  $,
)]

== Which works if $e$ is a homomorphism:

#figure[#fl.diagram(
  spacing: 2cm,
  $
    F (mu F)
    hom("rr", "->", F ("fold" beta))
    hom("dr", "->", label: F ("fold" alpha))
    hom("ddd", "->", label: "in") &                       & F cal(Y)
                                                            hom("dl", "<-", label: F e, label-side: #right)
                                                            hom("ddd", "->", beta) \
                                  & F cal(X)
                                    hom("d", "->", alpha) \
                                  & cal(X) \
    mu F
    hom("ur", "-->", "fold" alpha)
    hom("rr", "-->", "fold" beta) &                       &     cal(Y)
                                                                hom("ul", "<-", e)
  $,
)]

==

#align(center)[*Question: When are algebras homomorphic?*]

== Deriving models:

- We might hope that given a model in the weaker domain, we could derive one in the
  stronger domain (or vice versa)
#pause
- Unfortunately, this is a not possible in general.
#pause
- There is one big exception to this: _Terminal features_ #pause
  - i.e. features with no holes/subterms
#pause
- Terminal features essentially pick out a set of constants in the domain.
#pause
- It's easy to lift these --- just use the embedding function

#pause

#align(center)[*But, in general, you have to give a model in each domain you want to deal
with*]

== Preservation of compatibility:

- Given a pair of features $F, G$,
- a pair of domains, one weaker than the other $e : cal(X) -> cal(Y)$.
//
- and a model for each feature in each domain i.e.

#grid(
  columns: (1fr, 1fr),
  inset: 3pt,
  $ alpha_F : F."ext" cal(X) -> cal(X) $, $ alpha_G : G."ext" cal(X) -> cal(X) $,
  $ beta_F : F."ext" cal(Y) -> cal(Y) $, $ beta_G : G."ext" cal(Y) -> cal(Y) $,
)
- We can form two coproduct models:

$
  iota[alpha_F, alpha_G ] : (F @ G)."ext" cal(X) -> cal(X) & quad quad quad &
  iota[beta_F, beta_G ] : (F @ G)."ext" cal(Y) -> cal(Y)
$

== Preservation of compatibility (continued)

- If the input models are compatible:

#grid(
  columns: (1fr, 1fr),
  inset: 3pt,
  $ beta_F compose F."ext" e = e compose alpha_F $,
  $ beta_G compose G."ext" e = e compose alpha_G $,
)
- So are the output models:
$
  iota[beta_F, beta_G ] compose (F @ G)."ext" e & = e compose iota[alpha_F, alpha_G ]
$

#pause

#align(center)[*So, composing features doesn't break equality judgement lifting*]

== Concretely

- If I know that $cal(G)_N [|{#raw("X 0; X 0")}_U|]$ = $cal(G)_N [| {}_U |]$
  - where ${}$ is the empty program
  - prove easily by calculating the matrix representation of each side #pause
- Then I know that $cal(D)_N [|{#raw("X 0; X 0")}_U|]$ = $cal(D)_N [| {}_U |]$ #pause
- And I can then conclude that
$cal(D)_N [|"emb"_(U plus.o M){ #raw("X 0; X 0")}_U |]$ =
$cal(D)_N [| "emb"_(U plus.o M) {}_U |]$ #pause
- And thus show that $cal(D)_N [| {#raw("X 0; X 0; M 0")}_(U plus.o M)|]$ =
  $cal(D)_N [| {#raw("M 0")}_(U plus.o M) |]$
- Without ever having to look at a CPTP map!

Verifying certain kinds of program rewriting is now trivial!

= Future work & Conclusions

== Onwards

- A few definitions still use `sorry`
#pause
- There's an obvious generalisation of the theory to _indexed containers_
  - Let us handle more complicated grammars (modularly)
#pause
- Next Stop: Hybrid languages
  - Semantics becomes much more interesting when classical co-processing is involved
  - This work justifies 'ignoring' the classical part, when convenient
  - Dynamic qubit allocation is of particular interest


== Applications

- Clear applications to _program optimisation_
  - Every equivalence between two programs induces a SPF
  - If this SPF is an "improvement"
  - It's a verified optimisation
  - Valid even in more complex languages
  - See last slide of previous section for an example
  - Can we mechanise/automate the generation of such functions?

== That's all folks

*Lean code repository (including a paper draft):*\
https://github.com/jaketrevor/qpl-semantics


*Contact me:*\
J.Trevor.1\@research.gla.ac.uk

=== Any Questions?

#pagebreak()

#bibliography("refs.bib")

