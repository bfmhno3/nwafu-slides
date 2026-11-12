#import "shapes.typ": hit-link
// Document-structure queries shared by header, footer and outline.
// Every slide emits one <nwafu-frame> marker (value: true on appendix slides).
// Sections are <nwafu-section> metadata emitted by the section hook (no page of their own).
// Subsections are real level-2 headings, which sit on their outline slide.

/// Marker emitted once per slide (first subslide) from the page header.
#let frame-marker(appendix: false) = [#metadata(appendix)<nwafu-frame>]

/// Marker emitted by the section hook.
#let section-marker(body) = [#metadata(body)<nwafu-section>]

#let order-key(item) = item.page * 100000 + item.y

/// Structure at page `p`. Call inside `context`.
#let nav-info(p) = {
  let frames = query(<nwafu-frame>).map(m => (
    page: m.location().page(),
    appendix: m.value,
    loc: m.location(),
  ))
  let past = frames.filter(f => f.page <= p)
  let in-appendix = past.len() > 0 and past.last().appendix
  let part = frames.filter(f => f.appendix == in-appendix)
  let apx-first = frames.find(f => f.appendix)
  let apx-page = if apx-first == none { none } else { apx-first.page }
  let in-part(page) = if in-appendix {
    apx-page != none and page >= apx-page
  } else {
    apx-page == none or page < apx-page
  }

  let item(level, body, loc) = {
    let pos = loc.position()
    (level: level, body: body, loc: loc, page: pos.page, y: pos.y.pt())
  }
  let all = (
    query(<nwafu-section>).map(m => item(1, m.value, m.location()))
      + query(heading.where(level: 2)).map(h => item(2, h.body, h.location()))
  )
    .filter(h => in-part(h.page))
    .sorted(key: h => (order-key(h), h.level))
  let sections = all.filter(h => h.level == 1)
  let reached = all.filter(h => h.page <= p)
  let cur-sub = none
  let cur-sec = none
  for h in reached {
    if h.level == 1 {
      cur-sec = h
      cur-sub = none
    } else {
      cur-sub = h
    }
  }
  // Subsections of the current section, in order.
  let subs = ()
  let collecting = false
  for h in all {
    if h.level == 1 {
      collecting = cur-sec != none and h.loc == cur-sec.loc
    } else if collecting {
      subs.push(h)
    }
  }
  let sub-idx = if cur-sub == none { none } else {
    subs.position(h => h.loc == cur-sub.loc)
  }
  // Frames inside the current subsection: [sub page, next section or subsection page).
  let sub-frames = ()
  if cur-sub != none {
    let start = cur-sub.page
    let following = all.filter(h => order-key(h) > order-key(cur-sub))
    let stop = if following.len() == 0 { 1000000 } else {
      following.first().page
    }
    sub-frames = part.filter(f => f.page >= start and f.page < stop)
  }
  (
    frames: part,
    cur: past.filter(f => f.appendix == in-appendix).len(),
    total: part.len(),
    in-appendix: in-appendix,
    sections: sections,
    cur-sec: cur-sec,
    cur-sub: cur-sub,
    subs: subs,
    sub-idx: sub-idx,
    sub-frames: sub-frames,
  )
}

/// First frame at or after `page`, or none.
#let first-frame-from(frames, page) = frames.find(f => f.page >= page)

/// Last frame strictly before `page`, or none.
#let last-frame-before(frames, page) = {
  let before = frames.filter(f => f.page < page)
  if before.len() == 0 { none } else { before.last() }
}

#let maybe-link(frame, body, size) = if frame == none { body } else {
  hit-link(frame.loc, body, size)
}
