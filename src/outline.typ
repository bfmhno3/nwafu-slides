// Table-of-contents page (SCU `\AtBeginSubsection` outline). Page coordinates, measured from SCU main.pdf page 2.
#import "shapes.typ": *
#import "fonts.typ": sizes
#import "colors.typ": tint

#let section-pitch = 29.91
#let sub-pitch = 13.55

/// Absolute-positioned outline. Call inside `context`, on a zero-margin page.
#let outline-body(self, info) = {
  let st = self.store
  let pal = st.palette
  let secs = info.sections
  let cur = info.cur-sec
  let is-cur(s) = cur != none and s.loc == cur.loc

  let height(s) = (
    section-pitch + if is-cur(s) { sub-pitch * info.subs.len() } else { 0 }
  )
  let cols = if st.outline-columns == 1 { (secs,) } else {
    let total = secs.map(height).sum(default: 0)
    let left = ()
    let used = 0
    let full = false
    for s in secs {
      if (
        not full
          and (used + height(s) <= total - used - height(s) or left.len() == 0)
      ) {
        left.push(s)
        used += height(s)
      } else {
        full = true
      }
    }
    (left, secs.slice(left.len()))
  }
  let col-x = if st.outline-columns == 1 { (13.61,) } else { (13.61, 231.75) }
  let col-h = cols.map(c => c.map(height).sum(default: 0))
  let block-h = calc.max(..col-h)
  // First baseline: centered block, then the numeral square's ascent.
  let y0 = (page-h - block-h) / 2 + 15.1

  for (ci, col) in cols.enumerate() {
    let x = col-x.at(ci)
    // SCU page 2: columns are bottom-aligned; the column holding the expanded section sits 4.28 lower.
    let has-cur = col.any(is-cur)
    let y = (
      y0
        + (block-h - col-h.at(ci))
        + if has-cur and cols.len() > 1 { 4.28 } else {
          0
        }
    )
    for s in col {
      let current = is-cur(s)
      let c = if current { pal.primary } else { tint(pal.primary, 20%) }
      let idx = secs.position(o => o.loc == s.loc) + 1
      // Numeral square: 11.84 wide, bottom 2.1 below the baseline.
      place(top + left, dx: (x - 1.14) * 1pt, dy: (y + 2.1 - 11.84) * 1pt, box(
        width: 11.84pt,
        height: 11.84pt,
        fill: c,
        align(center + horizon, text(
          font: st.fonts.latin,
          size: sizes.small,
          weight: "bold",
          fill: pal.background,
          str(idx),
        )),
      ))
      at-baseline(x + 17.28, y, hit-link(
        s.loc,
        text(
          size: sizes.normalsize,
          weight: "bold",
          fill: c,
          s.body,
        ),
        sizes.normalsize / 1pt,
      ))
      if current {
        for sub in info.subs {
          y += sub-pitch
          let is-sub = info.cur-sub != none and sub.loc == info.cur-sub.loc
          abs-rect(x + 17.28, y - 5.76, 5.76, 5.76, fill: pal.primary)
          at-baseline(x + 28.8, y, hit-link(
            sub.loc,
            text(
              size: sizes.normalsize,
              fill: if is-sub { pal.normal-text } else {
                tint(pal.normal-text, 20%)
              },
              sub.body,
            ),
            sizes.normalsize / 1pt,
          ))
        }
      }
      y += section-pitch
    }
  }
}
