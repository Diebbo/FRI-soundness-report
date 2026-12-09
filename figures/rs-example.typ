// Reed-Solomon example over F_17, L = <2> (|L| = 8), d = 2 (rate 1/4).
// Row f : codeword of 3 + X.
// Row f': f with one value changed (distance 1/8 from f).
// Row g : codeword of 2 + 2X, agrees with f only at x = 1 (distance 7/8).
#import "@preview/cetz:0.4.2"

#let rs-example-figure(accent: rgb(30, 70, 140)) = cetz.canvas(length: 0.8cm, {
  import cetz.draw: *

  let xs = (1, 2, 4, 8, 16, 15, 13, 9)
  let f = (4, 5, 7, 11, 2, 1, 16, 12)
  let fp = (0, 5, 7, 11, 2, 1, 16, 12)
  let g = (4, 6, 10, 1, 0, 15, 11, 3)

  let w = 1.0 // cell width
  let h = 0.7 // cell height
  let x0 = 0

  // header: the evaluation points
  content((x0 - 0.9, 0), text(size: 8pt, fill: gray.darken(30%))[$x$])
  for (i, x) in xs.enumerate() {
    content((x0 + (i + 0.5) * w, 0), text(size: 8pt, fill: gray.darken(30%))[$#x$])
  }

  let rows = (
    ($f$, f, $3 + X$, none),
    ($f'$, fp, [not a codeword], $Delta(f', f) = 1\/8$),
    ($g$, g, $2 + 2X$, $Delta(g, f) = 7\/8$),
  )

  for (r, (name, vals, poly, dist)) in rows.enumerate() {
    let y = -(r + 1) * (h + 0.25)
    content((x0 - 0.9, y), name)
    for (i, v) in vals.enumerate() {
      let differs = v != f.at(i)
      let fill = if r == 1 and differs { accent } else if differs { gray.lighten(70%) } else { white }
      rect(
        (x0 + i * w, y - h / 2),
        (x0 + (i + 1) * w, y + h / 2),
        fill: fill,
        stroke: 0.5pt + black,
      )
      content(
        (x0 + (i + 0.5) * w, y),
        text(size: 9pt, fill: if r == 1 and differs { white } else { black })[$#v$],
      )
    }
    content((x0 + 8 * w + 0.3, y), anchor: "west", text(size: 8pt)[#poly])
    if dist != none {
      content((x0 + 8 * w + 3.4, y), anchor: "west", text(size: 8pt, fill: accent)[#dist])
    }
  }
})
