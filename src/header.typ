// Section bar, subsection label, mini-frames, divider and frame title.
// All numbers are measured from SCU main.pdf page 3 (453.54 x 255.12 pt) unless noted.
#import "shapes.typ": *
#import "fonts.typ": sizes
#import "colors.typ": tint

/// Header chrome. `info` comes from `nav-info`; call inside `context`.
#let header-chrome(self, info, title, subtitle) = {
  let st = self.store
  let pal = st.palette
  let en = st.lang == "en"
  let sb = if en { 0.52 * page-w } else { 0.64 * page-w }
  let x0 = page-w - sb
  let hh = 12.95
  let div-x = x0 - 29.89 // 133.38 for zh

  // Section bar: clipped sliver + body.
  place(top + left, block(width: page-w * 1pt, height: hh * 1pt, clip: true, {
    poly(
      ((x0 * 1pt, 0pt), (x0 * 1pt, hh * 1pt))
        + curve-pts(
          t => (x0 + hh * cx(rT(t), t), -hh * cyd(rT(t), t)),
          270deg,
          216deg,
        ),
      fill: gradient.linear(pal.intersperse, pal.auxiliary, angle: 90deg),
    )
    poly(
      ((page-w * 1pt, 0pt), (page-w * 1pt, hh * 1pt), (x0 * 1pt, hh * 1pt))
        + curve-pts(
          t => (x0 + hh * cx(rFP(t), t), -hh * cyd(rFP(t), t)),
          270deg,
          216deg,
        ),
      fill: pal.primary,
    )
  }))

  // Section names.
  let secs = info.sections
  if secs.len() > 0 {
    if en {
      if info.cur-sec != none {
        at-baseline-right(page-w - 8.97, 9.63, text(
          size: sizes.scriptsize,
          weight: "bold",
          fill: pal.background,
          info.cur-sec.body,
        ))
      }
    } else {
      at-baseline(x0, 9.63, box(width: sb * 1pt, text(
        size: sizes.scriptsize,
        weight: "bold",
        {
          h(1fr)
          for (i, s) in secs.enumerate() {
            if i > 0 { h(4fr) }
            let current = info.cur-sec != none and s.loc == info.cur-sec.loc
            hit-link(
              s.loc,
              text(
                size: sizes.scriptsize,
                weight: "bold",
                fill: if current { pal.background } else {
                  tint(pal.primary, 50%)
                },
                s.body,
              ),
              sizes.scriptsize / 1pt,
            )
          }
          h(1fr)
        },
      )))
    }
  }

  // Subsection label.
  let label = if info.cur-sub == none { none } else {
    text(
      size: sizes.scriptsize,
      weight: "bold",
      fill: pal.primary,
      info.cur-sub.body,
    )
  }
  if label != none { at-baseline(8.97, 8.52, label) }

  // Divider line under the bar. SCU beamerouterthemescu.sty: path
  // (div-x, bottom) -- (0, bottom) -- (0, bottom - 2pt) -- plot[TP, 90..36] -- cycle,
  // inside a picture clipped to the headline box.
  place(top + left, block(width: page-w * 1pt, height: hh * 1pt, clip: true, {
    poly(
      ((div-x * 1pt, hh * 1pt), (0pt, hh * 1pt), (0pt, (hh - 1.99) * 1pt))
        + curve-pts(
          t => (div-x + 1.99 * cx(rTP(t), t), hh - 1.99 * cyu(rTP(t), t)),
          90deg,
          36deg,
        ),
      fill: gradient.linear(pal.primary, pal.intersperse),
    )
  }))

  // Mini-frames.
  let mf = st.miniframes
  if mf != "none" and info.sub-frames.len() > 0 {
    let dot(done, c) = circle(
      radius: 1.215pt,
      stroke: 0.4pt + c,
      fill: if done { c } else { none },
    )
    let n = info.sub-frames.len()
    let done-at(i) = info.sub-frames.at(i).page <= here().page()
    if mf == "follow" {
      let lw = if label == none { 0 } else { measure(label).width / 1pt }
      let avail = div-x - lw - 2.39
      let per-row = calc.max(1, calc.floor((avail + 1.594) / (2.83 + 1.594)))
      for i in range(n) {
        let (row, col) = (calc.floor(i / per-row), calc.rem(i, per-row))
        place(
          top + left,
          dx: (8.97 + lw + 2.39 + col * 4.424) * 1pt,
          dy: (5.22 - 1.415 + row * 3.59) * 1pt,
          link(info.sub-frames.at(i).loc, dot(done-at(i), pal.primary)),
        )
      }
    } else {
      // Calibration pending: SCU manual page 4.
      for i in range(n) {
        let right = 446.17 - (n - 1 - i) * 4.424
        place(
          top + left,
          dx: (right - 2.83) * 1pt,
          dy: (9.0 - 1.415) * 1pt,
          link(info.sub-frames.at(i).loc, dot(done-at(i), pal.background)),
        )
      }
    }
  }

  // Frame title.
  if title != none {
    at-baseline(8.97, 24.91, text(
      size: sizes.large,
      weight: "bold",
      fill: pal.primary,
      {
        title
        if subtitle != none {
          sym.space.nobreak
          box(
            width: 0.96pt,
            height: 11.36pt,
            baseline: 1.26pt,
            fill: pal.secondary-auxiliary,
          )
          sym.space.nobreak
          text(size: sizes.scriptsize, fill: pal.alerted-text, subtitle)
        }
      },
    ))
  }
}
