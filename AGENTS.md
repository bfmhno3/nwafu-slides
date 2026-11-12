# Agent Instructions: `nwafu-slides`

Unofficial Typst (Touying 0.8) slide theme for 西北农林科技大学 (Northwest A&F University, NWAFU). It reproduces the look of [FvNCCR228/SCU-Beamer-Theme](https://github.com/FvNCCR228/SCU-Beamer-Theme) with NWAFU identity.

## Project Overview

- `lib.typ`: Package entrypoint. Re-exports Touying, then the theme API (`nwafu-theme`, `slide`, `title-slide`, `outline-slide`, blocks, utilities, `sizes`, `fa`).
- `src/`: Theme source, one concern per file: `colors` (palette, `tint`/`shade`), `fonts` (size table, font stacks, Font Awesome helpers), `shapes` (SCU curve maths, absolute placement helpers), `nav` (frame, section and subsection queries shared by header, footer and outline), `background`, `header`, `footer`, `title`, `outline`, `blocks` (theorem family, code block, color boxes), `utils`, `theme` (entry, `slide`, section hook).
- `assets/`: Logos (`logo-name.svg`, `emblem.svg`, `name-cn-white.svg`, `emblem-watermark.svg`), the title-slide building sketch `landmarks/sanhao.png` (三号教学楼; an AI pen-sketch redrawing of a Commons photo, workflow in `.agent/skills/campus-landmark/SKILL.md`, credits and license in `assets/landmarks/CREDITS.md`, rebuilt with `just landmarks`), and `code.tmTheme`.
- `template/`: Demo deck and the Typst Universe template (`main.typ`, `refs.bib`).
- `tests/fidelity/`: Page-for-page port of SCU `main.tex` used to compare against the reference PDF.
- `.github/workflows/ci.yml`: Runs `just check` in the Nix devShell and uploads PDFs.

## Build and Test Commands

Use the Nix devShell (`nix develop`, or `direnv allow` once). It pins Typst 0.15, Tinymist, typstyle, just, ImageMagick, poppler-utils and every font the theme uses. Builds pass `--ignore-system-fonts`, so output does not depend on host fonts.

```bash
nix develop
just            # list recipes
just build      # template/main.typ -> out/main.pdf
just watch
just fidelity   # tests/fidelity/scu-port.typ -> out/scu-port.pdf
just check      # fmt-check + build + fidelity (what CI runs)
just fmt
just landmarks   # rebuild assets/landmarks/*.png from assets/source/landmarks/
just thumbnail
just ref        # download SCU main.pdf to .cache/ref/
just compare 3  # diff our page 3 against SCU page 3 (.cache/cmp/)
```

There is no unit-test framework. Before submitting a visual change, run `just check` and `just compare N` for every page the change can affect, and look at `.cache/cmp/overlay-N.png`.

## Visual Fidelity Rules

- The reference is SCU `main.pdf`, 453.54 × 255.12 pt. Typst `pt` equals PDF bp, so PDF measurements are used as-is. TeX `pt` from `.sty` files is multiplied by 0.99626.
- Measure, do not eyeball: extract coordinates from the reference PDF or SCU `.sty` sources before changing a length. Keep measured numbers in the module that draws them, next to a comment naming the SCU page or `.sty` macro.
- `tests/fidelity/scu-port.typ` must keep the same page count and order as SCU `main.pdf` (45 pages). Do not add NWAFU content to it.
- Accepted deviations: NWAFU logos, landmark and motto; Roboto Bold in place of Roboto Black (Typst applies one weight to Latin and CJK alike); vector gradients in place of SCU's background PNGs; the landmark is a raster sketch.

## Design Constants

Colors (CMYK, `src/colors.typ`):

| Name | Value |
|---|---|
| `nwafu-green` | `cmyk(100%, 0%, 70%, 71%)` (#004916) |
| `nwafu-leaf` | `cmyk(90%, 0%, 60%, 40%)` (#0F983D) |
| `nwafu-gold` | `cmyk(0%, 17%, 76%, 22%)` (#C6A530) |
| `nwafu-blue` | `cmyk(100%, 60%, 0%, 15%)` |
| `nwafu-grey` | `cmyk(47%, 37%, 37%, 0%)` |

Palette roles (`make-palette`): `auxiliary` = grey 50%, `secondary-auxiliary` = grey, `intersperse` = primary 40%, `alerted-text` = primary 90%, `block-example` = grey shaded 80%, `highlight-code-line` = primary 10%.

| Palette | primary | block-definition | block-lemma | block-condition |
|---|---|---|---|---|
| `green` | green | blue | leaf | gold |
| `gold` | gold | green | leaf | blue |

Fonts (`default-fonts`): Latin Roboto, CJK Noto Sans CJK SC, mono Ubuntu Mono, math Latin Modern Math, kai 霞鶩文楷 (LXGW WenKai family name as listed by `typst fonts`), motto Zhi Mang Xing (cursive brush face from `google-fonts`, title-page motto only), icons Font Awesome 5 Free Solid, brands Font Awesome 5 Brands.

Sizes in pt (`sizes`): tiny 5.978, scriptsize 7.970, footnotesize 8.966, small 9.963, normalsize 10.909, large 11.955, Large 14.346, LARGE 17.215, huge 20.663, Huge 24.787.

Page: 453.54 × 255.12 pt, margins x 13.61, top 29, bottom 19.12. Body baseline pitch 1.242 em. Covered content at 15% alpha.

## Code Style Guidelines

### Typst

- typstyle formats (`just fmt`). Two-space indentation.
- Identifiers are kebab-case. Public API names have no `nwafu-` prefix except `nwafu-theme` and the color constants.
- Validate every enum-like theme argument and `panic` with `nwafu-theme: ...` messages.
- Draw chrome with absolute `place` in page coordinates; do not depend on Touying header/footer margins.
- Paths to assets are relative to the `src/` file that loads them.
- Frame numbers, totals, mini-frames and sections come from `<nwafu-frame>` and `<nwafu-section>` markers (`src/nav.typ`), not from Touying's slide counter: page backgrounds are evaluated before the slide body and see a stale counter. The section hook emits a marker and no page, so `=` headings do not exist as heading elements.

### Nix

- `nixfmt` (`nix fmt`). Keep the devShell the single source of tool and font versions; update with `nix flake update`, then run `just check`.

### Markdown

- GitHub Flavored Markdown. Unordered lists use `-`.
- One space between Chinese and English or digits. Chinese sentences use full-width punctuation; code and English use half-width.
- No em dashes (`—`) or `——`.

### Git Commits

- Atomic commits, Conventional Commits (`feat(header): add separate miniframe mode`, `fix(title): align separator with subtitle`).
- Do not add scripts that generate assets.

## Security

- Do not commit secrets or tokens.
- The NWAFU emblem and name are university marks. Keep them unmodified apart from cropping and recoloring.

## Additional Notes

- Read existing files before writing. Do not re-read unless they changed.
- Do not read `logo-name.svg` or `emblem.svg` whole (base64 PNG payloads); inspect their structure with a throwaway command that is not committed.
- Do not guess Typst or Touying APIs, versions or flags. Check the Typst docs or the Touying 0.8.0 source under `~/.cache/typst/packages/preview/touying/0.8.0/`.
- Thorough in reasoning, concise in output. No emojis.
