// Squaring map on the roots of unity: H -> H^2 -> H^4 -> H^8, |H| = 8.
// Antipodal pairs {x, -x} are joined by a chord; both collapse to x^2.
// The highlighted path (omega^1, omega^5 -> omega^2 -> omega^4 -> 1) is the
// same one queried in the FRI folding tree.
#import "@preview/cetz:0.4.2"

#let fft-circle-figure(accent: rgb(30, 70, 140)) = cetz.canvas(length: 0.8cm, {
  import cetz.draw: *

  let r = 1.15
  let step = 5.3
  // exponents of omega (a primitive 8th root) present at each level
  let levels = (range(8), (0, 2, 4, 6), (0, 4), (0,))
  let names = ($H$, $H^2$, $H^4$, $H^8$)
  // highlighted points per level
  let hot = ((1, 5), (2, 6), (0, 4), (0,))
  let hot-image = (none, 2, 4, 0) // the image of the previous hot pair

  let pt(c, e) = {
    let a = e * 45deg
    (c.at(0) + r * calc.cos(a), c.at(1) + r * calc.sin(a))
  }
  let lab(c, e) = {
    let a = e * 45deg
    (c.at(0) + (r + 0.42) * calc.cos(a), c.at(1) + (r + 0.42) * calc.sin(a))
  }

  for (l, lvl) in levels.enumerate() {
    let c = (l * step, 0)
    circle(c, radius: r, stroke: 0.5pt + gray)

    // chords between antipodal pairs x, -x = omega^(e), omega^(e+4)
    if lvl.len() > 1 {
      for e in lvl.filter(e => e < 4) {
        let is-hot = e in hot.at(l)
        line(
          pt(c, e),
          pt(c, e + 4),
          stroke: if is-hot { 0.9pt + accent } else { (paint: gray, thickness: 0.4pt, dash: "dashed") },
        )
      }
    }

    // points
    for e in lvl {
      let is-hot = e in hot.at(l)
      circle(
        pt(c, e),
        radius: 0.085,
        fill: if is-hot { accent } else { white },
        stroke: if is-hot { 0.6pt + accent } else { 0.6pt + black },
      )
      let label = if e == 0 { $1$ } else if e == 4 { $-1$ } else { $omega^#e$ }
      content(lab(c, e), text(size: 8pt, fill: if is-hot { accent } else { black }, label))
    }

    // caption under each circle
    content((c.at(0), -r - 0.85), [#names.at(l) #h(0.2em) #text(size: 8pt, fill: gray.darken(30%))[$(|#names.at(l)| = #lvl.len())$]])

    // squaring arrow to the next circle
    if l < 3 {
      let x0 = c.at(0) + r + 0.8
      let x1 = c.at(0) + step - r - 1.0
      line((x0, 0), (x1, 0), mark: (end: "stealth", fill: black), stroke: 0.6pt)
      content(((x0 + x1) / 2, 0.15), anchor: "south", text(size: 9pt, $x |-> x^2$))
    }
  }
})
