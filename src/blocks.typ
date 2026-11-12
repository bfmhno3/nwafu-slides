// Theorem-family boxes, code block and color boxes. Geometry measured from SCU main.pdf pages 13 and 16.
#import "colors.typ": nwafu-gold, nwafu-green, nwafu-leaf, shade, tint
#import "fonts.typ": *
#import "utils.typ": theme-state, with-theme

/// (kind, style, zh name, en name)
#let kinds = (
  ("theorem", "theo", "定理", "Theorem"),
  ("axiom", "theo", "公理", "Axiom"),
  ("example", "exa", "例", "Example"),
  ("algorithm", "exa", "算法", "Algorithm"),
  ("remark", "exa", "注", "Remark"),
  ("proof", "exa", "证明", "Proof"),
  ("definition", "def", "定义", "Definition"),
  ("property", "def", "性质", "Property"),
  ("proposition", "def", "命题", "Proposition"),
  ("lemma", "lem", "引理", "Lemma"),
  ("corollary", "lem", "推论", "Corollary"),
  ("conclusion", "lem", "结论", "Conclusion"),
  ("condition", "cond", "条件", "Condition"),
  ("assumption", "cond", "假设", "Assumption"),
)

#let kind-key(k) = "nwafu-" + k
#let code-kind = "nwafu-code"

/// Names by kind for `lang`, stored in `theme-state`.
#let names-for(lang) = {
  let d = (code: if lang == "zh" { "源码" } else { "Source Code" })
  for (k, _, zh, en) in kinds {
    d.insert(k, if lang == "zh" { zh } else { en })
  }
  d
}

/// Counters that overlays must not re-step.
#let frozen = (
  kinds.map(k => counter(figure.where(kind: kind-key(k.at(0)))))
    + (counter(figure.where(kind: code-kind)),)
)

/// Numbers are encoded as section * 1000 + k so that refs resolve without a location.
#let encode-number(n) = if n >= 1000 {
  str(calc.div-euclid(n, 1000)) + "." + str(calc.rem-euclid(n, 1000))
} else { str(n) }

/// Called after each level-1 heading: restart the per-kind numbers for the new section.
#let reset-section-counters() = context {
  let s = counter("nwafu-section").get().first()
  for c in frozen { c.update(s * 1000) }
}

#let accent-for(st, style) = {
  let pal = st.palette
  if st.block-display == "followtheme" { pal.primary } else if (
    st.block-display == "allgrey"
  ) { pal.block-example } else {
    (
      theo: pal.primary,
      exa: pal.block-example,
      def: pal.block-definition,
      lem: pal.block-lemma,
      cond: pal.block-condition,
    ).at(style)
  }
}

/// The framed box shared by theorems and code.
#let framed(accent, title, body, inset-left: 1.42pt, icon: none) = layout(
  size => {
    let w = size.width
    let title-text = text(
      size: sizes.normalsize,
      weight: "bold",
      fill: shade(accent, 90%),
      title,
    )
    let tw = measure(title-text).width
    let inner = block(
      width: w,
      inset: (top: 22.33pt, left: inset-left, right: 7.09pt, bottom: 5.4pt),
      body,
    )
    let h = measure(inner).height
    let stroke = (paint: accent, thickness: 1pt, join: "round", cap: "round")
    let title-right = tw + 1.99pt + 0.996pt
    place(top + left, curve(
      stroke: stroke,
      curve.move((title-right, 1pt)),
      curve.line((w - 0.5pt, 1pt)),
      curve.line((w - 0.5pt, h)),
      curve.line((0pt, h)),
    ))
    place(top + left, line(
      start: (0pt, 1pt),
      end: (title-right, 1pt),
      stroke: (paint: accent, thickness: 2.49pt, cap: "round"),
    ))
    place(top + left, line(
      start: (2.72pt, 1pt),
      end: (5.45pt, 1pt),
      stroke: (paint: tint(accent, 20%), thickness: 2.49pt),
    ))
    place(top + left, line(
      start: (21.82pt, h),
      end: (54.55pt, h),
      stroke: (paint: tint(accent, 20%), thickness: 1pt),
    ))
    place(top + left, dx: 0.996pt, dy: 15.37pt, {
      set text(top-edge: "baseline", bottom-edge: "baseline")
      title-text
    })
    // SCU: node at (frame.east - 1.5pt, title.north - 2pt), anchor north east, with
    // TikZ's default inner sep of 0.3333em (3.636pt) around the icon.
    if icon != none {
      place(
        top + right,
        dx: -(1.49 + 3.636) * 1pt,
        dy: (2 + 3.636 + 0.85) * 1pt,
        icon,
      )
    }
    inner
  },
)

#let box-title(it, kind, st) = {
  // The figure's own supplement is a `context` value (needed for `@ref`); using it here
  // would put an introspection inside the measured title, so read the names directly.
  let name = if it.supplement == none { none } else { st.names.at(kind) }
  let num = if it.numbering != none { it.counter.display(it.numbering) } else {
    none
  }
  let cap = if it.caption != none { it.caption.body } else { none }
  if kind == "proof" {
    name
    [.]
    if cap != none [ #cap]
  } else if name == none {
    cap
  } else {
    name
    if num != none [ #num]
    if cap != none [: #cap]
  }
}

/// Show rule for every theorem kind and the code kind. Applied by the theme's `init`.
#let block-rules(body) = {
  show figure: it => {
    if it.kind == code-kind {
      with-theme(st => {
        let accent = accent-for(st, "theo")
        block(width: 100%, above: 15.4pt, below: 0pt, breakable: false, framed(
          accent,
          box-title(it, "code", st),
          {
            set align(left)
            set text(
              font: st.fonts.mono,
              size: sizes.scriptsize,
              fill: st.palette.normal-text,
            )
            set par(leading: 9.465pt - 7.97pt, spacing: 9.465pt - 7.97pt)
            // Line numbers hang left of the code, on the line's own baseline.
            show raw.line: line => context {
              let num = text(size: sizes.tiny, fill: accent, str(line.number))
              h(-measure(num).width - 1.99pt)
              num
              h(1.99pt)
              line.body
            }
            it.body
          },
          inset-left: 2.41pt,
          icon: fa(code, size: sizes.normalsize, fill: accent),
        ))
      })
    } else {
      let entry = kinds.find(k => kind-key(k.at(0)) == it.kind)
      if entry == none { return it }
      let (k, style, ..) = entry
      with-theme(st => {
        let accent = accent-for(st, style)
        block(width: 100%, above: 15.4pt, below: 0pt, breakable: false, framed(
          accent,
          box-title(it, k, st),
          {
            set align(left)
            set text(fill: st.palette.normal-text)
            it.body
            if k == "proof" { h(1fr) + sym.square.stroked }
          },
        ))
      })
    }
  }
  body
}

#let make-kind(k) = (title: none, numbered: true, prefix: true, body) => figure(
  kind: kind-key(k),
  supplement: if prefix { context theme-state.get().names.at(k) } else { none },
  numbering: if numbered and k != "proof" { encode-number } else { none },
  caption: title,
  outlined: false,
  body,
)

#let theorem = make-kind("theorem")
#let axiom = make-kind("axiom")
#let example = make-kind("example")
#let algorithm = make-kind("algorithm")
#let remark = make-kind("remark")
#let proof = make-kind("proof")
#let definition = make-kind("definition")
#let property = make-kind("property")
#let proposition = make-kind("proposition")
#let lemma = make-kind("lemma")
#let corollary = make-kind("corollary")
#let conclusion = make-kind("conclusion")
#let condition = make-kind("condition")
#let assumption = make-kind("assumption")

/// Source-code block: `#code-block(title: [..])[```c ...```]`.
#let code-block(title: none, numbered: true, body) = figure(
  kind: code-kind,
  supplement: context theme-state.get().names.code,
  numbering: if numbered { encode-number } else { none },
  caption: title,
  outlined: false,
  body,
)

/// SCU `scutcbrb` / `scutcbyg`: gradient-framed box with a translucent interior.
#let color-box(c1, c2, title: none, lower: none, body) = block(
  width: 100%,
  // Same gap above as theorem and code boxes (SCU puts \medskip before them).
  above: 15.4pt,
  below: 0pt,
  breakable: false,
  radius: 4.25pt,
  fill: gradient.linear(
    (c1, 0%),
    (color.mix(tint(c1, 50%), tint(c2, 50%)), 50%),
    (c2, 100%),
    angle: 30deg,
  ),
  inset: (top: 2.83pt, left: 2.83pt, right: 1.42pt, bottom: 1.42pt),
  {
    if title != none {
      block(
        inset: (left: 3.68pt, right: 4.25pt, top: 1.42pt, bottom: 1.42pt),
        text(fill: white, size: sizes.normalsize, weight: "bold", title),
      )
    }
    block(
      width: 100%,
      fill: white.transparentize(20%),
      radius: 2.83pt,
      inset: (left: 3.68pt, right: 4.25pt, top: 5.67pt, bottom: 2.84pt),
      {
        body
        if lower != none {
          line(length: 100%, stroke: 1pt + black.transparentize(80%))
          lower
        }
      },
    )
  },
)

#let box-green-gold = color-box.with(nwafu-green, nwafu-gold)
#let box-gold-leaf = color-box.with(nwafu-gold, nwafu-leaf)
