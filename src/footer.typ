// Logo tab, progress bar, footer text, page number, navigation tools.
// Measured from SCU main.pdf page 3 (3 of 32).
#import "shapes.typ": *
#import "fonts.typ": *
#import "nav.typ": *

#let footer-chrome(self, info) = {
  let st = self.store
  let pal = st.palette
  let lw = st.logo-width / 1pt
  let top-y = 243.16
  let y-mid = 246.15
  let k = 0.5523

  // Logo tab: sliver (rTP) under the primary shape (rF).
  poly(
    ((0pt, page-h * 1pt), (0pt, top-y * 1pt), (lw * 1pt, top-y * 1pt))
      + curve-pts(
        t => (lw + 11.96 * cx(rTP(t), t), page-h - 11.96 * cyu(rTP(t), t)),
        90deg,
        36deg,
      ),
    fill: gradient.linear(pal.auxiliary, pal.intersperse, angle: 90deg),
  )
  poly(
    ((0pt, page-h * 1pt), (0pt, top-y * 1pt), (lw * 1pt, top-y * 1pt))
      + curve-pts(
        t => (lw + 11.96 * cx(rF(t), t), page-h - 11.96 * cyu(rF(t), t)),
        90deg,
        36deg,
      ),
    fill: pal.primary,
  )
  if st.footer-logo != none {
    place(
      top + left,
      dx: (24.91 - 39.85 / 2) * 1pt,
      dy: (249.14 - 6) * 1pt,
      box(
        width: 39.85pt,
        height: 12pt,
        align(center + horizon, st.footer-logo),
      ),
    )
  }

  // Progress bar.
  let x0 = lw + 15.94
  let r = 2.99
  abs-rect(x0, top-y, page-w - x0, r, fill: pal.auxiliary)
  poly(
    ((x0 * 1pt, top-y * 1pt), (x0 * 1pt, y-mid * 1pt))
      + curve-pts(
        t => (x0 + r * cx(rFP(t), t), top-y - r * cyd(rFP(t), t)),
        270deg,
        216deg,
      ),
    fill: pal.intersperse,
  )
  abs-rect(x0, top-y, 0.2, r, fill: pal.intersperse)
  let L = (page-w - x0) * info.cur / calc.max(info.total, 1)
  if L >= r {
    place(top + left, curve(
      fill: gradient.linear(pal.intersperse, pal.primary),
      curve.move((x0 * 1pt, y-mid * 1pt)),
      curve.line(((x0 + L) * 1pt, y-mid * 1pt)),
      curve.cubic(
        ((x0 + L) * 1pt, (y-mid - k * r) * 1pt),
        ((x0 + L - r + k * r) * 1pt, top-y * 1pt),
        ((x0 + L - r) * 1pt, top-y * 1pt),
      ),
      curve.line((x0 * 1pt, top-y * 1pt)),
      curve.close(),
    ))
    // Tip, from SCU box@progressbarDc. Its local origin is the bar's top edge at
    // the end of the played part; local y points up. The picture is clipped to
    // x in [-5, 1.5], y in [-3, 0.01] (TeX pt, scaled by `s`).
    let s = 0.99626
    let to-block(x, y) = (x + 5 * s, 0.01 * s - y)
    let edge-local(t) = (3 * s * cx(rFP(t), t), 3 * s * cyd(rFP(t), t))
    let edge(t) = {
      let (x, y) = edge-local(t)
      to-block(x, y + 0.01 * s)
    }
    let pts(arr) = arr.map(p => (p.at(0) * 1pt, p.at(1) * 1pt))
    let bulb = poly(
      curve-pts(edge, 270deg, 210deg)
        + pts((to-block(0, 0.01 * s),))
        + curve-pts(
          t => to-block(1.5 * s * calc.cos(t), (-1.49 + 1.5 * calc.sin(t)) * s),
          90deg,
          -90deg,
        ),
      fill: gradient.linear(pal.intersperse, pal.background),
    )
    let (px, py) = edge-local(210deg)
    let (cx0, cy0) = (
      px - 1.5 * s * calc.cos(260deg),
      py - 0.6 * s * calc.sin(260deg),
    )
    let outline = (
      curve-pts(
        t => to-block(0.8 * s * calc.cos(t), (-3.3 + 0.3 * calc.sin(t)) * s),
        0deg,
        84deg,
      )
        + curve-pts(
          t => {
            let (x, y) = edge-local(t)
            to-block(x, y)
          },
          270deg,
          210deg,
        )
        + curve-pts(
          t => to-block(
            cx0 + 1.5 * s * calc.cos(t),
            cy0 + 0.6 * s * calc.sin(t),
          ),
          260deg,
          220deg,
          n: 12,
        )
    )
    place(
      top + left,
      dx: (x0 + L - 5 * s) * 1pt,
      dy: (top-y - 0.01 * s) * 1pt,
      block(width: 6.5 * s * 1pt, height: 3.01 * s * 1pt, clip: true, {
        bulb
        place(top + left, curve(
          stroke: 0.3pt + pal.background,
          curve.move(outline.first()),
          ..outline.slice(1).map(p => curve.line(p)),
        ))
      }),
    )
  }

  // Footer text line.
  let author = self.info.at("short-author", default: auto)
  if author == auto { author = self.info.at("author", default: none) }
  let title = self.info.at("short-title", default: auto)
  if title == auto { title = self.info.at("title", default: none) }
  at-baseline(x0, 252.99, text(size: sizes.tiny, {
    if author != none { text(fill: pal.normal-text, author) }
    h(1.66pt)
    text(weight: "bold", fill: pal.secondary-auxiliary, "·")
    h(1.66pt)
    if title != none { text(weight: "bold", fill: pal.primary, title) }
  }))

  // Page number.
  let numbox = text(size: sizes.scriptsize, weight: "bold", {
    text(fill: pal.primary, str(info.cur))
    [ ]
    {
      let caret = fa(caret-right, size: 7.97pt, fill: pal.secondary-auxiliary)
      let cw = measure(caret).width
      box(width: cw * 1.33, scale(
        x: 133%,
        y: 90%,
        origin: left + horizon,
        caret,
      ))
    }
    h(1.66pt)
    text(fill: pal.secondary-auxiliary, str(info.total))
  })
  at-baseline-right(444.57, 253.49, numbox)

  // Navigation tools.
  if st.navigation.len() > 0 {
    let ic(code, size, target: none) = {
      let g = fa(code, size: size * 1pt, fill: pal.auxiliary)
      maybe-link(target, g, size)
    }
    // SCU: \faCaretLeft\hskip-.05em\faCaretLeft
    let double-caret(code, target) = {
      ic(code, 4.981, target: target)
      h(-0.05 * 4.981pt)
      ic(code, 4.981, target: target)
    }
    let frames = info.frames
    let sub = info.cur-sub
    let subs = info.subs
    let idx = info.sub-idx
    let first-main = if frames.len() > 0 { frames.first() } else { none }
    let last-main = if frames.len() > 0 { frames.last() } else { none }
    let page-of(h) = h.page
    let prev-target = if sub == none or idx == none { none } else {
      last-frame-before(frames, page-of(sub))
    }
    let here-target = if sub == none { none } else {
      first-frame-from(frames, page-of(sub))
    }
    let next-target = if idx == none or idx + 1 >= subs.len() { none } else {
      first-frame-from(frames, page-of(subs.at(idx + 1)))
    }
    let groups = (
      "1": (
        ic(caret-left, 4.981, target: prev-target),
        ic(stream, 4.981, target: here-target),
        ic(caret-right, 4.981, target: next-target),
      ),
      "2": (
        double-caret(caret-left, first-main),
        ic(search, 4.483),
        double-caret(caret-right, last-main),
      ),
      "3": (
        ic(reply, 4.483),
        ic(expand, 4.981),
        {
          // A bare `scale` is block-level and would drop out of the line.
          let reply-icon = ic(reply, 4.483)
          box(width: measure(reply-icon).width, scale(
            x: -100%,
            origin: center + horizon,
            reply-icon,
          ))
        },
      ),
    )
    let row = {
      for (gi, g) in st.navigation.enumerate() {
        if gi > 0 { h(4.18pt) }
        let items = groups.at(g)
        for (ii, item) in items.enumerate() {
          if ii > 0 { h(1.59pt) }
          item
        }
      }
    }
    let wn = measure(numbox).width / 1pt
    at-baseline-right(444.57 - wn - 5.98, 252.51, row)
  }
}
