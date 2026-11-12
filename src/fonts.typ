// Design tokens: font stacks, the Beamer size table (TeX pt converted to Typst pt) and Font Awesome helpers.

#let sizes = (
  tiny: 5.978pt,
  scriptsize: 7.970pt,
  footnotesize: 8.966pt,
  small: 9.963pt,
  normalsize: 10.909pt,
  large: 11.955pt,
  Large: 14.346pt,
  LARGE: 17.215pt,
  huge: 20.663pt,
  Huge: 24.787pt,
)

#let default-fonts = (
  latin: "Roboto",
  cjk: "Noto Sans CJK SC",
  mono: "Ubuntu Mono",
  math: "Latin Modern Math",
  motto: "Zhi Mang Xing", // Google Fonts cursive brush face, used for the title-page motto
  kai: "霞鶩文楷", // family name of LXGW WenKai as listed by `typst fonts`
  icons: "Font Awesome 5 Free Solid",
  brands: "Font Awesome 5 Brands",
)

#let fa(code, size: 4.981pt, fill: auto) = text(
  font: "Font Awesome 5 Free Solid",
  weight: 900,
  size: size,
  ..if fill != auto { (fill: fill) },
  code,
)

#let fa-brand(code, size: 4.981pt, fill: auto) = text(
  font: "Font Awesome 5 Brands",
  size: size,
  ..if fill != auto { (fill: fill) },
  code,
)

#let caret-left = "\u{f0d9}"
#let caret-right = "\u{f0da}"
#let stream = "\u{f550}"
#let search = "\u{f002}"
#let reply = "\u{f3e5}"
#let expand = "\u{f065}"
#let code = "\u{f121}"
#let file-code = "\u{f1c9}"
#let external-link-square-alt = "\u{f360}"
#let github = "\u{f09b}"
