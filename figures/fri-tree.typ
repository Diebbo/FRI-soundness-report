// FRI folding tree for m_i = 2, |L_0| = 8, k = 3, with one query path.
// Domain points are written as exponents of omega, a generator of L_0.
// Within each level the order is bit-reversed so that every block
// {x, -x} = block(L_i, 2, x^2) sits next to each other and the tree is planar.
#import "@preview/cetz:0.4.2"

#let fri-tree-figure(accent: rgb(30, 70, 140)) = cetz.canvas(length: 0.62cm, {
  import cetz.draw: *

  // exponents of omega at each level, in tree order
  let levels = (
    (0, 4, 2, 6, 1, 5, 3, 7),
    (0, 4, 2, 6),
    (0, 4),
    (0,),
  )
  // queried leaf s = omega^5: queried blocks per level (indices into levels)
  let path = ((4, 5), (2, 3), (0, 1), (0,))
  // node each block folds into (index in the next level)
  let child = (2, 1, 0)

  let gap = 1.25 // horizontal distance between leaves
  let w = 1.0
  let h = 0.62
  let dy = 2.0
  let xs = ((range(8).map(j => j * gap)),)
  for l in range(1, 4) {
    let prev = xs.at(l - 1)
    xs.push(range(int(prev.len() / 2)).map(j => (prev.at(2 * j) + prev.at(2 * j + 1)) / 2))
  }
  let ypos(l) = -l * dy

  // tree edges: each child pair -> its parent (the fold of the block)
  for l in range(1, 4) {
    for (j, x) in xs.at(l).enumerate() {
      let on-path = j == child.at(l - 1)
      for c in (2 * j, 2 * j + 1) {
        line(
          (xs.at(l - 1).at(c), ypos(l - 1) - h / 2),
          (x, ypos(l) + h / 2),
          stroke: if on-path { 1.1pt + accent } else { 0.4pt + gray },
        )
      }
    }
  }

  // block brackets on the queried pairs
  for l in range(3) {
    let (a, b) = path.at(l)
    let xa = xs.at(l).at(a) - w / 2 - 0.08
    let xb = xs.at(l).at(b) + w / 2 + 0.08
    rect(
      (xa, ypos(l) - h / 2 - 0.1),
      (xb, ypos(l) + h / 2 + 0.1),
      radius: 0.15,
      stroke: (paint: accent, dash: "dashed", thickness: 0.6pt),
    )
  }

  // cells
  for (l, lvl) in levels.enumerate() {
    for (j, e) in lvl.enumerate() {
      let x = xs.at(l).at(j)
      let q = j in path.at(l)
      rect(
        (x - w / 2, ypos(l) - h / 2),
        (x + w / 2, ypos(l) + h / 2),
        fill: if q { accent.lighten(75%) } else { white },
        stroke: if q { 0.8pt + accent } else { 0.5pt },
      )
      // L_l = <omega^(2^l)>, so its points are omega^(e) with e a multiple of 2^l
      content((x, ypos(l)), text(size: 8pt, $omega^#e$))
    }
  }

  // left labels: oracle and domain
  let xl = -1.3
  for l in range(4) {
    content((xl, ypos(l)), anchor: "east", $f_#l : cal(L)_#l$)
  }
  // right labels: challenges between levels, sizes
  let xr = xs.at(0).at(7) + 1.2
  for l in range(4) {
    content((xr, ypos(l)), anchor: "west", text(size: 8pt, fill: gray.darken(30%))[$|cal(L)_#l| = #levels.at(l).len()$])
  }
  for l in range(1, 4) {
    content(
      (xr + 0.1, ypos(l) + dy / 2),
      anchor: "west",
      text(size: 9pt)[$alpha_#l$],
    )
    line((xr, ypos(l - 1) - h / 2 - 0.1), (xr, ypos(l) + h / 2 + 0.1), mark: (end: "stealth", fill: black), stroke: 0.5pt)
  }

  // query annotation
  let sx = xs.at(0).at(5)
  line((sx, ypos(0) + h / 2 + 0.9), (sx, ypos(0) + h / 2 + 0.05), mark: (end: "stealth", fill: accent), stroke: 0.7pt + accent)
  content((sx, ypos(0) + h / 2 + 0.95), anchor: "south", text(size: 8pt, fill: accent)[$s = omega^5$])
})
