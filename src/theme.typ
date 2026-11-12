// Theme entry: `nwafu-theme`, `slide`, `title-slide`, `outline-slide`, `appendix`.
#import "@preview/touying:0.8.0": *
#import "colors.typ": resolve-palette, tint
#import "fonts.typ": *
#import "shapes.typ": *
#import "nav.typ": frame-marker, nav-info, section-marker
#import "background.typ": chrome
#import "title.typ": title-page
#import "outline.typ": outline-body
#import "blocks.typ": block-rules, frozen, names-for, reset-section-counters
#import "utils.typ": theme-state

#let check-enum(name, value, allowed) = {
  if value not in allowed {
    panic("nwafu-theme: invalid " + name + " \"" + str(value) + "\"")
  }
}

/// Header function shared by all slides: one frame marker on the first subslide.
#let frame-header(self) = if self.subslide == 1 {
  frame-marker(appendix: self.at("appendix", default: false))
}

#let init(self: none, body) = {
  let st = self.store
  let pal = st.palette
  let fonts = st.fonts
  theme-state.update((
    palette: pal,
    fonts: fonts,
    lang: st.lang,
    block-display: st.block-display,
    names: names-for(st.lang),
  ))
  set text(
    font: ((name: fonts.latin, covers: "latin-in-cjk"), fonts.cjk),
    size: sizes.normalsize,
    fill: pal.normal-text,
    lang: st.lang,
    region: if st.lang == "zh" { "cn" } else { none },
    top-edge: 0.8em,
    bottom-edge: -0.2em,
  )
  set par(leading: 0.242em, spacing: 0.242em)
  set strong(delta: 300)
  show emph: set text(
    font: ((name: fonts.latin, covers: "latin-in-cjk"), fonts.kai),
    weight: "light",
    style: "italic",
  )
  show raw: set text(font: fonts.mono)
  set raw(theme: st.code-theme)
  show math.equation: set text(font: fonts.math)
  // amsmath `equation` numbers display equations as (1), (2), ...
  set math.equation(numbering: "(1)")
  set bibliography(style: "gb-7714-2015-numeric", title: none)
  show bibliography: set text(size: sizes.footnotesize)
  show footnote.entry: set text(size: sizes.scriptsize)
  show link: it => it

  // Lists and enums: primary squares; anything nested in a list or enum uses the small size.
  let depth = state("nwafu-list-depth", 0)
  set list(
    marker: box(width: 0.528em, height: 0.528em, fill: pal.primary),
    indent: 10.6pt,
    body-indent: 5.45pt,
  )
  show selector(list).or(enum): it => {
    depth.update(d => d + 1)
    context {
      if depth.get() > 1 {
        // SCU page 3: nested baseline pitch 11.955 (\small), +0.51 indent, +1.16 gap above, +1.58 gap below.
        set text(size: sizes.small)
        set par(leading: 0.2em)
        // SCU page 26 (enum in itemize): square 4.06 pt left of a nested list's marker,
        // 1.6 pt more room below.
        let nested-enum = it.func() == enum
        v(1.16pt)
        move(dx: if nested-enum { 0.51pt - 4.06pt } else { 0.51pt }, it)
        v(if nested-enum { 1.58pt + 1.6pt } else { 1.58pt })
      } else {
        it
      }
    }
    depth.update(d => d - 1)
  }
  set enum(
    // The square hangs from a zero-height box so it never changes the line height:
    // side 1.188em, bottom 0.211em below the baseline (em = 0.8 x item text size).
    numbering: n => text(size: 0.8em, box(width: 1.188em, height: 0pt, place(
      top + left,
      dy: -(1.188em - 0.211em),
      box(
        width: 1.188em,
        height: 1.188em,
        fill: pal.primary,
        align(center + horizon, text(
          font: fonts.latin,
          weight: "bold",
          fill: pal.background,
          str(n),
        )),
      ),
    ))),
    indent: 10.6pt,
    body-indent: 5.45pt,
  )

  // Captions.
  show figure.caption: it => {
    if it.kind == "nwafu-subfigure" {
      text(
        fill: pal.primary,
        weight: "bold",
        size: sizes.normalsize,
        context it.counter.display(it.numbering),
      )
      [ ]
      text(size: sizes.small, it.body)
    } else {
      text(
        fill: pal.primary,
        weight: "bold",
        size: sizes.normalsize,
      )[#it.supplement #context it.counter.display(it.numbering):]
      [ ]
      text(size: sizes.small, it.body)
    }
  }

  show: block-rules
  body
}

/// Content slide. `title: auto` shows the current level-3 heading; `none` shows no title.
#let slide(
  title: auto,
  subtitle: none,
  config: (:),
  repeat: auto,
  setting: body => body,
  composer: auto,
  align: horizon,
  ..bodies,
) = touying-slide-wrapper(self => {
  let shown-title = if title == auto {
    context {
      let h = utils.current-heading(level: 3)
      if h != none { h.body }
    }
  } else { title }
  let self = utils.merge-dicts(
    self,
    config-page(
      background: chrome(self, title: shown-title, subtitle: subtitle),
      header: frame-header,
    ),
  )
  let new-setting = body => {
    show: std.align.with(align)
    show: setting
    body
  }
  touying-slide(
    self: self,
    config: config,
    repeat: repeat,
    setting: new-setting,
    composer: composer,
    ..bodies,
  )
})

/// Section hook: emits a marker and restarts per-section numbering, but no page.
#let section-hook(config: (:), ..args) = touying-slide-wrapper(self => {
  section-marker(self.headings.last().body)
  counter("nwafu-section").step()
  reset-section-counters()
})

/// Title slide. The slide counter and frame count both include it.
#let title-slide(config: (:), ..args) = touying-slide-wrapper(self => {
  let info = self.info + args.named()
  let self = utils.merge-dicts(
    self,
    config,
    config-page(
      margin: 0pt,
      background: chrome(self, kind: "title"),
      header: frame-header,
    ),
  )
  touying-slide(self: self, title-page(self, info))
})

/// Outline slide, also used for the start of every subsection.
#let outline-slide(config: (:), ..args) = touying-slide-wrapper(self => {
  let title = if self.store.lang == "zh" [目录] else [Outline]
  let self = utils.merge-dicts(
    self,
    config,
    config-page(
      margin: 0pt,
      background: chrome(self, kind: "outline", title: title),
      header: frame-header,
    ),
  )
  touying-slide(self: self, context {
    outline-body(self, nav-info(here().page()))
  })
})

#let nwafu-theme(
  aspect-ratio: "16-9",
  lang: "zh",
  palette: "green",
  block-display: "colorful",
  miniframes: "follow",
  navigation: "1-2-3",
  background: "full",
  background-stops: (
    (rgb("#EEF7F1"), 0%),
    (rgb("#F4F5F2"), 50%),
    (rgb("#FBF6EA"), 100%),
  ),
  outline-columns: 2,
  logo-width: 47.82pt,
  fonts: (:),
  footer-logo: image("../assets/name-cn-white.svg", width: 39.85pt),
  title-logo: image("../assets/logo-name.svg", height: 35.87pt),
  motto: [诚朴勇毅],
  landmark: image("../assets/landmark.svg", width: 158.74pt),
  code-theme: read("../assets/code.tmTheme", encoding: none),
  ..args,
  body,
) = {
  check-enum("aspect-ratio", aspect-ratio, ("16-9",))
  check-enum("lang", lang, ("zh", "en"))
  check-enum("block-display", block-display, (
    "colorful",
    "followtheme",
    "allgrey",
  ))
  check-enum("miniframes", miniframes, ("follow", "separate", "none"))
  check-enum("background", background, ("full", "lite", "none"))
  check-enum("outline-columns", outline-columns, (1, 2))
  let nav = if navigation == "none" { () } else { navigation.split("-") }
  for part in nav { check-enum("navigation", part, ("1", "2", "3")) }
  let pal = resolve-palette(palette)

  show: touying-slides.with(
    config-page(
      width: page-w * 1pt,
      height: page-h * 1pt,
      margin: (top: 25pt, bottom: 19.12pt, x: 13.61pt),
      header: none,
      footer: none,
    ),
    config-common(
      slide-fn: slide,
      slide-level: 3,
      new-section-slide-fn: section-hook,
      new-subsection-slide-fn: outline-slide,
      show-strong-with-alert: false,
      frozen-counters: frozen,
    ),
    config-methods(
      cover: utils.alpha-changing-cover.with(alpha: 15%),
      alert: (self: none, it) => text(
        fill: self.store.palette.alerted-text,
        it,
      ),
      init: init,
    ),
    config-store(
      lang: lang,
      palette: pal,
      block-display: block-display,
      miniframes: miniframes,
      navigation: nav,
      background: background,
      background-stops: background-stops,
      outline-columns: outline-columns,
      logo-width: logo-width,
      fonts: default-fonts + fonts,
      footer-logo: footer-logo,
      title-logo: title-logo,
      motto: motto,
      landmark: landmark,
      code-theme: code-theme,
    ),
    ..args,
  )
  body
}
