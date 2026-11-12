// Title page painting. Coordinates are page points (top-left origin), measured from SCU main.pdf page 1.
#import "shapes.typ": *
#import "fonts.typ": sizes
#import "colors.typ": tint

#let streaks = (
  // (xori, xlen, lw, yoff, amp, opa, color)
  (0.8398, 0.1115, 1.094, 0.0041, 0.1542, 0.518, "inter"),
  (0.8776, 0.1384, 0.592, 0.0104, 0.0843, 0.392, "bg"),
  (0.7723, 0.1743, 1.596, 0.0009, 0.1901, 0.582, "inter"),
  (0.8451, 0.1058, 0.740, 0.0135, 0.0500, 0.330, "bg"),
  (0.8580, 0.1394, 0.560, 0.0154, 0.0294, 0.293, "inter"),
  (0.8963, 0.1336, 0.453, 0.0001, 0.1991, 0.598, "bg"),
  (0.8928, 0.0963, 0.839, 0.0180, 0.0004, 0.241, "bg"),
  (0.8360, 0.1123, 0.478, 0.0117, 0.0701, 0.366, "inter"),
  (0.7428, 0.0869, 0.895, 0.0007, 0.1918, 0.585, "bg"),
  (0.8768, 0.1389, 1.040, 0.0171, 0.0100, 0.258, "bg"),
)

/// Curve points x in [x1, x2], y = H - g(x) * H, as pt tuples.
#let band-pts(g, x1, x2, n: 60) = range(n + 1).map(i => {
  let x = x1 + (x2 - x1) * i / n
  (x * page-w * 1pt, (page-h - g(x) * page-h) * 1pt)
})

#let paint-band(pal) = {
  let base = (0.03 * page-h) // closing line offset from the bottom
  let floor-y = (page-h - base) * 1pt
  let intersperse = pal.intersperse
  let transparent(c) = rgb(c).transparentize(100%)

  // 1. Soft high swell under the band.
  let p1 = band-pts(x => 0.04 + 0.15 * calc.pow(x, 4), 0, 1.02)
  poly(
    p1 + ((1.02 * page-w * 1pt, floor-y), (0pt, floor-y)),
    fill: gradient.linear(
      rgb(intersperse),
      transparent(intersperse),
      angle: -6deg,
    ),
  )
  // 2. Low-left swell.
  let p2 = band-pts(x => 0.03 + 0.02 * calc.exp(-5 * x), 0, 0.4)
  poly(
    p2 + ((0.4 * page-w * 1pt, floor-y), (0pt, floor-y)),
    fill: gradient.linear(pal.primary, intersperse, angle: 90deg),
  )
  // 3. Main band, bleeding off the bottom.
  let p3 = band-pts(x => 0.03 + 0.2 * calc.pow(x, 6), 0, 1.02)
  poly(
    p3 + ((1.02 * page-w * 1pt, page-h * 1pt), (0pt, page-h * 1pt)),
    fill: gradient.linear(
      transparent(pal.primary),
      rgb(pal.primary),
      angle: 54deg,
    ),
  )
  // 4. Its upper edge, stroked twice: white then light gold of the emblem gradient.
  polyline(p3, stroke: 1pt + pal.background)
  let gold = rgb("#FFE67A")
  polyline(
    p3,
    stroke: 1pt + gradient.linear(gold, transparent(gold), angle: 90deg),
  )
  // 5. Streaks.
  for (xori, xlen, lw, yoff, amp, opa, kind) in streaks {
    let c = if kind == "bg" { pal.background } else { intersperse }
    polyline(
      band-pts(
        x => 0.03 - yoff + amp * calc.pow(x, 6),
        xori,
        xori + xlen,
        n: 10,
      ),
      stroke: (
        paint: gradient.linear(
          transparent(c),
          rgb(c).transparentize(100% - opa * 100%),
        ),
        thickness: lw * 0.996 * 1pt,
      ),
    )
  }
}

/// Date text from a datetime or content.
#let format-date(date, lang) = if type(date) == datetime {
  date.display(if lang == "zh" {
    "[year]年[month padding:none]月[day padding:none]日"
  } else {
    "[month repr:long] [day padding:none], [year]"
  })
} else {
  date
}

#let title-page(self, info) = {
  let st = self.store
  let pal = st.palette
  let has-sub = info.at("subtitle", default: none) != none
  // Without a subtitle the lower blocks move up by the title-to-subtitle pitch.
  let shift = if has-sub { 0 } else { 96.80 - 78.58 }

  if st.landmark != none {
    place(bottom + right, dy: -(page-h - 239.81) * 1pt, st.landmark)
  }
  paint-band(pal)

  if st.title-logo != none {
    place(top + left, dx: 15.94pt, dy: 10.2pt, st.title-logo)
  }
  if st.motto != none {
    place(top + right, dx: -14pt, dy: 15.2pt, box(
      height: 29.89pt,
      align(horizon, text(
        font: st.fonts.motto,
        size: 32pt,
        tracking: 0.4em,
        fill: tint(pal.secondary-auxiliary, 30%),
        st.motto,
      )),
    ))
  }

  at-baseline(15.94, 78.58, box(
    width: (page-w - 31.88) * 1pt,
    text(size: sizes.LARGE, weight: "bold", fill: pal.primary, info.title),
  ))
  if has-sub {
    at-baseline(15.94, 96.80, box(
      width: 0.65 * page-w * 1pt,
      text(size: sizes.small, weight: "bold", fill: pal.primary, info.subtitle),
    ))
  }

  // Separator (SCU beamerinnerthemescu.sty, SepLine/SepExt). Tail first: it starts at the
  // bar's right end and fades east; measured alpha on SCU page 1 runs 0.70 -> 0.10.
  // Then the bar: primary -> background over its whole bounding box, with the
  // right end rounded by a quarter circle (arc 90:0, radius 2 pt) hanging below the line.
  let sy = 111.69 - shift
  let sh = 1.99
  let x0 = 15.94
  let sep = 0.08 * page-w
  let k = 0.5523
  place(top + left, dx: (x0 + sep) * 1pt, dy: sy * 1pt, rect(
    width: 2 * sep * 1pt,
    height: sh * 1pt,
    fill: gradient.linear(
      rgb(pal.intersperse).transparentize(25%),
      rgb(pal.intersperse).transparentize(87%),
    ),
  ))
  place(top + left, dx: x0 * 1pt, dy: sy * 1pt, curve(
    fill: gradient.linear(pal.primary, pal.background, space: rgb),
    curve.move((0pt, 0pt)),
    curve.line((sep * 1pt, 0pt)),
    curve.cubic(
      ((sep + k * sh) * 1pt, 0pt),
      ((sep + sh) * 1pt, (1 - k) * sh * 1pt),
      ((sep + sh) * 1pt, sh * 1pt),
    ),
    curve.line((0pt, sh * 1pt)),
    curve.close(),
  ))

  let author = info.at("author", default: none)
  if author != none {
    at-baseline(15.94, 132.63 - shift, box(
      width: 0.65 * page-w * 1pt,
      {
        show super: set text(size: 6.974pt, weight: "bold")
        text(size: sizes.small, weight: "bold", fill: pal.normal-text, author)
      },
    ))
  }
  let inst = info.at("institution", default: none)
  if inst != none {
    at-baseline(15.94, 150.57 - shift, box(width: 0.65 * page-w * 1pt, {
      set par(leading: 9.96pt, spacing: 13.25pt)
      show super: set text(size: 5.978pt)
      text(size: sizes.scriptsize, fill: pal.normal-text, inst)
    }))
  }
  let date = info.at("date", default: none)
  if date != none {
    at-baseline(15.94, 239.01, text(
      size: sizes.footnotesize,
      weight: "bold",
      fill: pal.normal-text,
      format-date(date, st.lang),
    ))
  }
}
