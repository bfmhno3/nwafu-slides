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
#import "landmarks.typ": landmark as landmark-image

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

/// Touying splits a slide body at `#pause`. The covered items it hands to the cover
/// method are bare `enum.item`s, which Typst numbers from 1 in a fresh enum, and touying
/// cannot rebuild an item that carries a `number`. So each top-level `+` item of a slide
/// body is tagged with its running number (an invisible `metadata` at the start of its
/// body), and `restore-enum-numbers` reads the tag back when covering.
#let tag-enum-items(body) = {
  if type(body) != content or not body.has("children") { return body }
  if not body.children.any(c => c.func() == enum.item) { return body }
  let n = 0
  let out = ()
  for c in body.children {
    if c.func() == enum.item {
      n += 1
      out.push(enum.item([#metadata(n)#c.body]))
    } else {
      // Spaces, paragraph breaks and touying markers (pause, meanwhile) sit between
      // items of one list; anything else ends it.
      if not (c.func() in ([ ].func(), parbreak, metadata)) { n = 0 }
      out.push(c)
    }
  }
  out.sum(default: [])
}

/// Rewrap a covered run of tagged `+` items in an `enum` that starts at the first tag.
#let restore-enum-numbers(it) = {
  if type(it) != content or not it.has("children") { return it }
  let ch = it.children
  let idx = ch.position(c => c.func() == enum.item)
  if idx == none { return it }
  let lead = ch.at(idx).body
  let tag = if lead.has("children") { lead.children.first() } else { lead }
  if tag.func() != metadata or type(tag.value) != int { return it }
  let end = idx
  while (
    end < ch.len() and ch.at(end).func() in (enum.item, [ ].func(), parbreak)
  ) {
    end += 1
  }
  let items = ch.slice(idx, end).filter(c => c.func() == enum.item)
  (
    ch.slice(0, idx).sum(default: [])
      + enum(start: tag.value, ..items)
      + ch.slice(end).sum(default: [])
  )
}

/// Cover method: touying's alpha cover, with enum numbering kept across `#pause`.
#let cover(self: none, it) = utils.alpha-changing-cover(
  self: self,
  alpha: 15%,
  restore-enum-numbers(it),
)

/// Whether content contains a block equation, looking through the usual wrappers.
#let has-equation(c) = {
  if type(c) == array {
    c.any(has-equation)
  } else if type(c) != content {
    false
  } else if c.func() == math.equation {
    true
  } else {
    let f = c.fields()
    ("children", "body", "child", "caption").any(k => (
      k in f and has-equation(f.at(k))
    ))
  }
}

/// Touying rewinds `counter(equation)` at every subslide of an animated slide. Each
/// rewind reads the counter at the previous slide start, so the rewinds of all animated
/// slides form one dependency chain that needs one layout pass per link; a deck with
/// more than five of them never converges. Rewind the counter only on slides that
/// actually contain an equation.
#let frozen-counters-for(bodies) = {
  let base = (
    counter(heading),
    counter(figure.where(kind: table)),
    counter(figure.where(kind: image)),
  )
  if has-equation(bodies) { base + (counter(math.equation),) } else { base }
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
  let self = utils.merge-dicts(
    self,
    (default-frozen-counters: frozen-counters-for(bodies.pos())),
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
    ..bodies.pos().map(tag-enum-items),
    ..bodies.named(),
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
  landmark: landmark-image("sanhao"),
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
      cover: cover,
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
