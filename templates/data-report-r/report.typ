// Some definitions presupposed by pandoc's typst output.
#let blockquote(body) = [
  #set text( size: 0.92em )
  #block(inset: (left: 1.5em, top: 0.2em, bottom: 0.2em))[#body]
]

#let horizontalrule = [
  #line(start: (25%,0%), end: (75%,0%))
]

#let endnote(num, contents) = [
  #stack(dir: ltr, spacing: 3pt, super[#num], contents)
]

#show terms: it => {
  it.children
    .map(child => [
      #strong[#child.term]
      #block(inset: (left: 1.5em, top: -0.4em))[#child.description]
      ])
    .join()
}

// Some quarto-specific definitions.

#show raw.where(block: true): block.with(
    fill: luma(230), 
    width: 100%, 
    inset: 8pt, 
    radius: 2pt
  )

#let block_with_new_content(old_block, new_content) = {
  let d = (:)
  let fields = old_block.fields()
  fields.remove("body")
  if fields.at("below", default: none) != none {
    // TODO: this is a hack because below is a "synthesized element"
    // according to the experts in the typst discord...
    fields.below = fields.below.amount
  }
  return block.with(..fields)(new_content)
}

#let empty(v) = {
  if type(v) == "string" {
    // two dollar signs here because we're technically inside
    // a Pandoc template :grimace:
    v.matches(regex("^\\s*$")).at(0, default: none) != none
  } else if type(v) == "content" {
    if v.at("text", default: none) != none {
      return empty(v.text)
    }
    for child in v.at("children", default: ()) {
      if not empty(child) {
        return false
      }
    }
    return true
  }

}

// Subfloats
// This is a technique that we adapted from https://github.com/tingerrr/subpar/
#let quartosubfloatcounter = counter("quartosubfloatcounter")

#let quarto_super(
  kind: str,
  caption: none,
  label: none,
  supplement: str,
  position: none,
  subrefnumbering: "1a",
  subcapnumbering: "(a)",
  body,
) = {
  context {
    let figcounter = counter(figure.where(kind: kind))
    let n-super = figcounter.get().first() + 1
    set figure.caption(position: position)
    [#figure(
      kind: kind,
      supplement: supplement,
      caption: caption,
      {
        show figure.where(kind: kind): set figure(numbering: _ => numbering(subrefnumbering, n-super, quartosubfloatcounter.get().first() + 1))
        show figure.where(kind: kind): set figure.caption(position: position)

        show figure: it => {
          let num = numbering(subcapnumbering, n-super, quartosubfloatcounter.get().first() + 1)
          show figure.caption: it => {
            num.slice(2) // I don't understand why the numbering contains output that it really shouldn't, but this fixes it shrug?
            [ ]
            it.body
          }

          quartosubfloatcounter.step()
          it
          counter(figure.where(kind: it.kind)).update(n => n - 1)
        }

        quartosubfloatcounter.update(0)
        body
      }
    )#label]
  }
}

// callout rendering
// this is a figure show rule because callouts are crossreferenceable
#show figure: it => {
  if type(it.kind) != "string" {
    return it
  }
  let kind_match = it.kind.matches(regex("^quarto-callout-(.*)")).at(0, default: none)
  if kind_match == none {
    return it
  }
  let kind = kind_match.captures.at(0, default: "other")
  kind = upper(kind.first()) + kind.slice(1)
  // now we pull apart the callout and reassemble it with the crossref name and counter

  // when we cleanup pandoc's emitted code to avoid spaces this will have to change
  let old_callout = it.body.children.at(1).body.children.at(1)
  let old_title_block = old_callout.body.children.at(0)
  let old_title = old_title_block.body.body.children.at(2)

  // TODO use custom separator if available
  let new_title = if empty(old_title) {
    [#kind #it.counter.display()]
  } else {
    [#kind #it.counter.display(): #old_title]
  }

  let new_title_block = block_with_new_content(
    old_title_block, 
    block_with_new_content(
      old_title_block.body, 
      old_title_block.body.body.children.at(0) +
      old_title_block.body.body.children.at(1) +
      new_title))

  block_with_new_content(old_callout,
    new_title_block +
    old_callout.body.children.at(1))
}

// 2023-10-09: #fa-icon("fa-info") is not working, so we'll eval "#fa-info()" instead
#let callout(body: [], title: "Callout", background_color: rgb("#dddddd"), icon: none, icon_color: black) = {
  block(
    breakable: false, 
    fill: background_color, 
    stroke: (paint: icon_color, thickness: 0.5pt, cap: "round"), 
    width: 100%, 
    radius: 2pt,
    block(
      inset: 1pt,
      width: 100%, 
      below: 0pt, 
      block(
        fill: background_color, 
        width: 100%, 
        inset: 8pt)[#text(icon_color, weight: 900)[#icon] #title]) +
      if(body != []){
        block(
          inset: 1pt, 
          width: 100%, 
          block(fill: white, width: 100%, inset: 8pt, body))
      }
    )
}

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
    if level == "1" and uppercase-title { upper(it) } else { it }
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
#show: doc => article(
      title: [Báo cáo thực nghiệm hiệu năng thuật toán],
        subtitle: [So sánh Naive Search, Standard Trie, Maximal Munch và Aho-Corasick],
        author: [Leatuyr Bertyk],
        affiliation: [FIT | HCMUS],
        date: [tháng 12, 2026],
        lang: "vi",
        logo: "assets/fit\_logo.png",
        paper: "us-letter",
        fontsize: 11pt,
        mainfont: "Arial",
        headingfont: "Bitter",
            doc,
)


= Kết quả thực nghiệm
<kết-quả-thực-nghiệm>
#panel(
  title: "So sánh hiệu năng: Naive Search, Standard Trie, Maximal Munch và Aho-Corasick",
  source-text: "Nguồn: Dữ liệu thực nghiệm"
)[
  #grid(
    columns: (1fr, 1fr),
    gutter: 15pt,
    image("report_files/figure-typst/panel_1_1.svg", width: 100%),
    image("report_files/figure-typst/panel_1_2.svg", width: 100%)
  )
]
= Phân tích & nhận xét
<phân-tích-nhận-xét>
Hai biểu đồ trên là minh chứng rõ nét cho sự phân hóa hiệu năng giữa phương pháp vét cạn và các phương pháp ứng dụng cấu trúc cây hoặc Automaton. Cụ thể, ta rút ra ba nhận định chính:

+ Sự suy giảm của thuật toán vét cạn: Ở cả hai kịch bản thực nghiệm, #emph[Naive Search] luôn có thời gian thực thi cao nhất và tăng tuyến tính mạnh khi kích thước dữ liệu $N$ hoặc kích thước từ điển $K$ phình to (lên tới $19 thin 758 , 71 upright("s")$ tại $N = 10^7$).
+ Bước nhảy vọt của cấu trúc Trie và chiến lược Maximal Munch: Cấu trúc Trie rút ngắn thời gian thực thi xuống chỉ còn $20 , 380 upright("s")$ tại mốc dữ liệu lớn nhất. Giữa #emph[Standard Trie] và #emph[Maximal Munch];, hiệu năng gần như tương đương (chênh lệch khoảng $0 , 2 upright("s")$).
+ Ưu thế vượt trội của Aho-Corasick: Nhờ #emph[failure links];, thuật toán Aho-Corasick chỉ mất $6 , 232 upright("s")$ tại $N = 10^7$, nhanh hơn hơn 3 lần so với Trie tiêu chuẩn và hơn $3 thin 100$ lần so với tìm kiếm vét cạn.

= Tóm tắt đa cột với `#split`
<tóm-tắt-đa-cột-với-split>
#split(33, 33, 34)[
#strong[Naive Search]

Độ phức tạp $O (N dot.op M)$, phù hợp làm chuẩn đối chiếu trên tập dữ liệu nhỏ.

][
#strong[Standard Trie]

Cải thiện rõ rệt tốc độ tra cứu tiền tố nhờ tổ chức từ điển dạng cây.

][
#strong[Aho-Corasick]

Tối ưu cho bài toán tìm kiếm đa mẫu quy mô lớn với độ phức tạp $O (N + M + Z)$.

]



