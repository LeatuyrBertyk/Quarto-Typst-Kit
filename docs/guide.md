# Usage & guide

This guide explains how the **Quarto + Typst** build pipeline works, how to customize your document using YAML settings, and how to use features like multi-column Markdown, vector diagrams, R/Python charts, and parameterized batch reports.

---

## 1. How the pipeline works

When you run `quarto render report.qmd`, Quarto runs three steps:

```plaintext
report.qmd
  │
  ├─► 1. Code execution (Knitr for R / Jupyter for Python / skipped for plain Markdown)
  │        Runs code chunks, builds charts/tables, and inserts raw Typst output
  │
  ├─► 2. Pandoc conversion
  │        Turns Markdown + LaTeX math into Typst markup, applying:
  │          • typst-template.typ (layout rules and custom helper functions)
  │          • typst-show.typ     (passes YAML settings into `#show: doc => article(...)`)
  │
  ├─► 3. Typst compilation (built into Quarto)
  │        Compiles the intermediate `.typ` file into a vector PDF in milliseconds
  │
  └─► report.pdf (+ report.typ when `keep-typ: true`)
```

Keeping `keep-typ: true` in your YAML header is useful when debugging layouts because you can open and inspect the generated `report.typ` file.

---

## 2. YAML frontmatter reference

You can set any of the options below at the top of your `.qmd` file without editing `typst-template.typ`:

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `title` | string | `"Untitled Document"` | Main document title (shown in the header and left footer). |
| `subtitle` | string | *(none)* | Optional subtitle shown below the main title. |
| `author` | string | *(none)* | Author name (saved in PDF metadata and optionally shown under the header). |
| `affiliation` | string | *(none)* | Optional school, department, or organization line under the author. |
| `date` | string / `today` | *(none)* | Document date (shown in the right footer). |
| `date-format` | string | `"MMMM, YYYY"` | Quarto date format string (e.g., `"MMMM DD, YYYY"`). |
| `lang` | string | `"en"` | Document language code (`"en"`, `"vi"`, etc.) for hyphenation and accessibility. |
| `logo` | path | *(none)* | Path to a header logo image (e.g., `"assets/fit_logo.png"`). Leave out for a minimal text header. |
| `paper` | string | `"us-letter"` | Page size (`"us-letter"`, `"a4"`, etc.). |
| `fontsize` | length | `11pt` | Base body font size (`10pt`, `11pt`, `12pt`). |
| `mainfont` | string | `"Arial"` | Body font (falls back cleanly to `"Liberation Sans"`, `"DejaVu Sans"`). |
| `headingfont` | string | `"Bitter"` | Font for headings, header title, and footer (falls back to `"DejaVu Serif"`). |
| `primary-color` | hex | `"#002D72"` | Main dark color for the title, H1 headings, and stat card headers. |
| `accent-color` | hex | `"#4E97E0"` | Color of the bottom footer banner. |
| `line-color` | hex | `"#68ACE5"` | Color for horizontal rules (`#blueline`) and connector lines. |
| `uppercase-title` | bool | `true` | Show the document title and H1 headings in uppercase (`true` / `false`). |

### Minimalist vs. branded header

- Branded header: Add `logo: "assets/fit_logo.png"` in YAML. Your logo is placed at the top-left above a full-width blue line, followed by the centered title and a closing line.
- Minimalist header: Simply leave out `logo:` (or set `logo: ""`). The template automatically switches to a clean double-line title header—great for contest solutions, homework sets, or short technical notes.

---

## 3. Writing math

Quarto converts standard LaTeX math straight into Typst equations:

- Inline math: `$f_{\text{FD}}(E) = \frac{1}{1 + \exp((E - E_F)/(k_B T))}$`
- Display math:

  ```markdown
  $$
  \frac{\partial c(x, t)}{\partial t} = D \frac{\partial^2 c(x, t)}{\partial x^2}
  $$
  ```

- Piecewise formulas and matrices:

  ```markdown
  $$
  \rho(z) =
  \begin{cases}
    0 & \text{if } z < -L_1 \\
    \rho_1 < 0 & \text{if } -L_1 < z < 0 \\
    \rho_2 > 0 & \text{if } 0 < z < L_2 \\
    0 & \text{if } z > L_2
  \end{cases}
  $$
  ```

> **Tip:** Avoid LaTeX-only cross-reference commands like `\ref{tab:foo}`. Use Quarto's built-in cross-references (`@tbl-foo`, `@fig-bar`, `@eq-baz`) instead so links work across Typst, HTML, and LaTeX outputs.

---

## 4. Multi-column Markdown with `#split`

Because Quarto lets you open and close raw Typst blocks around regular Markdown, you can put normal Markdown formatting, bullet lists, and LaTeX math inside any column of `#split(...)`:

````markdown
```{=typst}
#split(60, 40)[
```
**Left column (60%):** Supports full Markdown, lists, and math such as $E = mc^2$.
```{=typst}
][
```
**Right column (40%):** Automatically sized with clean spacing between columns.
```{=typst}
]
```
````

You can use 2, 3, or more columns, and change the gap percentage between them with `#split(gutter: 4, 50, 50)[...][...]`.

---

## 5. Native Typst vector diagrams

To draw sharp decision trees, architecture boxes, and flowcharts that stay crisp at any zoom level (unlike blurry PNGs), write Typst drawing code inside a ` ```{=typst} ` block:

````markdown
```{=typst}
#align(center)[
  #let node(label, accent: rgb("#002D72")) = rect(
    width: 120pt,
    height: 30pt,
    radius: 6pt,
    fill: white,
    stroke: 1.5pt + accent,
    align(center + horizon)[#text(size: 9pt, weight: "bold")[#label]],
  )

  #grid(
    columns: (auto, 36pt, auto, 36pt, auto),
    align: center + horizon,
    node("Source (.qmd)"),
    line(length: 100%, stroke: 1.5pt + rgb("#68ACE5")),
    node("Pandoc + Typst"),
    line(length: 100%, stroke: 1.5pt + rgb("#68ACE5")),
    node("Output (.pdf)", accent: rgb("#4E97E0")),
  )
]
```
````

For more detailed diagrams with fixed coordinates (such as multi-level decision trees), put `place(...)` elements inside a fixed-size `#box(width: ..., height: ...)` and resize the whole diagram cleanly with `#scale(85%, reflow: true)[...]`.

---

## 6. Reproducible charts with R or Python

### Using R (`ggplot2` -> transparent SVG -> Typst panel)

See `templates/data-report-r/` for a complete working example:

1. Create `ggplot2` plots with a transparent outer background (`plot.background = element_rect(fill = "transparent", color = NA)`).
2. Save each plot as a sharp `.svg` file with `ggsave(..., bg = "transparent")`.
3. Output a styled Typst `#panel(...)` grid directly from an R chunk using `#| results: asis` and `cat(...)`.

### Using Python (`matplotlib` -> SVG)

The same workflow works with Python (just make sure `jupyter` and `matplotlib` are installed):

````markdown
```{python}
#| label: fig-benchmark
#| fig-cap: "Execution time across input sizes."
import matplotlib.pyplot as plt

x = [10, 100, 1000, 10000]
y = [0.01, 0.04, 0.19, 0.92]

fig, ax = plt.subplots(figsize=(5, 3))
ax.plot(x, y, marker="o", color="#002D72")
ax.set_xscale("log")
ax.set_xlabel("Input size (N)")
ax.set_ylabel("Time (s)")
plt.tight_layout()
plt.show()
```
````

---

## 7. Parameterized batch report generation

One of Quarto's best features is generating many customized reports from a single `.qmd` file.

1. Define parameters in your YAML header:

   ```yaml
   params:
     region: "Ho Chi Minh City"
     year: 2026
   ```

2. Pass different values from the command line:

   ```bash
   quarto render report.qmd -P region:"Ha Noi" -P year:2026 -o report-hanoi.pdf
   ```

3. Or loop through a list of inputs in R (`quarto::quarto_render`) or Python (`subprocess.run`) to generate an entire batch of reports automatically.

---

## 8. Troubleshooting

- Manual page breaks: Put `{{< pagebreak >}}` on its own line anywhere in your Markdown.
- Long tables getting cut off: Already handled in `typst-template.typ` with `show figure: set block(breakable: true)` and `show table: set block(breakable: true)`.
- Vietnamese text or missing fonts: Set `lang: vi` in YAML and pick a `mainfont` and `headingfont` that support Vietnamese characters (such as `Arial`, `Times New Roman`, `Inter`, `Roboto`, `Bitter`, or `DejaVu Sans`). List the fonts installed on your machine with:

  ```bash
  quarto typst fonts
  ```

- Accessible PDFs (`pdf-standard: ua-1`): Supported in Quarto 1.7+ (Typst 0.13+). If you are on Quarto 1.5–1.6, remove `pdf-standard: ua-1` or upgrade Quarto to use PDF/UA-1 output.
