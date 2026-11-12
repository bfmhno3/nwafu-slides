// Page background: gradient fill, watermark, then header and footer chrome.
#import "shapes.typ": *
#import "nav.typ": *
#import "header.typ": header-chrome
#import "footer.typ": footer-chrome

#let gradient-fill(st) = place(top + left, rect(
  width: page-w * 1pt,
  height: page-h * 1pt,
  fill: gradient.linear(..st.background-stops, angle: 0deg),
))

/// `kind`: "content" | "outline" | "title". Titles carry no header or footer.
#let chrome(self, kind: "content", title: none, subtitle: none) = {
  let st = self.store
  let mode = st.background
  if mode == "full" {
    gradient-fill(st)
    if kind == "content" {
      // SCU seal bounding box: x 0.705-0.988 W, top 0.708 H, bleeding off the bottom edge.
      place(top + left, block(
        width: page-w * 1pt,
        height: page-h * 1pt,
        clip: true,
        place(
          top + left,
          dx: 319.75pt,
          dy: 180.62pt,
          image("../assets/emblem-watermark.svg", width: 128.35pt),
        ),
      ))
    }
  } else if mode == "lite" and kind == "title" {
    gradient-fill(st)
  }
  if kind != "title" {
    context {
      let info = nav-info(here().page())
      header-chrome(self, info, title, subtitle)
      footer-chrome(self, info)
    }
  }
}
