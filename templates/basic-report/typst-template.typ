// ============================================================================
// Quarto + Typst Academic & Technical Report Template
// ============================================================================

// Convert Typst content/values safely to plain string (used for PDF metadata)
#let to-string(it) = {
  if it == none {
    ""
  } else if type(it) == str {
    it
  } else if type(it) != content {
    str(it)
  } else if it.has("text") {
    it.text
  } else if it.has("children") {
    it.children.map(to-string).join("")
  } else if it.has("body") {
    to-string(it.body)
  } else if it == [ ] {
    " "
  } else {
    ""
  }
}

// Unescape Pandoc-escaped characters (e.g., `\_`, `\#`) inside YAML string options
#let clean-str(it) = {
  if it == none {
    none
  } else {
    to-string(it).replace("\\_", "_").replace("\\#", "#").replace("\\-", "-")
  }
}

// ============================================================================
// Reusable UI & Layout Components
// ============================================================================

#let blueline(color: rgb("#68ACE5"), thickness: 2pt) = {
  line(length: 100%, stroke: thickness + color)
}

#let source(color: black, body) = {
  align(right)[
    #text(
      body,
      style: "italic",
      font: ("Bitter", "DejaVu Serif", "Georgia"),
      size: 9pt,
      fill: color,
    )
  ]
}

#let chart-title(body, color: rgb("#002D72")) = {
  v(4pt)
  align(center)[
    #text(
      body,
      fill: color,
      font: ("Arial", "Liberation Sans", "DejaVu Sans"),
      weight: "bold",
      size: 10.5pt,
    )
  ]
}

#let panel(
  title: none,
  source-text: none,
  fill: rgb("#f8f8f8"),
  radius: 5pt,
  inset: 14pt,
  body,
) = {
  block(
    fill: fill,
    width: 100%,
    inset: inset,
    radius: radius,
    breakable: true,
    [
      #if title != none {
        chart-title(title)
        v(8pt)
      }
      #body
      #if source-text != none {
        v(10pt)
        source(source-text)
      }
    ],
  )
}

#let status-boxes(top-text: "", bottom-text: "", header-fill: rgb("#002D72")) = {
  let header = box(
    width: 100%,
    height: 0.55in,
    fill: header-fill,
    inset: 6pt,
    align(center + horizon)[
      #text(fill: white, weight: "bold", size: 9pt)[#top-text]
    ],
  )

  let value = box(
    width: 100%,
    height: 0.6in,
    fill: white,
    stroke: (x: 0.6pt + rgb("#dce4ee"), bottom: 0.6pt + rgb("#dce4ee")),
    inset: 6pt,
    align(center + horizon)[
      #text(fill: black, weight: "bold", size: 13pt)[#bottom-text]
    ],
  )

  stack(dir: ttb, header, value, spacing: 0pt)
}

#let connected-boxes(
  text1: "",
  text2: "",
  box-fill: rgb("#002D72"),
  line-color: rgb("#68ACE5"),
) = {
  let box-style = (
    width: auto,
    fill: box-fill,
    radius: 3pt,
    inset: (y: 10pt, x: 18pt),
  )

  let left = box(..box-style, align(center + horizon)[
    #text(fill: white, weight: "bold", font: ("Bitter", "DejaVu Serif"), text1)
  ])

  let right = box(..box-style, align(center + horizon)[
    #text(fill: white, weight: "bold", font: ("Bitter", "DejaVu Serif"), text2)
  ])

  let connector = align(center + horizon)[
    #line(length: 48pt, stroke: (paint: line-color, thickness: 2.5pt))
  ]

  (left, connector, right)
}

#let split(gutter: 2, ..args) = {
  let pos = args.pos()
  let n = calc.quo(pos.len(), 2)
  let raw-widths = pos.slice(0, n)
  let contents = pos.slice(n)

  let weight-sum = raw-widths.sum()
  let total-gutter = (n - 1) * gutter
  let usable = 100 - total-gutter
  let widths = raw-widths.map(w => (w / weight-sum * usable) * 1%)

  grid(
    columns: widths,
    gutter: gutter * 1%,
    ..contents,
  )
}

// ============================================================================
// Main Document Layout Function
// ============================================================================

#let article(
  title: [Untitled Document],
  subtitle: none,
  author: none,
  affiliation: none,
  date: none,
  lang: "en",
  logo: none,
  paper: "us-letter",
  fontsize: 11pt,
  mainfont: "Arial",
  headingfont: "Bitter",
  primary-color: "#002D72",
  accent-color: "#4E97E0",
  line-color: "#68ACE5",
  uppercase-title: true,
  doc,
) = {
  let primary = rgb(clean-str(primary-color))
  let accent = rgb(clean-str(accent-color))
  let divider-color = rgb(clean-str(line-color))
  let resolved-logo = clean-str(logo)
  let resolved-lang = clean-str(lang)
  let resolved-paper = clean-str(paper)

  let body-fonts = (clean-str(mainfont), "Liberation Sans", "DejaVu Sans")
  let heading-fonts = (clean-str(headingfont), "DejaVu Serif", "Georgia")
  let mono-fonts = ("DejaVu Sans Mono", "Consolas", "Liberation Mono")

  let display-title = if uppercase-title { upper(title) } else { title }
  let display-date = if date != none {
    if uppercase-title { upper(date) } else { date }
  } else {
    []
  }

  // Dynamic PDF metadata
  let meta-title = to-string(title)
  let meta-author = to-string(author)
  if meta-author != "" {
    set document(title: meta-title, author: meta-author)
  } else if meta-title != "" {
    set document(title: meta-title)
  }

  // Base typography & paragraph styling
  set text(
    lang: resolved-lang,
    font: body-fonts,
    size: fontsize,
  )
  set par(justify: true, leading: 0.65em)

  // Allow long tables and figures to flow across page breaks
  show figure: set block(breakable: true)
  show table: set block(breakable: true)

  // Monospace font for inline & fenced code (Quarto already styles code block containers)
  show raw: set text(font: mono-fonts, size: 9.5pt)

  // Page geometry & running footer banner
  set page(
    paper: resolved-paper,
    margin: (x: 0.8in, bottom: 1in, top: 0.55in),
    footer: {
      rect(
        width: 100%,
        height: 0.65in,
        outset: (x: 15%),
        fill: accent,
        pad(
          top: 14pt,
          block(
            width: 100%,
            fill: accent,
            [
              #grid(
                columns: (3fr, auto, 1fr),
                align(left)[
                  #text(display-title, fill: white, weight: 600, font: heading-fonts, size: 9pt)
                ],
                align(center)[
                  #context text(
                    counter(page).display("1 / 1", both: true),
                    fill: white,
                    weight: 600,
                    font: heading-fonts,
                    size: 9pt,
                  )
                ],
                align(right)[
                  #text(display-date, fill: white, weight: 600, font: heading-fonts, size: 9pt)
                ],
              )
            ],
          ),
        ),
      )
    },
  )

  // Heading hierarchy (compatible with Typst 0.11+ and newer)
  show heading: set block(above: 1.4em, below: 0.75em)
  show heading: it => {
    let sizes = (
      "1": 16pt,
      "2": 13.5pt,
      "3": 12pt,
      "4": 11pt,
    )
    let level = str(it.level)
    let size = if level in sizes { sizes.at(level) } else { 10.5pt }
    let heading-color = if level == "1" { primary } else { rgb("#1e293b") }

    set text(size: size, fill: heading-color, font: heading-fonts, weight: "bold")
    if uppercase-title and level != "1" { upper(it) } else { it }
  }

  // Document Header (automatically adapts whether a logo is provided or not)
  if resolved-logo != none and resolved-logo != "" {
    align(left)[
      #image(resolved-logo, height: 0.7in, alt: "Organization logo")
    ]
    v(6pt)
  }

  blueline(color: divider-color)
  v(10pt)

  align(center)[
    #text(size: 19pt, fill: primary, weight: "bold", font: heading-fonts)[#display-title]
    #if subtitle != none [
      #v(4pt)
      #text(size: 11.5pt, fill: rgb("#475569"), font: heading-fonts)[#subtitle]
    ]
    #if author != none [
      #v(6pt)
      #text(size: 10.5pt, style: "italic", fill: rgb("#334155"))[#author]
    ]
    #if affiliation != none [
      #v(2pt)
      #text(size: 9.5pt, style: "italic", fill: rgb("#64748b"))[#affiliation]
    ]
  ]

  v(10pt)
  blueline(color: divider-color)
  v(18pt)

  doc
}
