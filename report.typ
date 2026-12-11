// =====================================================================
//  Cryptographic Computing -- Project Report Template (Typst version)
//  Aarhus University
//
//  PAGE LIMIT: 10 pages, excluding title page, references and appendices.
//  (everything needed to understand your work must be in the main text.)
//
//  Compile with:   typst compile report.typ
//  or live:        typst watch report.typ
//
//  Do not change the font size or margins.
// =====================================================================

// ---------- Document metadata ----------
#let title = [A study of the FRI protocol soundness]
#let authors = (
  [Diego Barbieri],
)
#let date = [Project Group 9, Cryptographic Computing, Aarhus University]

#set document(title: "Project Title: A Concise and Informative Description")

// ---------- Page layout (do not change) ----------
#set page(paper: "a4", margin: 2.5cm, numbering: none)
#set text(size: 11pt, font: "New Computer Modern", lang: "en", region: "us")
#set par(
  justify: true,
  first-line-indent: 1.5em,
  leading: 0.55em,
  spacing: 0.65em,
)
#set heading(numbering: "1.1")
#show heading: set block(above: 1.4em, below: 1em)
#set list(indent: 0.6em)
#set enum(indent: 0.6em)

// ---------- Colours (match the LaTeX hyperref setup) ----------
#let linkcolor = rgb(0, 0, 153)     // blue!60!black
#let citecolor = rgb(0, 102, 0)     // green!40!black
#let funccolor = rgb(140, 40, 40)
#let protcolor = rgb(30, 70, 140)
#let notecolor = rgb(102, 102, 102) // gray!60!black

#show link: set text(fill: linkcolor)
#show cite: set text(fill: citecolor)

// ---------- Code listings ----------
#show raw.where(block: true): set raw(tab-size: 2)
#show raw.where(block: true): it => {
  // line numbers only for code blocks, not inline `code`
  show raw.line: l => {
    box(width: 1.5em, align(right, text(size: 6pt, fill: gray, str(l.number))))
    h(0.6em)
    l.body
  }
  block(width: 100%, stroke: 0.4pt, inset: 6pt, breakable: true, text(
    size: 9pt,
    it,
  ))
}

// =====================================================================
//  Numbering helpers: environments are numbered "section.n" and the
//  counter resets at every top-level section (like [section] in LaTeX).
// =====================================================================
#let appendix-mode = state("appendix", false)

#let env-number(kind, loc) = {
  let sec = counter(heading).at(loc).first()
  let n = counter(figure.where(kind: kind)).at(loc).first()
  let sec-str = if appendix-mode.at(loc) { numbering("A", sec) } else {
    str(sec)
  }
  sec-str + "." + str(n)
}

#let env-kinds = ("thm", "functionality", "protocol")

#show heading.where(level: 1): it => {
  for k in env-kinds { counter(figure.where(kind: k)).update(0) }
  it
}

// Environments are figures (so @label works) rendered as plain blocks.
#show figure.where(kind: "thm"): it => align(left, it.body)
#show figure.where(kind: "functionality"): it => align(left, it.body)
#show figure.where(kind: "protocol"): it => align(left, it.body)
#show figure: set block(breakable: true)

// References to environments print e.g. "Functionality 2.1" (like \cref).
#show ref: it => {
  let el = it.element
  if el == none { return it } // citation
  if el.func() == figure and el.kind in env-kinds {
    let supp = if it.supplement == auto { el.supplement } else { it.supplement }
    let num = env-number(el.kind, el.location())
    let label = if supp == none { [#num] } else { [#supp~#num] }
    link(el.location(), text(fill: linkcolor, label))
  } else {
    text(fill: linkcolor, it)
  }
}

// =====================================================================
//  Theorem-like environments - feel free to add your own
//  Usage:  #theorem[body] <thm:label>
//          #definition(title: [Name])[body] <def:label>
// =====================================================================
#let thm-env(name, head-style: "bold", body-style: "normal") = (
  title: none,
  body,
) => figure(
  kind: "thm",
  supplement: name,
  numbering: "1",
  block(width: 100%, above: 1em, below: 1em, {
    let head = context [#name #env-number("thm", here())]
    if head-style == "bold" { strong(head) } else { emph(head) }
    if title != none [ (#title)]
    if head-style == "bold" { strong[.] } else { emph[.] }
    h(0.5em)
    if body-style == "italic" { emph(body) } else { body }
  }),
)

#let theorem = thm-env("Theorem", body-style: "italic")
#let lemma = thm-env("Lemma", body-style: "italic")
#let corollary = thm-env("Corollary", body-style: "italic")
#let proposition = thm-env("Proposition", body-style: "italic")
#let definition = thm-env("Definition")
#let example = thm-env("Example")
#let remark = thm-env("Remark", head-style: "italic")

#let proof(body) = block(width: 100%, above: 1em, below: 1em)[
  _Proof._ #body #h(1fr) $square$
]

// =====================================================================
//  Boxes for ideal functionalities and protocols
//
//  Usage:
//    #functionality[Name shown in title][ ... description ... ] <label>
//    #protocol[Name shown in title][ ... description ... ] <label>
//
//  Refer to them with @label, which prints e.g. "Functionality 3.1".
// =====================================================================
#let titled-box(head, frame, body, rule: 0.8pt) = block(
  width: 100%,
  breakable: true,
  above: 10pt,
  below: 10pt,
  stroke: rule + frame,
  radius: 2pt,
  clip: true,
  {
    block(width: 100%, fill: frame, inset: (x: 6pt, y: 4pt), below: 0pt, text(
      fill: white,
      weight: "bold",
      head,
    ))
    block(
      width: 100%,
      fill: frame.lighten(96%),
      inset: (x: 6pt, y: 4pt),
      above: 0pt,
      {
        set par(first-line-indent: 0pt)
        body
      },
    )
  },
)

#let functionality(title, body) = figure(
  kind: "functionality",
  supplement: "Functionality",
  numbering: "1",
  titled-box(
    context [Functionality #env-number("functionality", here()): #title],
    funccolor,
    body,
  ),
)

#let protocol(title, body) = figure(
  kind: "protocol",
  supplement: "Protocol",
  numbering: "1",
  titled-box(
    context [Protocol #env-number("protocol", here()): #title],
    protcolor,
    body,
  ),
)

// A neutral box, e.g. for instructions, assumptions, or experiment setups.
#let notebox(title, body) = titled-box(title, notecolor, body, rule: 0.6pt)

// =====================================================================
//  Handy macros (extend as you like). Use them inside math: $PA$, $cF_"OT"$
// =====================================================================
// Run-in paragraph heading, like \paragraph{...} in LaTeX (no indent).
//   #paragraph[Correctness.][We have ...]
#let paragraph(title, body) = block(above: 1.1em, below: 0.9em)[*#title* #body]

#let cF = $cal(F)$
#let Prot = $Pi$
#let Sim = $cal(S)$
#let Adv = $cal(A)$
#let bits = ${0, 1}$
#let secpar = $lambda$
#let negl = $sans("negl")$
#let poly = $sans("poly")$
#let xor = math.class("binary", "⊕")
#let sample = math.class("relation", $attach(arrow.l, t: \$)$)   // x <-$ S
#let PA = $sans(P)_A$
#let PB = $sans(P)_B$
#let PP(i) = $sans(P)_#i$
#let share(x) = $[#x]$

#let Enc = math.op("Enc")
#let Dec = math.op("Dec")
#let Gen = math.op("Gen")

// Appendix: switches section numbering to A, B, ... and references to
// "Appendix A". Apply with  #show: appendix
#let appendix(body) = {
  set heading(numbering: "A.1", supplement: [Appendix])
  counter(heading).update(0)
  appendix-mode.update(true)
  body
}

// =====================================================================
//  Title page (not counted towards the page limit)
// =====================================================================
#align(center)[
  #v(1.5cm)
  #text(size: 17pt, title)
  #v(1.5em)
  #grid(
    columns: authors.len(), column-gutter: 2em,
    ..authors.map(a => text(size: 12pt, a)),
  )
  #v(1em)
  #text(size: 12pt, date)
]

#v(2em)
#align(center, text(size: 10pt, weight: "bold")[Abstract])
#pad(x: 3em, text(size: 10pt)[
  #set par(first-line-indent: 0pt)
  FRI is an interactive oracle proof of proximity that lets a prover convince a verifier that a function is close to a low-degree polynomial, while the verifier reads only a few of its values. It is a core building block of modern transparent SNARKs and STARKs. In this report, we first introduce the tools FRI is built on: roots of unity, the FFT, IOPPs and Reed–Solomon codes. We then describe the protocol through its folding operation. Finally, following the recent analysis of @GMW25, we study its round-by-round soundness: we explain how folding preserves agreement with the code thanks to mutual correlated agreement, how the query phase catches a far function, and how a single parameter $theta$ trades the folding error against the number of queries.
])

// ---------------------------------------------------------------------
// FIX: Delete this box before submitting.
// ---------------------------------------------------------------------
// #v(1em)
// #notebox[Instructions (delete before submission)][
//   - *Format (if you don't use this template):* margins of at least 2.5cm on all sides, 11pt font size, default LaTeX or Typst font and line spacing.
//   - *Page limit: 10 pages, excluding any title page, references and appendices.*
//     Do not change the font size, margins etc. Appendices may contain extra proofs, benchmarks or code snippets, but the main text should be self-contained.
//   - The structure below is an example, you don't have to follow it. Choose a structure that best fits _your_ project.
//   - We recommend using BibTeX for references. #link("https://cryptobib.di.ens.fr/")[CryptoBib] is a reliable database with BibTeX for almost all cryptography papers. You may occasionally find papers not in CryptoBib, which you can add to your own supplementary `.bib` file.
//     Cite the sources you actually used, and distinguish clearly between material taken from the literature and your own contributions.
//   - The report must state what each group member contributed, and which parts were produced with substantial help from AI tools (see @sec:contributions).
//   - Submit a single PDF. If you implemented something, also submit the source code (as an archive or a link to a repository with a specific commit), and make sure to include a README that explains how to reproduce your experiments.
// ]

#pagebreak()
#set page(numbering: "1")
#counter(page).update(1)   // main text starts at page 1

// =====================================================================
// For easier multi-party editing, you may wish to put each section into
// its own file (e.g. intro.typ) and include it here with #include "intro.typ".
// =====================================================================

// =====================================================================
= Introduction <sec:intro>
// =====================================================================

// - what is the problem? Interactive Proof of Proximity (IPPs) are a class of protocols that allow a prover to convince a verifier that a function is close to a low-degree polynomial, without revealing the polynomial itself. The FRI protocol is an efficient IPP that has applications in zero-knowledge proofs and verifiable computation.
// - state of the art
// - building block for a SNARK

Nowadays, when it's more and more difficult to tell information apart from AI slop, it's important to have tools that let you check for yourself that a piece of information is correct. The FRI protocol is one such tool, and a very efficient one: it has been used in many applications, such as zero-knowledge proofs and verifiable computation.

FRI, or Fast Reed-Solomon Interactive Oracle Proof of Proximity, is a protocol that allows a prover to convince a verifier that a function is close to a low-degree polynomial, without reading the whole function. The protocol is based on the idea of folding polynomials, which lets us reduce the degree of the polynomial at each round of the protocol.

//TODO: fact about snark and stark

// =====================================================================
= Preliminaries <sec:prelim>
// =====================================================================

In this section, we are going to introduce all of the building blocks that FRI uses.

== Fields and Roots of Unity


When we talk about the FRI protocol we're always working in a finite field $FF_p$ where $p$ is a prime number. Its multiplicative group $FF_p^*$ has order $p-1$, so for each $n$ that divides $p-1$ there exists a unique subgroup $H$ ($|H|=n$) generated by a primitive $n$-th root of unity $omega$ s.t. $omega^n = 1$ and $omega^i != 1$ for $0 < i < n$.

Therefore, we will mostly work with primes such that $2^k | p - 1$ for a large $k$, and take $n=2^k$. Since $omega^(n/2) = -1$, $H$ is closed under negation: $forall x in H => -x in H$.

One last thing that we might want to notice is that, given a group $H$, the map $forall x in H. x |-> x^2$ halves the group size. This is due to the fact that $x^2 = y^2 => x = y or x = -y$ and $-y in H$.

#paragraph[Cosets.][
  A coset is a set of the form $g H$ where $H$ is a subgroup of $FF^*$ and $g in FF^*$. In other words, it is a subgroup of the multiplicative group of the field $FF$, shifted by a fixed element $g$. Everything above still works for a coset: $g H$ is closed under negation, and squaring maps it onto the coset $g^2 H^2$ of half the size.
]


== Fast Polynomial Evaluation

In the crypto courses, we've seen many times the concept of polynomial interpolation and evaluation in all sorts of applications, but a naive approach to evaluate a polynomial of degree $n-1$ at $n$ points would take $O(n^2)$ time.
The Fast Fourier Transform (FFT) was the state of the art algorithm to convert a polynomial between the two different representations - from its coefficients to its evaluations in only $O(n log n)$ time (let us note that a recent OpenAI paper has brought down the time complexity to $O(n (log n)^(1-epsilon))$ for some very small $epsilon$ @OpenAI26FFT).

// TODO: say somthing about the matrix r.u. multiplication

Let us consider the polynomial $f(X) = sum_(i=0)^(n-1) a_i X^i$ of degree $n-1$. The trick that makes this algorithm possible is that we can split the polynomial into two polynomials of half the degree, one with the even coefficients and one with the odd coefficients. Let us denote $f_e (X) = sum_(i=0)^(n\/2-1) a_(2 i) X^i$ and $f_o (X) = sum_(i=0)^(n\/2-1) a_(2 i+1) X^i$. We can then write $ f(X) = f_e (X^2) + X f_o (X^2) $.

Now evaluate at the pair $plus.minus x$:
$ f(x) = f_e (x^2) + x f_o (x^2), quad f(-x) = f_e (x^2) - x f_o (x^2). $

If the evaluation points form $H = chevron.l omega chevron.r$ of size $n = 2^k$, then their squares form $H^2$ of size $n\/2$, which is again a group of the same kind (see @fig:fft-circle). So, we can:

#import "figures/fft-circle.typ": fft-circle-figure
#figure(
  placement: top,
  fft-circle-figure(accent: protcolor),
  caption: [The squaring map on the $8$-th roots of unity $H = chevron.l omega chevron.r$. Squaring doubles the angle, so each antipodal pair ${x, -x}$ (joined by a chord) collapses to the single point $x^2$ and the group halves at every step. The highlighted pair $omega^1, omega^5$ maps to $omega^2$, whose pair maps to $omega^4 = -1$, and finally to $1$.],
) <fig:fft-circle>

+ Recursively evaluate $f_e$ and $f_o$ on $H^2$ (two problems of half the size).
+ Combine the results into each pair $(f(x), f(-x))$, at a cost of one multiplication and two additions per pair.

The recurrence $T(n) = 2T(n\/2) + O(n)$ gives $O(n log n)$. The inverse direction (evaluations to coefficients, i.e. interpolation) is the same algorithm run with $omega^(-1)$ and a final division by $n$.


== Interactive Proofs but only close enough

#let yy = $cal(y)$
#import "figures/iopp.typ": iopp-figure

Interactive oracle proofs of proximity (IOPPs) are a special type of interactive proof, where the prover outputs multiple oracles that the verifier queries at a few (random) positions, in order to be convinced of the prover's statement (within a certain probability bound).


They inherit the properties of IOPs, namely completeness and soundness, adapting them to the notion of proximity. Let us now formalize this concept.

// INFO: definitions
#let fold = "Fold"
#let block = "Block"
#let IOPP = "IOPP"
#let Rel = $cal(R)$
#let xx = $cal(x)$
#let ww = $cal(w)$
#let RS = "RS"
// TODO: make bold P and V
// #let P =
// #let V =
#definition(title: [Interactive oracle proof of proximity])[
  We say that $IOPP = (P, V)$ is a public-coin IOP of proximity for a relation $Rel$ with $k$ rounds, perfect completeness and soundness $beta$ if the following holds:
  - *perfect completeness:* For every $(xx, yy, ww) in Rel$:
  $
    Pr_(alpha_1, ..., alpha_k) [ V^(yy, pi_1, ..., pi_k) (xx, alpha_1, ..., alpha_k) = 1 mid(|) cases(delim: #none, pi_1 <- P(xx, yy, ww, alpha_1), dots.v, pi_k <- P(xx, yy, ww, alpha_1, ..., alpha_k)) ] = 1.
  $
  - *soundness:* For every $(xx, yy) in.not L(Rel)$ and unbounded malicious prover $tilde(P)$:
  $
    Pr_(alpha_1, ..., alpha_k) [ V^(yy, pi_1, ..., pi_k) (xx, alpha_1, ..., alpha_k) = 1 mid(|) cases(delim: #none, pi_1 <- tilde(P)(alpha_1), dots.v, pi_k <- tilde(P)(alpha_1, ..., alpha_k)) ] <= beta(xx, yy).
  $
  When the soundness error depends only on the lengths of the inputs and on the distance $delta$ of $yy$ from the language $L_xx := {yy' : exists ww, (xx, yy', ww) in Rel}$ (for an adequately defined notion of distance), we write $beta(|xx|, |yy|, delta)$, and sometimes leave out $|xx|$ and $|yy|$, writing $beta(delta)$, when the lengths are clear from context.
] <def:IOPP>

#figure(
  iopp-figure(accent: protcolor),
  caption: [Interaction in an IOPP. In round $i$ the verifier $sans(V)$ sends a random challenge $alpha_i$ and the prover $sans(P)$ answers with an oracle $pi_i$. At the end $sans(V)$ queries only a few positions (highlighted) of the input oracle $yy$ and of $pi_1, dots, pi_k$, and accepts or rejects.],
) <fig:iopp>

// == Non-Interactive Proofs
//
// Another strenght of the FRI protocol is that it can be made non-interactive using the Fiat-Shamir heuristic. This allows to transform an interactive proof into a non-interactive one by replacing the verifier's random challenges with a hash of the transcript so far. The security of this transformation relies on the random oracle model, where the hash function is modeled as a truly random function.
//
// This transformation is particularly useful in the context of zero-knowledge proofs and verifiable computation, where non-interactive proofs are often more practical and efficient. // add citation

== Er?or-Corre?ti?g Codes <sec:error-correcting-codes>

Finally, we address the elephant in the room: the Reed–Solomon error-correcting code @RS:ReedSolomon60.

#paragraph[Why do we need them?][
  Let's step back and ask what FRI is trying to prove. The prover holds a function $f : cal(L) -> FF$, given as a long table of values, and claims that it is the evaluation of a polynomial of low degree. The verifier would like to check this claim, but it can't read the whole table: that would cost as much as doing the work itself. It can only look at a few random entries.

  This is where error correcting codes help. If we evaluate low-degree polynomials on a domain much larger than the degree, two different polynomials end up looking very different: they disagree on almost every point. So a cheating prover can't take an honest table and quietly change a couple of values to make the claim true. Either the table is close to an honest one, or it is far from _every_ honest table, and then it is wrong in many places at once, which a few random queries will notice. This is also why FRI is a proof of _proximity_ (@def:IOPP): with few queries we can never tell "exactly a codeword" apart from "a codeword with one value changed", but we can tell "close" apart from "far".
]

#definition(title: [Reed–Solomon code])[
  Let $FF$ be a field, $cal(L) subset.eq FF$ an evaluation domain of size $n$ and $d in NN$ a degree bound. The Reed–Solomon code is the set of evaluations over $cal(L)$ of the polynomials of degree less than $d$:
  $
    RS[FF, cal(L), d] := {f : cal(L) -> FF : exists hat(f) in FF^(<d)[X], forall x in cal(L), f(x) = hat(f)(x)}.
  $
] <def:RS>

We use the hat to tell apart the polynomial $hat(f)$ from the table of its values $f$. In FRI the domain $cal(L)$ is always a multiplicative coset of size $2^k$, the same kind of set we used for the FFT, because that is what makes folding work.

#paragraph[Properties.][
  Three facts about this code are all we need.
  + *It is linear.* The sum of two polynomials of degree less than $d$ still has degree less than $d$, and so does a multiple of one. So $RS[FF, cal(L), d]$ is a vector space, of dimension $d$ (one coordinate for each coefficient). This is what lets us take random linear combinations of codewords and stay inside the code, as we do when folding.
  + *Codewords are far apart.* Take two different codewords $f != g$. Their difference is a nonzero polynomial of degree less than $d$, which has at most $d - 1$ roots. So $f$ and $g$ agree on at most $d - 1$ points, and they differ on at least $n - d + 1$ of the $n$ points. This is the best possible for a code of this length and dimension (the Singleton bound), which is why Reed–Solomon codes are so popular.
  + *Distance to the code.* For any function $f : cal(L) -> FF$, not necessarily a codeword, we measure how far it is from the code by the fraction of points we would have to change to land on a codeword:
    $
      Delta(f, cal(C)) := min_(u in cal(C)) (|{x in cal(L) : f(x) != u(x)}|) / n.
    $
    This is the $delta$ that shows up in all our soundness bounds. If $delta$ is small, $f$ is "almost" a low-degree polynomial; if $delta$ is large, many of its values are wrong no matter which polynomial the prover had in mind.
]

#paragraph[The rate.][
  The _rate_ of the code is the ratio between the information we encode and the length of the table:
  $
    rho := d / n.
  $
  You can think of $1 \/ rho$ as the _blowup factor_: the polynomial has $d$ coefficients but we store $n = d \/ rho$ values. In terms of rates, fact 2 says that two different codewords differ on more than a $1 - rho$ fraction of the points. So a smaller rate means more redundancy and codewords that are further apart, which makes cheating easier to catch, but it also means a longer table that the prover has to compute and commit to. FRI is usually run with $rho$ between $1\/2$ and $1\/16$, and this is the knob we turn to trade prover time for proof size.

  Two thresholds on the distance come up again and again. Up to $(1 - rho) \/ 2$, the _unique decoding radius_, a function is close to at most one codeword, so "the codeword the prover had in mind" is well defined. Up to $1 - sqrt(rho)$, the _Johnson bound_, a function can be close to several codewords, but only to a few of them. The bounds we use in @sec:security are proven up to the Johnson bound.
]

@fig:rs-example shows a small Reed–Solomon code over $FF_17$ with rate $1\/4$: two codewords that agree on a single point, and a table at distance $1\/8$ from the code. We work through this example in @app:rs-example.

#import "figures/rs-example.typ": rs-example-figure
#figure(
  rs-example-figure(accent: protcolor),
  caption: [Reed–Solomon codewords over $FF_17$ with $cal(L) = chevron.l 2 chevron.r$, $n = 8$ and $d = 2$ (rate $1\/4$).], //  The table $f'$ is $f$ with one value changed: it is not a codeword, but it is very close to $f$. The other codeword $g$ agrees with $f$ only at $x = 1$; the shaded cells are the $7$ positions where they differ.],
) <fig:rs-example>


// =====================================================================
= The Construction <sec:construction>
// =====================================================================
== Folding Polynomials?!

The genius of the FRI protocol (and more generally of the FFT) is the ability to fold a polynomial of degree $d$ into a polynomial of degree $d/2$ by evaluating it at the points $x$ and $-x$. By construction, we choose the evaluation points to be a multiplicative coset $H$ of size $n = 2^k$ and therefore, the squares of the evaluation points form a new multiplicative coset $H^2$ of size $n/2$. This allows us to define a folding operation that takes as input a polynomial $f$ of degree $d$ and outputs a new polynomial $g$ of degree $d/2$ over $H^2$, defined for every $y = x^2 in H^2$ as follows:
$
  g(y) = f_e (y) + alpha f_o (y)
$

Let us now define the Block and Folding operations more formally:
#definition(title: [Block and Folding operation])[
  Let $m in NN$ and let $cal(L) subset.eq FF$ be a multiplicative coset of $FF^*$ such that $m$ divides $|cal(L)|$. For each $y in cal(L)^m$ we define the block of $y$ as
  $
    block(cal(L), m, y) := {x in cal(L) : x^m = y} subset.eq cal(L).
  $
  Let $f : cal(L) -> FF$ be a function and $alpha in FF$. For each $y in cal(L)^m$, let $hat(p)_(f,y)$ be the unique polynomial of degree less than $m$ such that $hat(p)_(f,y)(x) = f(x)$ for every $x in block(cal(L), m, y)$. The folding of $f$ is the function $fold(f, m, alpha) : cal(L)^m -> FF$ defined as
  $
    forall y in cal(L)^m, quad fold(f, m, alpha)(y) := hat(p)_(f,y)(alpha).
  $
] <def:folding>

#remark(title: [Properties of fold and RS codes])[
  $f in RS[FF,cal(L), d] => fold(f, m, alpha) in RS[FF, cal(L)^m, d/m]$
  This is what makes FRI complete; see Remark 4.3 of @GMW25 and the references there.
] <remark:folding>

== Description of the FRI protocol

It's now time to wrap up all of the notions and building blocks that we have introduced in the previous sections and describe the FRI protocol. The initial setting of the protocol includes a field $FF$, a multiplicative coset $cal(L)_(0)$, an initial degree bound $d_(0)$ and the initial code $cal(C)_(0):=RS[FF, cal(L)_(0), d_(0)]$, which has rate $rho:=d_(0)/(|cal(L)_(0)|)$.

We also need some parameters that will be used in the protocol: the number of rounds $k$, the number of queries $t$ and a sequence of folding factors $m_1, ..., m_(k) in NN$ s.t. the order of $cal(L)_0$ is divisible by $product_(i=1)^(k)m_(i)$.


Let's also note that at each level $i in [k]$ the protocol defines a new code $cal(C)_(i):=RS[FF, cal(L)_(i), d_(i)]$ where $cal(L)_(i)$ is a multiplicative coset of size $|cal(L)_(i)| = (|cal(L)_(i-1)|) / m_(i)$ and $d_(i) = d_(i-1)/m_(i)$.

The protocol is summarized in @prot:fri.

#protocol[FRI protocol][
  *Inputs:* Prover holds $f_(0):cal(L)_(0)->FF$ and claims that $f_(0) in cal(C)_(0)$; verifier has oracle access to $f_(0)$. \
  *Output:* Verifier outputs *accept* or *reject*.
  + *Folding phase* $forall i in [k]$
    + The verifier sends a folding challenge $alpha_i sample FF$
    + The prover computes $f_(i) = fold(f_(i-1), m_i, alpha_i)$ and sends it to the verifier as an oracle.
  + *Query phase*
    + For every repetition $j in [t]$ the verifier samples a random position $s_j in cal(L)_(0)$ and queries $alpha_(k+1):=(s_(1),..., s_(t))$
  + *Decision*
    + Check that the final $f_k in cal(C)_(k)$.
    + Locally check that the folding was done correctly for all the queried positions.

] <prot:fri>

#paragraph[Correctness.][
  We argue that the protocol is complete: if the prover is honest, i.e. the polynomial $f_(0)$ is indeed in the code $cal(C)_(0)$, then the verifier will always accept w.p. $1$. This is because the folding operation preserves the property of being a codeword in the Reed–Solomon code (see @remark:folding), and the final check ensures that the final polynomial is indeed in the code.
  Moreover, since the honest prover computes every $f_(i)$ as the exact fold of $f_(i-1)$, all the local checks at the queried positions pass.

  Let us argue how the local checks work: given the two evaluations $f(x), f(-x)$, the verifier can compute the value of the folded polynomial by evaluating the polynomial $hat(p)_(f,y)(alpha)$ where $y = x^2$. Namely:
  $
    f(x) = f_e (x^2) + x f_o (x^2), quad f(-x) = f_e (x^2) - x f_o (x^2) => \
    f_e (x^2) = (f(x) + f(-x))/2, quad f_o (x^2) = (f(x) - f(-x))/(2 x)
  $
]

We will discuss the soundness of the protocol in @sec:security.

#paragraph[Complexity.][
  Let us compute the Prover and Verifier complexity as well as the communication complexity of the protocol.

  The prover needs to compute $k$ folding operations. In round $i$ it interpolates one polynomial of degree less than $m_i$ per block, i.e. $O(|cal(L)_(i)|)$ work for constant $m_i$. Since the sizes of the cosets decrease geometrically, the total is $O(sum_i |cal(L)_(i)|) = O(|cal(L)_(0)|)$.

  The verifier, for each folding round, picks a random element $alpha_i$ and gets oracle access to the folded function $f_(i)$: it never reads it in full. It then performs $t$ queries, and each of them walks down the $k$ levels of the tree, reading one block of $m_i$ values per level and checking that it folds correctly. This takes $O(t sum_i m_i)$ queries and time, i.e. $O(t k)$ for constant $m_i$, plus reading the final $f_k$ in full, which is only $|cal(L)_(k)|$ values.

  The total length of the oracles sent by the prover is $O(sum_i |cal(L)_(i)|) = O(|cal(L)_(0)|)$, but the verifier only reads $O(t k)$ entries of them. In practice, the oracles are replaced by Merkle commitments, and each queried entry comes with an authentication path, so the communication becomes $O(t k log |cal(L)_(0)|)$ hashes.
]

#import "figures/fri-tree.typ": fri-tree-figure
@fig:fri-tree shows the recursive structure of the protocol for $m_i = 2$, $|cal(L)_0| = 8$ and $k = 3$: each level halves the domain, and a single query at $s in cal(L)_0$ fixes one block per level, all the way down to the final constant $f_k$.

#figure(
  fri-tree-figure(accent: protcolor),
  caption: [Folding tree of FRI with $m_i = 2$, $|cal(L)_0| = 8$ and $k = 3$, where $cal(L)_0 = chevron.l omega chevron.r$. Each pair of siblings is a block ${x, -x} = block(cal(L)_(i), 2, x^2)$, and $f_(i+1)(x^2)$ is computed from $f_i$ on that block and the challenge $alpha_(i+1)$. A query at $s = omega^5$ makes the verifier read the highlighted block at every level and check that each one folds into the next.],
) <fig:fri-tree>



// =====================================================================
= Security Analysis <sec:security>
// =====================================================================

In this section, we analyze the security of the protocol, that is, its soundness. During many courses, we have gotten used to the notion of overall soundness, but in this case we want to be more precise and define the notion of _local soundness_ (round-by-round) paired with a state function.

== Sound one step at a time
In this model, we consider a possibly malicious prover that tries to convince a verifier even though the "closeness" claim is false, i.e. $f$ is far from $cal(C)_(0)$. Because the protocol flow has multiple interactions, it comes naturally to consider a state function that encapsulates the outcome of the game, based on the current evolution of the protocol. This allows us to think about the protocol flow as some sort of Turing Machine where the Prover wins if the final state is an accepting state and the Verifier wins if the final state is a rejecting state. Following @GMW25, which takes the notion from @STOC:CCHLRR19, the state function can be defined as follows:

#let State = $sans("State")$
#let tr = $"tr"$
#definition(title: [State function])[
  Let $(P, V)$ be an IOPP for a relation $Rel = {(xx, yy, ww)}$. A _state function_ for $(P, V)$ is a (possibly inefficient) function $State$ that takes as input $xx$, $yy$ and a partial transcript $tr$, and outputs a bit $State(xx, yy, tr) in {0, 1}$.
] <def:state>

Intuitively, state $0$ means that the prover is about to lose, and state $1$ means that either the input was honest, $(xx, yy) in L(Rel)$, or the prover got lucky in some earlier round. We want it to have the following properties:

- *Empty transcript:* $State(xx, yy, emptyset) = 1$ if and only if $(xx, yy) in L(Rel)$.
- *Prover moves:* if the prover is about to move in $tr$ and $State(xx, yy, tr) = 0$, then $State(xx, yy, tr || pi) = 0$ for every prover message $pi$.
- *Full transcript:* if $tr$ is a full transcript and $State(xx, yy, tr) = 0$, then $V$ rejects on $tr$.
- *Default:* if $State(xx, yy, tr) = 1$, then $State(xx, yy, tr') = 1$ for every extension $tr'$ of $tr$.

A malicious prover starting from $(xx, yy) in.not L(Rel)$ is therefore in state $0$, cannot leave it by its own messages, and loses if it is still in state $0$ at the end. The only way to win is that some verifier challenge flips the state from $0$ to $1$. Round-by-round soundness bounds the probability of each such flip.

#definition(title: [Round-by-round soundness])[
  A $k$-round IOPP $(P, V)$ for a relation $Rel = {(xx, yy, ww)}$ has _round-by-round soundness_ with errors $(epsilon_1, ..., epsilon_k)$ if it has a state function $State$ such that for every $xx$, $yy$, $i in [k]$ and transcript $tr = (alpha_1, pi_1, ..., alpha_(i-1), pi_(i-1))$:
  $
    Pr_(alpha_i) [ State(xx, yy, tr) = 0 and State(xx, yy, tr || alpha_i) = 1 ] <= epsilon_i (xx, yy).
  $
] <def:rbr>

A union bound over the $k$ rounds shows that round-by-round soundness implies soundness with $beta <= sum_i epsilon_i$. The converse does not hold, and round-by-round soundness is the notion we need after Fiat–Shamir: a prover that makes $Q_i$ random-oracle queries in round $i$ can flip the state with probability at most $sum_i Q_i epsilon_i$, so the security level is about $-log max_i epsilon_i$ @GMW25.


== Green path to soundness <sec:green-path>

In this high level overview, it comes in very handy to abstract from the notion of polynomials and think about the protocol as a tree where each level of nodes is a block of points and each edge is a folding operation (see @fig:fri-tree). Over this tree, we can assign to each node a color, either green or red, depending on whether the polynomial is consistent with the code or not. The root of the tree is green if and only if the polynomial is in the code.
The point of this method is that it allows us to change the point of view of the original problem to the following: does there exist a path in the graph that leads to a red node? How do the colors propagate?

The full answer is in @GMW25, but in short:
+ We have a red leaf if the sampled point is inconsistent with the code.
+ Red nodes propagate upwards: an incorrect folding will produce two values inconsistent with the code.
+ We would ideally want green to propagate upwards as well, but we can only bound a more relaxed property: if all layers of the green subgraph are large enough, then agreement propagates upwards through the green subgraph.


== Probabilistic analysis <sec:prob-analysis>

Now we turn the coloring picture into actual probabilities. Following @def:rbr, we need two things: a state function, and for every round a bound on the probability that the verifier's message flips the state from $0$ to $1$. We start with the folding rounds and leave the query round for the next subsection.

#let Powers = "Powers"
#let emca = $epsilon^"mca"$

Two pieces of notation will save us a lot of words. For a function $f : cal(L) -> FF$ and a set $S subset.eq cal(L)$, we write $f[S]$ for $f$ restricted to $S$, so "$f[S] = u[S]$" just means that $f$ and $u$ agree on every point of $S$. We also write $S^m := {x^m : x in S}$ for the set of points that $S$ folds onto.

=== Folding rounds

#paragraph[Step 1: folding is a random linear combination.][
  Let's look at @def:folding once more. For every $y in cal(L)^m$ the block polynomial $hat(p)_(f,y)$ has degree less than $m$, so we can write it through its coefficients, $hat(p)_(f,y)(X) = sum_(j=1)^m f_j (y) X^(j-1)$. Reading the $j$-th coefficient for every $y$ gives us $m$ functions $f_1, ..., f_m : cal(L)^m -> FF$, and evaluating at the challenge $alpha$ gives
  $
    fold(f, m, alpha) = f_1 + alpha f_2 + alpha^2 f_3 + dots + alpha^(m-1) f_m.
  $
  For $m = 2$ this is something we have already seen in the FFT: $f_1$ and $f_2$ are the even and odd parts, and the fold is $f_e + alpha f_o$. So folding is just a linear combination of $m$ functions, with random coefficients $(1, alpha, ..., alpha^(m-1))$. @GMW25 call this way of picking the coefficients the $Powers$ generator (their Definition 2.3).
]

#paragraph[Step 2: what a random combination guarantees.][
  Why is a random linear combination useful? Imagine that some of the $f_j$ are far from the code. If we add them up with random coefficients, it would be very unlucky for the errors to cancel out and give something that looks like a codeword. _Mutual correlated agreement_ (Definition 2.2 of @GMW25) makes this precise, and makes it stronger in one important way: if the combination agrees with a codeword on a large set $S$, then, except with a small probability $emca$ over the coefficients, every single $f_j$ agrees with a codeword on _the same_ set $S$. "Correlated" refers exactly to this shared set. The bad event that $emca$ bounds is therefore:
  - $S$ is large, i.e. $|S| >= (1 - gamma) n$ for a distance parameter $gamma$,
  - the combination agrees with a codeword on $S$,
  - but some $f_j$ agrees with _no_ codeword on $S$.

  For Reed–Solomon codes and the $Powers$ generator, $emca$ has been bounded explicitly (Lemma 2.4 of @GMW25, from @BCH25). We won't need the formula, only the fact that it is tiny as long as $gamma$ stays below the Johnson bound $1 - sqrt(rho)$, and that it grows with the folding factor $m$.
]

#paragraph[Step 3: folding doesn't make things look better.][
  Translated back to folding, the previous step gives the lemma that does all the work in the folding rounds.
]

#lemma(title: [Folding preserves agreement sets; Lemma 5.1 of @GMW25])[
  Let $cal(L)$ be a multiplicative coset, $m$ a folding factor dividing both $|cal(L)|$ and $d$, $cal(C)_0 := RS[FF, cal(L), d]$ and $cal(C)_1 := RS[FF, cal(L)^m, d\/m]$. For every $f : cal(L) -> FF$ and every $gamma in [0, 1]$,
  $
    Pr_(r <- FF) [ exists S subset.eq cal(L) "s.t." cases(
        delim: #none,
        |S^m| >= (1 - gamma) dot |cal(L)^m|,
        and exists u' in cal(C)_1\, fold(f, m, r)[S^m] = u'[S^m],
        and forall u in cal(C)_0\, u[S] != f[S],
      ) ] <= emca (cal(C)_1, m, gamma).
  $
] <lem:fold-agreement>

In words: except with probability $emca$, whenever the fold agrees with the code on a large set, $f$ already agreed with the code on the set above it. Folding can't make a bad function look good.

Why is this true? Suppose the fold agrees with a codeword on $S^m$. Since the fold is $f_1 + r f_2 + dots + r^(m-1) f_m$, mutual correlated agreement tells us that, except with probability $emca$, each $f_j$ agrees with some codeword $u_j in cal(C)_1$ on $S^m$. Now we glue the $u_j$ back together, exactly like the FFT glues the even and odd parts:
$
  hat(g)(X) := hat(u)_1 (X^m) + X dot hat(u)_2 (X^m) + dots + X^(m-1) dot hat(u)_m (X^m).
$
Each $hat(u)_j$ has degree less than $d\/m$, so $hat(g)$ has degree less than $d$ and is a codeword of $cal(C)_0$. On every $x in S$ it computes $sum_j f_j (x^m) x^(j-1) = hat(p)_(f, x^m)(x) = f(x)$, so $f$ agrees with a codeword on $S$. The full proof is in @app:security.

#paragraph[Step 4: the state function.][
  Now we can define when the state flips during folding. Recall the relaxed ideal property from @sec:green-path: if all green layers are large enough, agreement should propagate upwards. We fix the tradeoff parameter $theta in [0, 1]$ and call a set $W subset.eq cal(L)_i$ _large enough_ if $|W| >= (1 - theta) |cal(L)_i|$. The empty transcript has state $1$ exactly when $f_0 in cal(C)_0$. In round $i$, the state goes from $0$ to $1$ when the challenge $alpha_i$ produces an _exploitable_ fold, i.e. when there is a set $S subset.eq cal(L)_(i-1)$ such that
  + $S^(m_i)$ is large enough: $|S^(m_i)| >= (1 - theta) |cal(L)_i|$;
  + the honest fold $fold(f_(i-1), m_i, alpha_i)$ agrees with a codeword of $cal(C)_i$ on $S^(m_i)$;
  + but $f_(i-1)$ agrees with no codeword of $cal(C)_(i-1)$ on $S$, so the agreement got stuck and did not travel up.

  These are precisely the three conditions of @lem:fold-agreement, with $f = f_(i-1)$, $m = m_i$ and $gamma = theta$. So we can read off the error directly:
  $
    epsilon_i^"fold" := emca (cal(C)_i, m_i, theta).
  $
]

Two things are worth noticing. First, the folding error does not depend on how far $f_0$ is from the code: a far function doesn't make folding any riskier for the verifier, it is always the same constant. Second, that constant is controlled by $theta$, and a smaller $theta$ means a smaller $emca$. So the folding rounds would like $theta$ to be small. As we will see now, the query round wants exactly the opposite.

=== Query round

Let's recall what the verifier does at the very end. The prover has sent all the folded functions $f_1, ..., f_k$. The verifier reads the last one, $f_k$, in full. Then it picks $t$ random points $s_1, ..., s_t in cal(L)_0$, and for each of them it walks down the folding tree of @fig:fri-tree. At every level it reads one block and checks that this block really folds into the value the prover wrote one level below.

This is the last thing that happens in the protocol, so the state function doesn't get to choose anything here. The full transcript property forces it: after the queries, the state is $1$ exactly when the verifier accepts. The question we have to answer is therefore very concrete:

#align(
  center,
)[_If the state is still $0$ before the queries, how likely is it that the verifier accepts?_]

We answer it in three steps. Throughout, $delta := Delta(f_0, cal(C)_0)$ is how far the initial function is from the code.

#paragraph[Step 0: two simplifications.][
  First, if $f_k$ is not a codeword the verifier rejects whatever points it picks, so the prover can't win that way. We can assume $f_k in cal(C)_k$.

  Second, the $t$ queries are independent and uniform, and once they are sampled the prover can't change anything. So if $p$ is the probability that _one_ random query passes all its checks, then all $t$ of them pass with probability $p^t$. From now on we only need to bound $p$, i.e. we look at a single query.
]

#paragraph[Step 1: the green layers.][
  Call a point $z in cal(L)_0$ _good_ if the walk that starts from $z$ passes every check, and let $W_0$ be the set of good points. Then $p = |W_0| \/ |cal(L)_0|$. Now push the good points down the tree: $W_1 := W_0^(m_1)$ is the set of points that good walks visit at level $1$, $W_2 := W_1^(m_2)$ the ones at level $2$, and so on until $W_k$. These are exactly the green layers we talked about in the previous section. Two facts about them are all we need.

  + *On the green layers the prover was honest.* Every point of $W_i$ was visited by some good walk, and that walk checked that $f_i$ matches the honest fold there. So $f_i = fold(f_(i-1), m_i, alpha_i)$ on all of $W_i$ (Claim 5.3 of @GMW25).
  + *Going up, the green part can only get thinner.* Take a point $y$ at level $i$ that is not green. All the walks that reach $y$ come from one of the $m_i$ points of its block, so none of those points can be green either: a red node makes its whole block above it red. Counting, $|W_(i-1)| <= m_i |W_i|$, and since $|cal(L)_(i-1)| = m_i |cal(L)_i|$ too,
    $
      (|W_(i-1)|) / (|cal(L)_(i-1)|) <= (|W_i|) / (|cal(L)_i|).
    $
    Applying this level after level, the fraction of green points at the top is at most the fraction at any level below (Claim 5.4 of @GMW25).
]

#paragraph[Step 2: two cases.][
  Here the parameter $theta$ comes back. We ask whether every green layer is large, i.e. covers at least a $(1 - theta)$ fraction of its level.

  *Case A: some layer is small.* Say $|W_i| < (1 - theta) |cal(L)_i|$ for some $i$. By fact 2 the top layer is small as well, so $p = |W_0| \/ |cal(L)_0| < 1 - theta$. In other words, the prover messed up so badly at level $i$ that a random query sees it with probability more than $theta$. Note that we didn't even use the distance $delta$ here.

  *Case B: every layer is large.* This is where our choice of state function from the folding rounds comes in. The state is still $0$, which means that no folding round was exploitable: whenever the honest fold of $f_(i-1)$ agreed with a codeword on a large set $S^(m_i)$, the function $f_(i-1)$ itself already agreed with a codeword on $S$. We use this from the bottom of the tree to the top.
  - At level $k$, $f_k$ is a codeword, so it trivially agrees with a codeword on $W_k$.
  - At level $k - 1$, fact 1 says that the honest fold of $f_(k-1)$ equals $f_k$ on $W_k$. So the honest fold agrees with a codeword on $W_k = W_(k-1)^(m_k)$, which is large. Since round $k$ was not exploitable, take $S = W_(k-1)$: $f_(k-1)$ agrees with some codeword $u_(k-1) in cal(C)_(k-1)$ on $W_(k-1)$.
  - Now the same argument works one level up, with $u_(k-1)$ in the role of $f_k$, and so on.

  At the top we get a codeword $u_0 in cal(C)_0$ that agrees with $f_0$ on all of $W_0$ (Claim 5.5 of @GMW25). But $f_0$ is $delta$-far from _every_ codeword, so it agrees with $u_0$ on at most $(1 - delta) |cal(L)_0|$ points. Hence $p <= 1 - delta$.
]

#paragraph[Putting it together.][
  In both cases $p <= max{1 - theta, 1 - delta}$, so with $t$ queries
  $
    epsilon^"qry" (delta) = (max{1 - theta, 1 - delta})^t = (1 - min{theta, delta})^t.
  $
  To get a feeling for the numbers, take $theta = 0.3$ and a cheating prover with $delta = 0.5$. Each query catches it with probability at least $min{theta, delta} = 0.3$, so the prover survives $t$ queries with probability at most $0.7^t$. To push this below $2^(-100)$ we need $t >= 100 \/ log_2(1\/0.7) approx 194.3$, i.e. $195$ queries.
]

The example also shows the other side of the tradeoff. In the folding rounds we wanted $theta$ as small as possible, because $emca(cal(C)_i, m_i, theta)$ gets smaller with $theta$. In the query round, instead, $theta$ is a cap on how much a single query can help: even if $f_0$ is very far from the code, one query never catches the prover with probability more than $theta$. A small $theta$ therefore means many more queries, and so a longer proof. In practice we take $theta$ as large as we can while $emca$ stays negligible, which with the bound of Lemma 2.4 of @GMW25 means somewhere below the Johnson bound $1 - sqrt(rho)$.
// TODO: cite the johnson bound

#figure(
  image("./images/errors-comparison.png", width: 70%),
  caption: [Tradeoff between the folding error $emca$ and the query error $epsilon^"qry"$ as a function of $theta$.],
) <fig:tradeoff>

Finally, the full transcript property holds for free. If the state is still $0$ after the queries, then either $f_k$ is not a codeword or some check failed, and in both cases the verifier rejects. Collecting the folding rounds and the query round gives the main theorem of @GMW25.

#theorem(title: [Round-by-round soundness of FRI; Theorem 5.2 of @GMW25])[
  Assume $Powers$ has mutual correlated agreement with error $emca$. For every $theta in [0, 1]$, FRI has round-by-round soundness with errors
  $
    epsilon_i^"fold" (delta) = emca (cal(C)_i, m_i, theta) quad (i in [k]), quad quad epsilon^"qry" (delta) = (1 - min{theta, delta})^t,
  $
  where $delta := Delta(f_0, cal(C)_0)$ for every initial function $f_0 in.not cal(C)_0$.
] <thm:fri-rbr>


// // =====================================================================
// = Implementation and Experiments <sec:implementation>
// // =====================================================================

// If your project has a practical component, describe what you built and
// what you measured.
// The README file of your code should include enough information for someone else to
// reproduce your results.
// In the report, you may want to include a short summary of the experimental setup, as follows.
//
// We implemented the protocol in Rust with the `curve25519-dalek` library for elliptic curve arithmetic, and emulated a network with 100ms latency and 100MBps bandwidth using the `tc` tool.
// The experiments were run on an Apple M2 processor with 16GB RAM.
//
// #remark[
//   For more practical projects, be sure to detail any algorithmic optimizations and key architectural decisions you made.
//   You may also want to benchmark different versions of the protocol to evaluate the impact of the optimizations.
// ]
//
// Present results with figures or tables, and explain what they mean: whether the result matches what you expect, if anything is surprising, what this means for someone who may want to deploy the technology, etc.
//
// #figure(
//   placement: top,
//   // image("figures/runtime.pdf", width: 70%),
//   rect(width: 70%, height: 4.5cm, stroke: 0.5pt, align(
//     center + horizon,
//     emph[(figure placeholder)],
//   )),
//   caption: [Running time of the protocol as a function of the number of AND gates, in milliseconds.],
// ) <fig:runtime>

// =====================================================================
= Discussion and Conclusion <sec:conclusion>
// =====================================================================

During this project, I had the chance to push my understanding of some topics that I had already seen in class, and to learn some new ones.
I learned about the FRI protocol, a very interesting protocol that lets us prove that a function is close to a codeword of a Reed–Solomon code. I also learned about the notion of round-by-round soundness, which lets us analyze the security of the protocol in a more fine-grained way.
I found the whole experience of mixing self-study and reading papers, which overlaps with topics I've covered in class, very interesting. This is what keeps my passion for research and
curiosity alive.
My biggest limitation was the lack of background in proof techniques and error-correcting codes. Nevertheless, I had the right toolkit to verify the formal steps written in the paper and to follow the main lines of the arguments.

// =====================================================================
//  References (not counted towards the page limit)
// =====================================================================
#bibliography("references.bib", title: "References", style: "alpha.csl")

// =====================================================================
//  Appendices (not counted towards the page limit)
// =====================================================================
#pagebreak()
#show: appendix

// =====================================================================
= Contributions and Use of AI Tools (Mandatory) <sec:contributions>
// =====================================================================

Diego did all of the work.
*AI tools:* Claude Code (Opus 5.5) was used to improve the wording of @sec:prob-analysis and @sec:error-correcting-codes, to create diagrams, and to polish the writing of the report.
All suggestions were personally and carefully checked.
//
= A Reed–Solomon Example <app:rs-example>

Let's work in $FF_17$. Since $17 - 1 = 16$, the multiplicative group has a subgroup of order $8$, generated by $omega = 2$ (indeed $2^4 = 16 = -1$, so $2^8 = 1$). We take
$
  cal(L) = {1, 2, 4, 8, 16, 15, 13, 9}, quad n = 8,
$
and degree bound $d = 2$, i.e. lines. The rate is $rho = 2\/8 = 1\/4$. The polynomial $hat(f)(X) = 3 + X$ gives the codeword
$
  f = (4, 5, 7, 11, 2, 1, 16, 12),
$
where we reduced modulo $17$ (for example $f(16) = 19 = 2$). Two different lines meet in at most one point, so any other codeword differs from $f$ in at least $7$ of the $8$ positions, exactly the bound $n - d + 1$ from @def:RS and the properties after it. For instance, the line $hat(g)(X) = 2 + 2X$ goes through the same point $(1, 4)$ and nowhere else (see @fig:rs-example).

Now suppose a cheating prover changes the first value from $4$ to $0$. The new table $f'$ is no longer a codeword, but it is at distance $Delta(f', cal(C)) = 1\/8$ from the code, below the unique decoding radius $(1 - 1\/4)\/2 = 3\/8$, so $f$ is still the only codeword close to it. A verifier that queries a random point only sees the change with probability $1\/8$, and that is fine: FRI only promises to reject functions that are _far_ from the code. A prover that wants to pass off a table that has nothing to do with a line, say one at distance $delta = 3\/4$, has to get past checks that fail on most points, and that is what the soundness analysis of @sec:security quantifies.

= Details on Security Analysis <app:security>

#paragraph[Proof of @lem:fold-agreement.][
  Write $fold(f, m, r) = sum_(j=1)^m r^(j-1) f_j$ as in @sec:security. With $S' := S^m subset.eq cal(L)^m$, the first two conditions of the lemma are exactly the first two conditions of mutual correlated agreement (Definition 2.2 of @GMW25) for the code $cal(C)_1$, the functions $f_1, ..., f_m$ and the coefficients $Powers(m; r)$. The two events differ only in the third condition: the lemma has
  $
    (star) quad forall u in cal(C)_0, quad u[S] != f[S],
  $
  while mutual correlated agreement has
  $
    (star star) quad exists j in [m], forall u' in cal(C)_1, quad u'[S^m] != f_j [S^m].
  $
  If $(star)$ implies $(star star)$, the event of the lemma is contained in the bad event of mutual correlated agreement, and the bound follows. We prove the contrapositive. Suppose that for every $j in [m]$ there is $u_j in cal(C)_1$, with polynomial $hat(u)_j$ of degree less than $d\/m$, such that $u_j [S^m] = f_j [S^m]$. Define
  $
    hat(g)(X) := sum_(j=1)^m hat(u)_j (X^m) dot X^(j-1).
  $
  Its degree is at most $m (d\/m - 1) + (m - 1) = d - 1$, so its evaluation $g$ on $cal(L)$ lies in $cal(C)_0$. For every $x in S$ we have $x^m in S^m$ and $x in block(cal(L), m, x^m)$, therefore
  $
    hat(g)(x) = sum_(j=1)^m f_j (x^m) dot x^(j-1) = hat(p)_(f, x^m)(x) = f(x).
  $
  Hence $g[S] = f[S]$, which contradicts $(star)$. #h(1fr) $square$
]

// = Additional Benchmarks <app:benchmarks>
//
// #show figure.where(kind: table): set figure.caption(position: top)
// #figure(
//   caption: [Additional benchmarks for the OT protocol],
//   table(
//     columns: 4,
//     align: right,
//     stroke: none,
//     table.hline(stroke: 0.8pt),
//     table.header[AND gates][Time (ms)][Comm. (KB)][Rounds],
//     table.hline(stroke: 0.5pt),
//     [$10^3$], [12.1], [32], [4],
//     [$10^4$], [98.7], [320], [4],
//     [$10^5$], [991.0], [3200], [4],
//     table.hline(stroke: 0.8pt),
//   ),
// )
