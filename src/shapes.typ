// SCU curve maths (TikZ, y up, theta in degrees). TikZ `smooth` is approximated by straight segments.

#let rT(t) = (2 + calc.pow(2, calc.sin(3 * t))) / 2
#let rTP(t) = (2 + calc.pow(2, calc.sin(3 * (t + 180deg)))) / 2
#let rF(t) = (2 + calc.pow(2, calc.sin(5 * t))) / 2
#let rFP(t) = (2 + calc.pow(2, calc.sin(5 * (t + 180deg)))) / 2
#let cx(r, t) = r * calc.cos(t) / 1.12
#let cyu(r, t) = (r * calc.sin(t) - 0.88) / 1.12
#let cyd(r, t) = (r * calc.sin(t) + 0.88) / 1.12

/// n+1 points of f(t) for t from `from` to `to`.
#let sample(f, from, to, n) = range(n + 1).map(i => f(
  from + (to - from) * i / n,
))

/// Closed filled polygon from an array of (x, y) points.
#let poly(points, fill: none, stroke: none) = {
  place(top + left, curve(
    fill: fill,
    stroke: stroke,
    curve.move(points.first()),
    ..points.slice(1).map(p => curve.line(p)),
    curve.close(),
  ))
}

/// Open polyline.
#let polyline(points, stroke: 1pt) = {
  place(top + left, curve(
    stroke: stroke,
    curve.move(points.first()),
    ..points.slice(1).map(p => curve.line(p)),
  ))
}

/// Page size of the 16:9 Beamer frame (160 mm x 90 mm).
#let page-w = 453.54
#let page-h = 255.12

/// Points of a parametric curve f(t) -> (x, y) in plain numbers; returns pt tuples.
#let curve-pts(f, from, to, n: 40) = sample(f, from, to, n).map(p => (
  p.at(0) * 1pt,
  p.at(1) * 1pt,
))

/// Link whose clickable area covers the glyphs. Chrome text uses zero-height text
/// edges (see `at-baseline`), so a plain `link` would only cover the baseline.
/// `size` is the font size of `body` in pt.
#let hit-link(dest, body, size) = context {
  let w = measure(body).width
  box(width: w, {
    body
    place(top + left, dy: -0.85 * size * 1pt, link(dest, box(
      width: w,
      height: 1.2 * size * 1pt,
    )))
  })
}

/// Place `body` so its baseline sits at page y and its left edge at page x.
#let at-baseline(x, y, body) = place(top + left, dx: x * 1pt, dy: y * 1pt, {
  set text(top-edge: "baseline", bottom-edge: "baseline")
  body
})

/// Same, but the right edge of `body` sits at page x `xr`.
#let at-baseline-right(xr, y, body) = place(
  top + right,
  dx: -(page-w - xr) * 1pt,
  dy: y * 1pt,
  {
    set text(top-edge: "baseline", bottom-edge: "baseline")
    body
  },
)

/// Absolute rectangle in page coordinates (numbers in pt).
#let abs-rect(x, y, w, h, fill: none, stroke: none, radius: 0pt) = place(
  top + left,
  dx: x * 1pt,
  dy: y * 1pt,
  rect(
    width: w * 1pt,
    height: h * 1pt,
    fill: fill,
    stroke: stroke,
    radius: radius,
  ),
)
