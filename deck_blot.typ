// No Western Blot, blot design: the five forbidden words are bands on a blot.
// The card list, card back and rules page come from deck.typ. The bands are pictures in blot/.
#import "deck.typ": W, H, bleed, label, spare-colours, categories, sheets, card-back, back-ground, backs, rules, display, blank, write-box, own-colour
#set document(title: "No Western Blot, blot design")
#set text(font: ("Inter", "DejaVu Sans"), fill: rgb("#14161b"), hyphenate: false)

#let ink = rgb("#14161b")
#let film = gradient.linear(rgb("#f4f3ee"), rgb("#e6e7e4"), angle: 90deg)
#let head = 82pt                                  // height of the coloured block
#let foot = if label == "" { 6pt } else { 9pt }   // coloured strip, so a cut that drifts shows no pale edge

// Colour for each category. A category not listed here takes the next spare colour.
#let named-colours = (
  "DNA & RNA": rgb("#5b3e96"), "Cloning": rgb("#b84300"), "Protein": rgb("#0072b2"),
  "Cells & Imaging": rgb("#00735a"), "Bench Gear": rgb("#4a4f57"), "Mix & Measure": rgb("#a3246e"),
)
#let colours = {
  let out = (:)
  let spare = 0
  for c in categories {
    if c in named-colours { out.insert(c, named-colours.at(c)) } else {
      out.insert(c, spare-colours.at(calc.rem(spare, spare-colours.len())))
      spare += 1
    }
  }
  out.insert("", own-colour)
  out
}

// ---- Icons, drawn on a 40 x 40 grid ----
#let icon(cat, s, p) = box(width: s, height: s, {
  let u = s / 40
  let at(a) = (a.at(0) * u, a.at(1) * u)
  let st(w) = stroke(paint: p, thickness: w * u, cap: "round", join: "round")
  let l(a, b, w: 4) = place(line(start: at(a), end: at(b), stroke: st(w)))
  let ring(x, y, r, w: 4) = place(dx: (x - r) * u, dy: (y - r) * u, circle(radius: r * u, stroke: st(w)))
  let disc(x, y, r) = place(dx: (x - r) * u, dy: (y - r) * u, circle(radius: r * u, fill: p))
  if cat == "DNA & RNA" {                // double helix
    let x(t, k) = 20 + k * 9.5 * calc.cos((t - 3) / 17 * calc.pi)
    for k in (1, -1) {
      place(curve(stroke: st(4), curve.move(at((x(3, k), 3))), ..range(4, 38).map(t => curve.line(at((x(t, k), t))))))
    }
    for t in (5, 20, 35) { l((x(t, 1), t), (x(t, -1), t), w: 3) }
  } else if cat == "Cloning" {           // plasmid with an insert
    ring(20, 20, 14)
    let p2(t) = at((20 + 14 * calc.cos(t * 1deg), 20 + 14 * calc.sin(t * 1deg)))
    place(curve(stroke: stroke(paint: p, thickness: 9 * u, cap: "butt"), curve.move(p2(-80)), ..range(-75, -9, step: 5).map(t => curve.line(p2(t)))))
  } else if cat == "Protein" {           // antibody
    l((17.4, 20), (17.4, 36)); l((22.6, 20), (22.6, 36))
    l((17.4, 20), (7, 7)); l((22.6, 20), (33, 7))
    l((11, 20), (3.4, 10.4)); l((29, 20), (36.6, 10.4))
  } else if cat == "Cells & Imaging" {   // cell with a nucleus
    ring(20, 20, 16)
    disc(23, 22, 6.5)
    disc(12.5, 14.5, 2)
  } else if cat == "Bench Gear" {        // microcentrifuge tube
    l((9, 6), (31, 6), w: 5)
    place(curve(stroke: st(4), curve.move(at((12, 9))), curve.line(at((12, 22))), curve.line(at((18, 36))),
      curve.line(at((22, 36))), curve.line(at((28, 22))), curve.line(at((28, 9)))))
    place(curve(fill: p, curve.move(at((13, 22))), curve.line(at((27, 22))), curve.line(at((21.5, 35))), curve.line(at((18.5, 35))), curve.close()))
  } else if cat == "Mix & Measure" {     // flask
    l((14, 5), (26, 5), w: 4)
    place(curve(stroke: st(4), curve.move(at((16.5, 6))), curve.line(at((16.5, 16))), curve.line(at((6, 35))),
      curve.line(at((34, 35))), curve.line(at((23.5, 16))), curve.line(at((23.5, 6)))))
    place(curve(fill: p, curve.move(at((12, 25))), curve.line(at((28, 25))), curve.line(at((33, 34))), curve.line(at((7, 34))), curve.close()))
  } else if cat != "" {                  // any new category: its first letter
    place(center + horizon, text(font: display, size: s * 0.95, weight: "bold", fill: p, upper(cat.first())))
  }
})

// Set a text at one size, or a little smaller when it is too wide. Stops below the smallest size.
#let fit(most, size, least, what, body) = context {
  let w = measure(text(size: size, body)).width
  let s = if w <= most { size } else { calc.max(size * (most / w) * 0.995, least) }
  assert(measure(text(size: s, body)).width <= most, message: "too wide: " + what)
  text(size: s, body)
}

// ---- Bands: five styles of the same length, in a different order on each card ----
#let band-heights = (24, 22, 20.5, 19, 18.5)
#let band-gap = (128 - band-heights.sum()) / 4
#let band-order(n) = {
  let left = range(5)
  let k = calc.rem(n * 37 + 11, 120)
  let out = ()
  for m in (24, 6, 2, 1, 1) { out.push(left.remove(calc.quo(k, m))); k = calc.rem(k, m) }
  out
}

#let card(c, n) = {
  let col = colours.at(c.cat)
  let num = if n < 10 { "0" + str(n) } else { str(n) }
  box(width: W, height: H, clip: true, {
    // coloured block: number, category, icon and target word
    place(dx: 12pt, dy: 4.5pt, box(height: 22pt, align(horizon, {
      set text(weight: "bold", fill: white, tracking: 0.4pt)
      fit(130pt, 8.5pt, 7.4pt, "category " + c.cat, if blank { upper(c.cat) } else { num + h(5pt) + upper(c.cat) })
    })))
    place(top + right, dx: -8pt, dy: 4.5pt, circle(radius: 11pt, fill: white, inset: 0pt, align(center + horizon, icon(c.cat, 16pt, col))))
    place(dx: 11.5pt, dy: 28pt, box(height: 45.5pt, align(horizon, {
      set text(font: display, weight: "bold", fill: white, tracking: -0.4pt, top-edge: "cap-height", bottom-edge: "baseline")
      set par(leading: 7.5pt)
      fit(W - 22pt, 26pt, 23.8pt, "word " + c.word, c.show-as.split("\n").join(linebreak()))
    })))
    if blank {     // white boxes that take a pen
      if c.cat == "" { place(dx: 11pt, dy: 7pt, write-box(120pt, 17pt, r: 3pt)) }
      place(dx: 11pt, dy: 30pt, write-box(W - 22pt, 45pt))
    }
    // size ladder
    for (y, h, t) in ((94, 3, 250), (111, 3, 130), (126, 3, 100), (146, 6.2, 70), (171, 3, 35), (191, 3, 25), (209, 3.8, 15)) {
      place(dx: 23.5pt, dy: y * 1pt, rect(width: 12pt, height: h * 1pt, radius: h * 0.5pt, fill: col))
      place(dx: 6pt, dy: (y + h / 2) * 1pt - 4pt, box(width: 15.5pt, height: 8pt, align(right + horizon, text(size: 6.8pt, weight: "semibold", str(t)))))
    }
    // forbidden words
    let y = 91
    if blank { for i in range(5) {     // faint bands, one height, to write on
      place(dx: 33pt, dy: 80.5pt + i * 26.4pt, image("blot/band_blank.png", width: 145pt))
    } } else { for (k, f) in band-order(n).zip(c.no) {
      let h = band-heights.at(k)
      place(dx: 33pt, dy: (y - 10) * 1pt, image("blot/band_" + str(k + 1) + ".png", width: 145pt))
      place(dx: 41pt, dy: y * 1pt + 0.6pt, box(width: 129pt, height: h * 1pt, align(center + horizon, {
        set text(weight: "bold", fill: white)
        fit(123pt, 15.5pt, 12.1pt, "forbidden word " + f + " on card " + c.word, f)
      })))
      y += h + band-gap
    } }
    // difficulty, drawn as a loading control
    place(dx: 11pt, dy: if blank { 231pt } else { 227pt }, text(size: 6.4pt, weight: "bold", par(leading: 2pt)[LEVEL #if not blank [\ #c.diff of 3]]))
    place(dx: 41pt, dy: 226pt, box(width: 129pt, height: 15.5pt, stroke: 0.8pt + ink, fill: rgb("#f6f6f3")))
    for i in range(3) {
      let on = i < c.diff
      place(dx: 50pt + i * 40.5pt, dy: 230.45pt, rect(width: 30pt, height: 6.6pt, radius: 3.3pt, fill: if on { ink } else { none }, stroke: if on { none } else { 0.7pt + rgb("#8b9097") }))
    }
    if label != "" { place(bottom, box(width: W, height: foot, align(center + horizon, text(size: 5.6pt, weight: "semibold", fill: white, tracking: 0.7pt, label)))) }
  })
}

// ---- Sheets: 9 cards of one colour. Colour and film run through every cut. ----
#set page(paper: "us-letter", margin: 0pt)
#let ox = 0.5in
#let oy = 0.25in
#for (s, sheet) in sheets.enumerate() {
  let col = colours.at(sheet.first().cat)
  let first = sheets.slice(0, s).map(x => x.len()).sum(default: 0) + 1
  page({
    place(dx: ox - bleed, dy: oy - bleed, rect(width: 3 * W + 2 * bleed, height: 3 * H + 2 * bleed, fill: col))
    for r in range(3) { place(dx: ox - bleed, dy: oy + r * H + head, rect(width: 3 * W + 2 * bleed, height: H - head - foot, fill: film)) }
    for (i, c) in sheet.enumerate() {
      place(dx: ox + calc.rem(i, 3) * W, dy: oy + calc.quo(i, 3) * H, card(c, first + i))
    }
    let hair = 0.35pt + col.lighten(45%)
    for k in range(4) {
      let x = ox + k * W
      let y = oy + k * H
      place(line(start: (x, oy - bleed), end: (x, oy + 3 * H + bleed), stroke: hair))
      place(line(start: (ox - bleed, y), end: (ox + 3 * W + bleed, y), stroke: hair))
      for (a, b) in ((0.14in, 0.34in), (8.16in, 8.36in)) {
        place(line(start: (a, y), end: (b, y), stroke: 0.5pt + black))
      }
    }
  })
  if backs {
    page({
      place(dx: ox - bleed, dy: oy - bleed, rect(width: 3 * W + 2 * bleed, height: 3 * H + 2 * bleed, fill: back-ground))
      for i in range(9) { place(dx: ox + calc.rem(i, 3) * W, dy: oy + calc.quo(i, 3) * H, card-back(named-colours.values())) }
    })
  }
}

// ---- Rules page ----
#let level(n) = box(baseline: 0.5pt, stack(dir: ltr, spacing: 2.4pt, ..range(3).map(i =>
  rect(width: 8.5pt, height: 5.4pt, radius: 2.7pt, fill: if i < n { ink } else { none }, stroke: 0.9pt + ink))))
#if not blank { rules(named-colours.values(), d: level, word-place: "in the coloured block", list-place: "in the dark bands") }
