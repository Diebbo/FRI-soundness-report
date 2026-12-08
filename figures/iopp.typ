// IOPP interaction: P sends oracle strings pi_1..pi_k, V sends challenges
// alpha_i and, at the end, queries a few positions of each oracle.
#import "@preview/cetz:0.4.2"

#let iopp-figure(accent: rgb(30, 70, 140)) = cetz.canvas(length: 0.62cm, {
  import cetz.draw: *

  let ncells = 8
  let cw = 0.75 // cell width
  let ch = 0.6 // cell height
  let x0 = 3.4 // left edge of the oracle strings
  let xV = x0 + ncells * cw + 2.6 // verifier lifeline
  let xP = 0

  // An oracle string: a row of cells holding bits; `hits` are the queried
  // positions (0-based) and get highlighted.
  let oracle(y, name, bits, hits) = {
    for (j, b) in bits.enumerate() {
      let hit = j in hits
      rect(
        (x0 + j * cw, y - ch / 2),
        (x0 + (j + 1) * cw, y + ch / 2),
        fill: if hit { accent.lighten(75%) } else { white },
        stroke: if hit { 0.8pt + accent } else { 0.5pt },
        name: name + "-" + str(j),
      )
      content((x0 + (j + 0.5) * cw, y), text(size: 9pt, str(b)))
    }
  }

  // Lifelines
  let top = 0.9
  let bottom = -7.5
  rect((xP - 0.8, top), (xP + 0.8, top + 1), radius: 0.15, stroke: 0.6pt)
  content((xP, top + 0.5), $sans(P)$)
  rect((xV - 0.8, top), (xV + 0.8, top + 1), radius: 0.15, stroke: 0.6pt)
  content((xV, top + 0.5), $sans(V)$)
  line((xP, top), (xP, bottom), stroke: (
    paint: gray,
    dash: "dashed",
    thickness: 0.5pt,
  ))
  line((xV, top), (xV, bottom), stroke: (
    paint: gray,
    dash: "dashed",
    thickness: 0.5pt,
  ))

  // Input oracle y (given to V as an oracle, not read in full)
  let rows = (
    (
      y: 0,
      name: "y",
      label: $cal(y)$,
      bits: (1, 0, 1, 1, 0, 0, 1, 0),
      hits: (2, 5),
    ),
    (
      y: -2.6,
      name: "p1",
      label: $pi_1$,
      bits: (0, 1, 1, 0, 1, 0, 0, 1),
      hits: (1, 6),
    ),
    (
      y: -6,
      name: "pk",
      label: $pi_k$,
      bits: (0, 0, 1, 0, 1, 1, 1, 0),
      hits: (4,),
    ),
  )

  // Rounds: alpha_i from V to P, then P writes oracle pi_i
  let alphas = (none, $alpha_1$, $alpha_k$)
  for (i, r) in rows.enumerate() {
    oracle(r.y, r.name, r.bits, r.hits)
    content((x0 - 0.15, r.y), anchor: "east", r.label)
    if i > 0 {
      let ya = r.y + 0.95
      line(
        (xV, ya),
        (xP, ya),
        mark: (end: "stealth", fill: black),
        stroke: 0.6pt,
      )
      content(((xP + xV) / 2, ya), anchor: "south", padding: 0.08, alphas.at(i))
      // P "writes" the oracle
      line(
        (xP, r.y),
        (x0 - 0.9, r.y),
        mark: (end: "stealth", fill: black),
        stroke: 0.6pt,
      )
    }
  }

  // Dots between pi_2 and pi_k
  content(((x0 + ncells * cw / 2), -4), $dots.v$)
  content((xP + 0.35, -4), $dots.v$)

  // Query phase: V reads a few positions of every oracle
  for r in rows {
    for j in r.hits {
      bezier(
        (xV, r.y - 0.2),
        (r.name + "-" + str(j) + ".south"),
        (x0 + (j + 0.5) * cw + 0.6 * (xV - x0 - (j + 0.5) * cw), r.y - 0.95),
        stroke: (paint: accent, thickness: 0.6pt, dash: "dotted"),
        mark: (end: "stealth", fill: accent),
      )
    }
  }
  content((xV + 0.25, -0.2), anchor: "west", text(
    fill: accent,
    size: 8pt,
  )[queries])

  // Decision
  content((xV, bottom - 0.45), $b in {0, 1}$)
})
