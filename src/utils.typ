// User-facing helpers. Theme values come from `theme-state`, set by the theme's `init`.
#import "fonts.typ": *

#let theme-state = state("nwafu-theme", none)

/// Run `f(st)` inside `context` with the current theme values.
#let with-theme(f) = context {
  let st = theme-state.get()
  assert(
    st != none,
    message: "nwafu-theme: helpers must be used after `#show: nwafu-theme.with(..)`",
  )
  f(st)
}

/// E-mail address in angle brackets, as SCU `\mailscu`.
#let mail(addr) = with-theme(st => {
  h(0.5em)
  text(font: st.fonts.math, sym.chevron.l)
  h(0.17em)
  raw(addr)
  h(0.17em)
  text(font: st.fonts.math, sym.chevron.r)
})

/// Bold primary-colored text (Beamer `\structure`).
#let structure(body) = with-theme(st => text(
  fill: st.palette.primary,
  weight: "bold",
  size: sizes.normalsize,
  body,
))

/// Small boxed jump button (SCU `\goto` / `\goback` base).
#let mini-jump(body, icon, target: none, color: auto) = with-theme(st => {
  let c = if color == auto { st.palette.primary } else { color }
  let inner = box(
    stroke: 0.4pt + c,
    inset: 0.6pt,
    radius: 1pt,
    {
      text(font: st.fonts.mono, size: sizes.tiny, fill: c, body)
      h(0.8pt)
      icon
    },
  )
  if target == none { inner } else { link(target, inner) }
})

#let goto(target, body) = mini-jump(
  body,
  fa(external-link-square-alt, size: 4.981pt),
  target: target,
)

#let goback(target, body) = mini-jump(
  body,
  fa(reply, size: 4.981pt),
  target: target,
)

/// Footnote carrying the full reference entry of `key`.
#let footcite-full(key) = footnote(cite(key, form: "full"))

/// Side-by-side subfigures labeled (a), (b), ... inside one outer figure.
/// Each of `pairs` is `(body, caption)`.
#let subfigures(caption: none, columns: 2, ..pairs) = figure(
  caption: caption,
  {
    counter(figure.where(kind: "nwafu-subfigure")).update(0)
    grid(
      columns: (1fr,) * columns,
      column-gutter: 8pt,
      ..pairs
        .pos()
        .map(pair => figure(
          pair.at(0),
          caption: pair.at(1),
          kind: "nwafu-subfigure",
          supplement: none,
          numbering: "(a)",
        )),
    )
  },
)
