set shell := ["bash", "-euo", "pipefail", "-c"]

typst_flags := "--root . --ignore-system-fonts"
out := "out"
ref_pdf := ".cache/ref/scu-main.pdf"
typ_files := "lib.typ src template tests"

default:
    @just --list

build:
    mkdir -p out && typst compile {{ typst_flags }} template/main.typ out/main.pdf

watch:
    typst watch {{ typst_flags }} template/main.typ out/main.pdf

fidelity:
    mkdir -p out && typst compile {{ typst_flags }} tests/fidelity/scu-port.typ out/scu-port.pdf

landmarks:
    for f in assets/source/landmarks/*.png; do magick "$f" -trim +repage -bordercolor white -border 12 -resize 1500x -colorspace Gray -level 12%,100% -negate -background '#5f6a62' -alpha shape -strip "assets/landmarks/$(basename "$f")"; done

thumbnail:
    typst compile {{ typst_flags }} --pages 1 --ppi 250 template/main.typ thumbnail.png

fmt:
    typstyle -i $(find {{ typ_files }} -name '*.typ')

fmt-check:
    typstyle --check $(find {{ typ_files }} -name '*.typ')

check: fmt-check build fidelity

ref:
    mkdir -p .cache/ref && curl -fL -o {{ ref_pdf }} https://github.com/FvNCCR228/SCU-Beamer-Theme/raw/main/main.pdf

compare page: fidelity
    #!/usr/bin/env bash
    set -euo pipefail
    [ -f {{ ref_pdf }} ] || { echo "run: just ref" >&2; exit 1; }
    mkdir -p .cache/cmp
    pdftoppm -f {{ page }} -l {{ page }} -r 200 -png -singlefile {{ ref_pdf }} .cache/cmp/ref-{{ page }}
    typst compile {{ typst_flags }} --pages {{ page }} --ppi 200 tests/fidelity/scu-port.typ .cache/cmp/ours-{{ page }}.png
    magick compare -metric AE -fuzz 10% .cache/cmp/ours-{{ page }}.png .cache/cmp/ref-{{ page }}.png .cache/cmp/diff-{{ page }}.png 2>&1 || true
    echo
    magick .cache/cmp/ours-{{ page }}.png .cache/cmp/ref-{{ page }}.png -compose blend -define compose:args=50 -composite .cache/cmp/overlay-{{ page }}.png
    echo ".cache/cmp/{ours,ref,diff,overlay}-{{ page }}.png"

clean:
    rm -rf out .cache
