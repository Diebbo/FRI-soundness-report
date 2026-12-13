// Reed-Solomon example over F_17, L = <2> = {1, 2, 4, 8, 16, 15, 13, 9}, d = 2 (rate 1/4).
// Graph of the two lines f = 3 + X and g = 2 + 2X evaluated on L.
// Faint dashed segments: the real lines reduced mod 17 (they wrap around).
// The two codewords agree only at x = 1 (the point (1, 4)).
// f' is f with its value at x = 1 changed from 4 to 0.
#import "@preview/cetz:0.4.2"

#let rs-example-figure(accent: rgb(30, 70, 140)) = cetz.canvas(length: 0.36cm, {
  import cetz.draw: *

  let p = 17
  let xs = (1, 2, 4, 8, 16, 15, 13, 9)
  let fpoly(x) = calc.rem(3 + x, p)
  let gpoly(x) = calc.rem(2 + 2 * x, p)
  let gcol = rgb(200, 90, 40)
  let tick = text.with(size: 6.5pt, fill: gray.darken(30%))

  // highlight the columns of the evaluation domain L
  for x in xs {
    rect((x - 0.4, -0.5), (x + 0.4, p - 0.5), fill: accent.lighten(92%), stroke: none)
  }

  // light grid over F_17 x F_17
  for i in range(p) {
    line((i, -0.5), (i, p - 0.5), stroke: 0.2pt + gray.lighten(60%))
    line((-0.5, i), (p - 0.5, i), stroke: 0.2pt + gray.lighten(60%))
  }

  // axes
  line((-0.5, -0.5), (p - 0.3, -0.5), mark: (end: "stealth", fill: black), stroke: 0.5pt)
  line((-0.5, -0.5), (-0.5, p - 0.3), mark: (end: "stealth", fill: black), stroke: 0.5pt)
  content((p + 0.2, -0.5), anchor: "west", text(size: 8pt)[$x$])
  content((-0.5, p + 0.1), anchor: "south", text(size: 8pt)[$y$])
  for i in range(0, p, step: 2) {
    content((-0.9, i), anchor: "east", tick[$#i$])
  }
  for i in range(p) {
    let inL = xs.contains(i)
    content((i, -1.2), anchor: "north",
      text(size: 6.5pt, fill: if inL { accent } else { gray.darken(10%) },
        weight: if inL { "bold" } else { "regular" })[$#i$])
  }

  // the real lines y = a + b x, reduced mod 17 (one segment per wrap)
  let wrapped(a, b, col) = {
    let k = 0
    while true {
      // segment where 0 <= a + b x - 17 k < 17, clipped to x in [0, 16]
      let x-lo = calc.max(0, (17 * k - a) / b)
      let x-hi = calc.min(16.4, (17 * k + 16.5 - a) / b)
      if x-lo >= 16.4 { break }
      if x-hi > x-lo {
        line((x-lo, a + b * x-lo - 17 * k), (x-hi, a + b * x-hi - 17 * k),
          stroke: (paint: col.lighten(40%), thickness: 0.5pt, dash: "dashed"))
      }
      k += 1
    }
  }
  wrapped(3, 1, accent)
  wrapped(2, 2, gcol)

  // codeword points on L
  for x in xs {
    let (yf, yg) = (fpoly(x), gpoly(x))
    rect((x - 0.32, yg - 0.32), (x + 0.32, yg + 0.32), fill: gcol, stroke: none)
    circle((x, yf), radius: 0.36, fill: accent, stroke: none)
  }

  // f': f with the value at x = 1 changed from 4 to 0
  circle((1, 0), radius: 0.36, fill: white, stroke: 0.9pt + accent)
  line((1, 3.5), (1, 0.6), mark: (end: "stealth", fill: accent), stroke: 0.5pt + accent)

  // the unique common point
  circle((1, 4), radius: 0.75, stroke: 0.6pt + black)

  // legend
  let lx = p + 1.5
  let ly = p - 2
  circle((lx, ly), radius: 0.36, fill: accent, stroke: none)
  content((lx + 0.8, ly), anchor: "west", text(size: 8pt)[$f = 3 + X$])
  rect((lx - 0.32, ly - 2.32), (lx + 0.32, ly - 1.68), fill: gcol, stroke: none)
  content((lx + 0.8, ly - 2), anchor: "west", text(size: 8pt)[$g = 2 + 2X$])
  circle((lx, ly - 4), radius: 0.36, fill: white, stroke: 0.9pt + accent)
  content((lx + 0.8, ly - 4), anchor: "west", text(size: 8pt)[$f'$: $f$ with one value changed])
  circle((lx, ly - 6), radius: 0.6, stroke: 0.6pt + black)
  content((lx + 0.8, ly - 6), anchor: "west", text(size: 8pt)[$f$ and $g$ agree only at $x = 1$])
  content((lx - 0.4, ly - 8.5), anchor: "north-west", text(size: 7.5pt, fill: gray.darken(30%))[
    #set par(leading: 0.45em)
    #box(width: 5.6cm)[Shaded columns: the domain #text(fill: accent)[$cal(L) = chevron.l 2 chevron.r$]. \ Dashed: the lines over $RR$, wrapped mod $17$.]
  ])
})
