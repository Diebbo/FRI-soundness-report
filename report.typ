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
  A short summary (roughly 100--200 words) of the problem you studied, what you did, and the main outcome. Write this last.
  The title and abstract can be on a title page that doesn't count to the page limit.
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

- what is the problem? Interactive Proof of Proximity (IPPs) are a class of protocols that allow a prover to convince a verifier that a function is close to a low-degree polynomial, without revealing the polynomial itself. The FRI protocol is an efficient IPP that has applications in zero-knowledge proofs and verifiable computation.
- state of the art
- building block for a SNARK

// Explain the problem you studied and why it is interesting. Give the reader
// enough context to understand what follows, and then state concretely what
// the project does. A good introduction answers three questions:
// _What is the problem? Why does it matter? What did you do about it?_
//
// For example, secure two-party computation allows two parties $PA$ and $PB$
// holding inputs $x$ and $y$ to learn $f(x,y)$ without revealing anything
// else~@FOCS:Yao86 @STOC:GolMicWig87. Modern protocols are practical for many
// applications~@EvansKolesnikovRosulek18, but ...
//
// #paragraph[Contributions.][
//   List what the report contains, for example, as a short list with
//   pointers to the relevant sections, e.g.
// ]
// - We present the protocol of~@C:IKNP03, run it backwards, and prove it secure against the _Italian adversary_, who spends too much time thinking about hand gestures to learn anything useful.
// - We implement the OT protocol in Rust and observe that, when running over a network that passes through the Friday bar, a receiver almost always forgets which message it asked for (@sec:implementation).

// =====================================================================
= Preliminaries <sec:prelim>
// =====================================================================

In this section, we are going to introduce all of the building blocks that FRI utilizes.

== Field and Root of Unity


When we talk about the FRI protocol we're always working in a finite field $F_p$ where $p$ is a prime number. Moreover, we also want $FF$ to have be a multiplicative group of order $p-1$ s.t. for each $n$ that divides $p-1$ there exists a unique subgroup $H$ ($|H|=n$) generated by a primitive $n$-th root of unity $omega$ s.t. $omega^n = 1$ and $omega^i != 1$ for $0 < i < n$.

Therefore, most of the primes that we will be working with are of the form $2^k | p - 1$ and $n=2^k$. Because $omega^(n/2) = -1$ hence, $H$ is closed under negation: $forall x in H => -x in H$.

One last thing that we might want to notice is that, give a group H, the map $forall x in H. x |-> x^2$ halves the group size. This is due to the fact that $x^2 = y^2 => x = y or x = -y$ and $-y in H$.


== FFT

In the crypto courses, we've seen many time the concept of polynomial interpolation and evaluation in all sort of applications, but a naive approach to evaluate a polynomial of degree $n-1$ at $n$ points would take $O(n^2)$ time.
The Fast Fourier Algortihm (FFT) was the state of the art algirithm to transpose a polynomial between the two different representations - from its coefficients to its evaluations in only $O(n log n)$ time (let us note that recent open AI paper have brought down the time complexity to $O(n (log n)^(1-epsilon))$ for some very small $epsilon$).

// TODO: say somthing about the matrix r.u. multiplication

Let us consider the polynomial $f(X) = sum_i^n a_i X^i$ of degree $n-1$. The trick that makes this algorithm possible is that we can split the polynomial into two polynomials of half the degree, one with the even coefficients and one with the odd coefficients. Let us denote $f_e (X) = c_0 + sum_(i=1)^(n/2) a_(2 i) X^i$ and $f_o (X) = c_1 + sum_(i=1)^(n/2) a_(2 i+1) X^i$. We can then write $ f(X) = f_e (X^2) + X f_o (X^2) $.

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
+ Combine each pair $(f(x), f(-x))$ that costs one multiplication and two additions.

The recurrence $T(n) = 2T(n\/2) + O(n)$ gives $O(n log n)$. The inverse direction (evaluations to coefficients, i.e. interpolation) is the same algorithm run with $omega^(-1)$ and a final division by $n$.


== IOPP

#let yy = $cal(y)$
#import "figures/iopp.typ": iopp-figure

Interactive oracle proof of proximity are a special special type of interactive proofs, where the Prover outputs multiple oracles that the verifier queries at different (random) position, in order to get convinced of the Prover Statement (within a certain probability bound).


The inherit the properties of IO - namely completeness and soundness adapting them to the concept of proximity. Let us know formilize this concept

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
#definition(title: [Ineractive oracle proof of proximity])[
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

== Non-Interactive Proofs

Another strenght of the FRI protocol is that it can be made non-interactive using the Fiat-Shamir heuristic. This allows to transform an interactive proof into a non-interactive one by replacing the verifier's random challenges with a hash of the transcript so far. The security of this transformation relies on the random oracle model, where the hash function is modeled as a truly random function.

This transformation is particularly useful in the context of zero-knowledge proofs and verifiable computation, where non-interactive proofs are often more practical and efficient. // add citation

== Error Correction Codes

Finally, we address the elephant in the room: the Reed Solomon error correction code.

- why do we need them
- properties of RS
- what's the rate
- give an example

#line(length: 100%)

== Security model


/* State which adversary model you work in (semi-honest, malicious, how many corruptions etc.) and which security definitions you require.
If you need to specify ideal functionalities, you can use a special environment as in @func:ot.

#functionality[Oblivious transfer $cF_"OT"$][
  The functionality interacts with a sender $PP(S)$, a receiver $PP(R)$,
  and the adversary $Sim$.
  - On input $(sans("send"), m_0, m_1)$ from $PP(S)$, where
    $m_0, m_1 in bits^ell$, store $(m_0, m_1)$ and ignore further
    $sans("send")$ messages.
  - On input $(sans("choose"), b)$ from $PP(R)$, where $b in bits$,
    store $b$ and ignore further $sans("choose")$ messages.
  - Once both $(m_0, m_1)$ and $b$ are stored, send $(sans("output"), m_b)$
    to $PP(R)$.
] <func:ot>

#definition(title: [IND-XYZ Security of Functional Encryption])[
  A functional encryption scheme satisfies IND-XYZ security if no PPT adversary can distinguish between a real ciphertext and one that decrypts to some fixed function of the letters X, Y and Z.
] <def:FE>

#remark[
  The above definition may be incorrect.
] */

// =====================================================================
= The Construction <sec:construction>
// =====================================================================
== Folding Polynomials?

The genious of the FRI protocol (and more in general of the FFT) is the ability to fold a polynomial of degree $d$ into a polynomial of degree $d/2$ by evaluating it at the points $x$ and $-x$. By construction, we chose the evaluation points to be a multiplicative coset $H$ of size $n = 2^k$ and therefore, the squares of the evaluation points form a new multiplicative coset $H^2$ of size $n/2$. This allows us to define a folding operation that takes as input a polynomial $f$ of degree $d$ and outputs a new polynomial $g$ of degree $d/2$ defined as follows:
$
  g(x) = f_e(x^2) + alpha f_o(x^2)
$

Let us now define the Block and Folding operation more formally:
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

It's now time to wrap up all of the notions and building blocks that we have introduced in the previous section and describe the FRI protocol. The initial settings of the protocols include a field $FF$, a multiplicative coset /* add what it is */ $cal(L)_(0)$ an initial degree bound and the initial code $C_(0):=RS[FF, cal(L)_(0), d_(0)]$ that has rate $rho:=d_(0)/cal(L)_(0)$

#paragraph[Cosets.][
  A coset is a set of the form $g H$ where $H$ is a subgroup of $FF^*$ and $g in FF^*$. In other words is a subgroup of the multiplicative group of the field $FF$ shifted by a fixed element $g$.
]

We might also want to introduce some parameters that will be used in the protocol, such as the number of rounds $k$, the number of queries $t$ and a sequence of folding factors $m_1, ..., m_(k) in NN$ s.t. the order of $cal(L)_0$ is divisible by $product_i^(k)m_(i)$.


Let's also note that at each level $i in [k]$ the protocol will define a new code $C_(i):=RS[FF, cal(L)_(i), d_(i)]$ where $cal(L)_(i)$ is a multiplicative coset of size $|cal(L)_(i)| = (|cal(L)_(i-1)|) / m_(i)$ and $d_(i) = d_(i-1)/m_(i)$.

An example construction is shown in @prot:and.

#protocol[FRI protocol][
  *Inputs:* Prover holds $f_(0):cal(L)_(0)->FF$, where $f_(0) in cal(C)_(0)$
  *Output:* Verifier outputs *accept* or *reject*.
  + *Folding phase* $forall i in [k]$
    + The verifier sends a folding Challenge $alpha_i <- FF$
    + The prover computes $f_(i) = fold(f_(i-1), alpha_i)$ and sends it to the verifier.
  + *Quey phase*
    + For every repetition $j in [t]$ the verifier samples a random position $s_j in cal(L)_(0)$ and queries $alpha_(k+1):=(s_(1),..., s_(t))$
  + *Decision*
    + check that the final $f_k in cal(C)_(k)$
    + locally check that the folding was done correctly for all the queried positions.

] <prot:and>

#paragraph[Correctness.][
  We argue that the protocol is correct, i.e. if the prover is honest and follows the protocol i.e. the polynomial $f_(0)$ is indeed in the code $C_(0)$, then the verifier will always accept w.p. $1$. This is because the folding operation preserves the property of being a codeword in the Reed-Solomon code(see @remark:folding), and the final check ensures that the final polynomial is indeed in the code.
  Moreover, the local checks ensure that the folding was done correctly for all the queried positions, which guarantees that the prover claim.

  Let us argue how the local checks work: for every evaluation of the polynomial $f(x), f(-x)$ I can compute the value of the folded polynomial my evaluating the polynomial $hat(p)_(f,y)(alpha)$ where $y = x^2$. Namely:
  $
    f(x) = f_e (x^2) + x f_o (x^2), quad f(-x) = f_e (x^2) - x f_o (x^2) => \
    f_e (x^2) = (f(x) + f(-x))/2, quad f_o (x^2) = (f(x) - f(-x))/(2 x)
  $
]

We will discuss the soundness of the protocol in @sec:security.

#paragraph[Complexity.][
  Let us compute the Prover and Verifier complexity as well as the communication complexity of the protocol.

  The prover needs to compute $k$ folding operations, each of which has $O(|cal(L)_(i)|)$ points to interpolate.
  The Verifier, for each folding round, picks a random elemnt $alpha_i$ and receives the folded polynomial $f_(i)$, which is of size $|cal(L)_(i)|$. The verifier then performs $t$ queries to check the correctness of the folding. $O(t k)$ queries are made in total, and each query requires $O(k)$ time to check the folding. Therefore, the total complexity for the verifier is $O(t k^2)$.

  The communication complexity is dominated by the size of the folded polynomials sent by the prover, which is $O(sum_i |cal(L)_(i)|) = O(|cal(L)_(0)|)$, since the sizes of the cosets decrease geometrically.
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

In this section, we analyze the security of the protocol aka its soundness. During many courses, we've got used to the notion of overall soundness, but in this case we want to be more precise and define the notion of _local soundness_ (round-by-round) paired with a state function.

== Sound a step at the time
In this model, we consider a possibly malicious Prover that tries to convince a Verifier although the "closeness" bound is false, moreover $f$ doesn't belong to $cal(C)_(0)$. Because the protocol flow has multiple interactions, it may come natural to consider a state function that encapsulate the outcome of the game, based on the current evolution of the protocol. Hence, this allows us to think about the protocol flow as some sort of Turing Machine where the Prover wins if the final state is an accepting state and the Verifier wins if the final state is a rejecting state. Following @GMW25, which takes the notion from @STOC:CCHLRR19, the state function can be defined as follows:

#let State = $sans("State")$
#let tr = $"tr"$
#definition(title: [State function])[
  Let $(P, V)$ be an IOPP for a relation $Rel = {(xx, yy, ww)}$. A _state function_ for $(P, V)$ is a (possibly inefficient) function $State$ that takes as input $xx$, $yy$ and a partial transcript $tr$, and outputs a bit $State(xx, yy, tr) in {0, 1}$.
] <def:state>

Intuitively, state $0$ means that the prover is about to lose, and state $1$ means that either the input was honest, $(xx, yy) in L(Rel)$, or the prover got lucky in some earlier round. And we want to make sure it has the following properties:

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


== Green path to soundness

In this high level overview, it comes very handy to abstract from the notion of polynomials and think about the protocol as a tree where each level of nodes is a block of points and each edge is a folding operation(see @fig:fri-tree). Over this tree, we can assign at each node a color, either green or red, depending on whether the polynomial is consistent with the code or not. The root of the tree is green if and only if the polynomial is in the code.
The point of this method is that allows us to change the point of view of the original problem to the following: there exists a path in the graph that leads to a red node? How do the colors propagate?

The answer is well explained in @GMW25 but a short answer is:
+ we have a red leaf if the sampled point is inconsistent with the code
+ red nodes propagates upwards: an incorrect folding will produce two values non consistent with the code.
+ We would ideally want green to propagate upwards as well, but we can only bound a more relaxed property: If all layers of the green subgraph are large enough, then agreement propagates upwards through the green subgraph.

More formally:
// TODO: insert conditions that include theta bound

== Probabilistic analysis

Let's now go back to
- both on folding and query rounds

- closer inspection of the probabilities


// =====================================================================
= Implementation and Experiments <sec:implementation>
// =====================================================================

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

// Summarise what you did and what you learned. Be honest about limitations:
// what did you not manage to do, what remains unclear, and what would you do
// next with more time? Pointing out weaknesses in your own work is a sign of
// understanding, not of failure.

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

State what each group member contributed, for example by section or by
task (reading, writing, implementation, experiments, proofs). Also state
which parts of the report or code were produced with substantial help from
AI tools, and how you verified them. For example:

// - *Alice:* Sections #ref(<sec:prelim>, supplement: none) and #ref(<sec:security>, supplement: none)\; proof of @thm:and.
// - *Bob:* Implementation and @sec:implementation.
// - *Charlie:* Sections #ref(<sec:intro>, supplement: none) and #ref(<sec:construction>, supplement: none)\; benchmarking scripts.
// - *AI tools:* GPT-6.1 Sol was used to improve the wording of @sec:intro and to check the proof of @thm:and. Claude Opus 5.5 was used to assist with the implementation of @prot:and.
//   All suggestions were checked and edited by us.
//
= Details on Security Analysis <app:security>

Appendices may contain material that supports the main text but is not needed to follow it.
E.g. full security or correctness proofs of results that are only sketched in the main text, additional experiments, or details of security games.
Everything that is needed to understand the core contributions of the project should appear in the main text.

= Additional Benchmarks <app:benchmarks>

#show figure.where(kind: table): set figure.caption(position: top)
#figure(
  caption: [Additional benchmarks for the OT protocol],
  table(
    columns: 4,
    align: right,
    stroke: none,
    table.hline(stroke: 0.8pt),
    table.header[AND gates][Time (ms)][Comm. (KB)][Rounds],
    table.hline(stroke: 0.5pt),
    [$10^3$], [12.1], [32], [4],
    [$10^4$], [98.7], [320], [4],
    [$10^5$], [991.0], [3200], [4],
    table.hline(stroke: 0.8pt),
  ),
)
