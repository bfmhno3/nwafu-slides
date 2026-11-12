// Line-art campus buildings for the title slide. The PNGs are produced from
// assets/source/landmarks/*.png by `just landmarks`.
#let landmark-names = ("sanhao",)

/// A campus building drawing: "sanhao" (三号教学楼).
#let landmark(name, height: 112pt) = {
  assert(
    name in landmark-names,
    message: "nwafu-theme: unknown landmark \""
      + name
      + "\", expected one of "
      + landmark-names.join(", "),
  )
  image("../assets/landmarks/" + name + ".png", height: height)
}
