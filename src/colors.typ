// Design tokens: colors. `tint`/`shade` replicate xcolor `c!p!white` / `c!p!black` in CMYK.

/// xcolor `c!p!white`: p is a ratio, e.g. `tint(x, 40%)`.
#let tint(c, p) = cmyk(..c.components().map(v => v * p))

/// xcolor `c!p!black`.
#let shade(c, p) = {
  let (cc, m, y, k) = c.components()
  cmyk(cc * p, m * p, y * p, k * p + (100% - p))
}

#let nwafu-green = cmyk(100%, 0%, 70%, 71%) // #004916
#let nwafu-leaf = cmyk(90%, 0%, 60%, 40%) // #0F983D
#let nwafu-gold = cmyk(0%, 17%, 76%, 22%) // #C6A530
#let nwafu-blue = cmyk(100%, 60%, 0%, 15%)
#let nwafu-grey = cmyk(47%, 37%, 37%, 0%)
#let ink = cmyk(0%, 0%, 0%, 100%)
#let paper = cmyk(0%, 0%, 0%, 0%)

/// Role colors shared by every palette (SCU role names).
#let make-palette(primary, definition, lemma, condition, grey: nwafu-grey) = (
  primary: primary,
  auxiliary: tint(grey, 50%),
  secondary-auxiliary: grey,
  intersperse: tint(primary, 40%),
  normal-text: ink,
  alerted-text: tint(primary, 90%),
  background: paper,
  block-example: shade(grey, 80%),
  block-definition: definition,
  block-lemma: lemma,
  block-condition: condition,
  highlight-code-line: tint(primary, 10%),
)

#let palettes = (
  green: make-palette(nwafu-green, nwafu-blue, nwafu-leaf, nwafu-gold),
  gold: make-palette(nwafu-gold, nwafu-green, nwafu-leaf, nwafu-blue),
)

#let palette-keys = palettes.green.keys()

#let resolve-palette(p) = {
  if type(p) == str {
    if p not in palettes {
      panic(
        "nwafu-theme: unknown palette \""
          + p
          + "\", expected \"green\", \"gold\" or a dictionary",
      )
    }
    palettes.at(p)
  } else if type(p) == dictionary {
    for k in palette-keys {
      if k not in p {
        panic("nwafu-theme: palette is missing key \"" + k + "\"")
      }
    }
    p
  } else {
    panic("nwafu-theme: invalid palette \"" + repr(p) + "\"")
  }
}
