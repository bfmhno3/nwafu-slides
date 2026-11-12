---
name: campus-landmark
description: Add or redo a campus building sketch for the title slide of nwafu-slides (reference photo, image-model prompt, post-processing, code wiring). Use when asked to add, replace or redraw a landmark.
---

# Campus landmark sketch

The title slide shows a grey pen sketch of a campus building in the bottom-right corner. The sketch is a raster PNG that an image-editing model redraws from a real photo. Currently there is one: `sanhao` (三号教学楼).

## 1. Find reference photos

- Prefer Wikimedia Commons (search the building name, check the file's license) or an official site. Note the license of every photo; CC BY-SA photos make the drawing a derivative work.
- Wanted: a whole-building exterior, even light, no people, no event banners, no cars. Archival photos are fine.
- A second close-up photo of the entrance or tower helps the model with details. Say in the prompt which image supplies what.
- The drawing sits at the bottom-right, so the building must recede toward the upper-left: the nearest corner at the right edge, the far end at the left. If the photo recedes the other way and the building has no readable lettering, flip it horizontally (`magick in.jpg -flop out.jpg`) and say so in the credits. Otherwise ask the model to change the viewpoint, which makes it invent unseen sides and often stretches the building.
- Crop banners and other temporary objects out of the reference before sending it. The model copies everything visible.

## 2. Write the prompt

Send the photo(s) to an image-editing model together with one prompt made of three parts. Keep the parts as written below and change only the subject. Landscape output, 3:2 (for example 1536x1024).

Style (same for every building):

> Redraw the reference photo(s) as an architectural pen sketch, keeping the building's real architecture, proportions and window rhythm faithful to the photo. Style: loose expressive fine contour linework like an urban sketch, mid-grey thin lines on a pure white background, light cross-hatching only on shaded walls and under eaves to give volume and depth, a few trees and shrubs drawn in the same sketchy style, ground and edges dissolve into white with no border, no color, no solid fills, no people, no cars, no traffic cones, no text overlays, wide 3:2 composition.

Viewpoint (used for `sanhao`, whose photo already recedes toward the left after mirroring):

> Viewpoint: keep the camera position, angle, crop and perspective of the first image exactly. It already shows the building from its front-right, with the front receding toward the left, which is wanted because the drawing sits in the bottom-right corner of a slide. Do not rotate the building, do not push the camera closer, do not exaggerate the perspective and do not extend the building beyond what the first image shows.

Subject (the one used for `sanhao`; write one like it per building):

> Subject: the 1934 teaching building of Northwest A&F University. The first image is a mirrored archival photo of the whole building; trace its massing, number of window bays, three storeys, flat roof and squat stepped clock tower faithfully, only adding the missing brick texture and pen-sketch shading. Remove the dark foliage at the edge of the first image and replace the dirt ground with a lawn, a path and a few young trees. Leave the entrance lintel and every wall free of lettering, plaques and signs. The second image is a close-up of the tower; use it only for the clock, the tower windows and the entrance details.

What the earlier attempts taught:

- Asking the model for a new viewpoint ("camera at the front-right, facade recedes to the left") gives dramatic depth but stretches the building. For `sanhao` the wings came out about twice as long as in the photo, and stating bay counts in the prompt did not fix it. Mirroring the photo and asking to keep its camera did.
- Models garble Chinese inscriptions and invent signs, even when told not to. Ask for blank lintels and plaques.
- Results differ from run to run. Generate several, keep the best, and commit that PNG as the reference for later redraws. Commit only the final PNG, not the attempts.

## 3. Post-process

1. Look at the result at full size. Paint stray branches or leaves that sit in a corner white (`magick in.png -fill white -draw "rectangle x0,y0 x1,y1" in.png`); they look odd next to the title text.
2. Save as 8-bit grey in `assets/source/landmarks/<name>.png` (`magick in.png -colorspace Gray -depth 8 out.png`).
3. Run `just landmarks`. It trims the margins, turns the grey into alpha with a dark-green-grey line color, and writes `assets/landmarks/<name>.png`.

## 4. Wire it into the code

1. `src/landmarks.typ`: add `<name>` to `landmark-names` and extend the doc comment.
2. `src/theme.typ`: the default of the `landmark` argument is `landmark-image("sanhao")`. Change it only if the new building should become the default.
3. `template/main.typ`: update the comment on the `landmark:` example in the 封面建筑插图 slide.
4. `assets/landmarks/CREDITS.md`: one row per reference photo (file name, author, URL, license, flipped or cropped). The PNG inherits the most restrictive photo license (CC BY-SA means the PNG is CC BY-SA); state that in the file, and add the license to the README's license table.
5. `AGENTS.md`: update the `assets/` line.
6. Run `nix develop -c just check`, then render page 1 (`typst compile --root . --ignore-system-fonts --pages 1 --ppi 150 template/main.typ out/title.png` inside the devShell) and look at it: the sketch must not collide with the author and institution lines, and its lines must stay readable on the gradient.

Do not commit reference photos or rejected attempts: they are binary and bloat the history. Keep the photo file names and licenses in `CREDITS.md` instead.
