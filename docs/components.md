# Typst component reference

All components below are defined in `typst-template.typ` and are ready to use inside any ` ```{=typst} ... ``` ` block in your `.qmd` file.

---

## `#blueline`

Draws a full-width colored divider line.

**Signature:**

```typst
#blueline(color: rgb("#68ACE5"), thickness: 2pt)
```

**Example:**

````markdown
```{=typst}
#blueline()
```
````

---

## `#source`

Shows right-aligned, italic source text or a caption (usually placed underneath a chart, table, or figure panel).

**Signature:**

```typst
#source(color: black, body)
```

**Example:**

````markdown
```{=typst}
#source("Source: Lab benchmark dataset, 2026")
```
````

---

## `#chart-title`

Shows a centered bold title in the primary brand color for charts and figure groups.

**Signature:**

```typst
#chart-title(body)
```

**Example:**

````markdown
```{=typst}
#chart-title("Runtime comparison across input sizes")
```
````

---

## `#panel`

Wraps content (charts, multi-column grids, key takeaways, or diagrams) inside a light-gray rounded box, with an optional title and source note.

**Signature:**

```typst
#panel(
  title: none,
  source-text: none,
  fill: rgb("#f8f8f8"),
  radius: 5pt,
  inset: 14pt,
  body,
)
```

**Example:**

````markdown
```{=typst}
#panel(
  title: "Key takeaways",
  source-text: "Source: Lab benchmark suite, 2026",
)[
  Aho-Corasick runs in $O(N + M + Z)$ time—over 3x faster than Standard Trie on $N = 10^7$ inputs.
]
```
````

---

## `#status-boxes`

Creates a stat card with a colored header on top and a large centered value below. Works well inside a multi-column `#grid(...)` for highlighting key numbers.

**Signature:**

```typst
#status-boxes(top-text: "", bottom-text: "", header-fill: rgb("#002D72"))
```

**Example:**

````markdown
```{=typst}
#grid(
  columns: (1fr, 1fr, 1fr),
  gutter: 12pt,
  status-boxes(top-text: "COMPILE TIME", bottom-text: "< 200 ms"),
  status-boxes(top-text: "TEST COVERAGE", bottom-text: "98.4%"),
  status-boxes(top-text: "SPEEDUP VS. NAIVE", bottom-text: "3,170x"),
)
```
````

---

## `#connected-boxes`

Returns three grid items `(left-box, connector-line, right-box)` that you can spread (`..`) into a `#grid(...)` for simple step-by-step or before/after callouts.

**Signature:**

```typst
#connected-boxes(text1: "", text2: "", box-fill: rgb("#002D72"), line-color: rgb("#68ACE5"))
```

**Example:**

````markdown
```{=typst}
#align(center)[
  #grid(
    columns: (auto, auto, auto),
    align: center + horizon,
    ..connected-boxes(text1: "Markdown + code", text2: "Publication PDF"),
  )
]
```
````

---

## `#split`

Creates a multi-column layout where you pass relative column widths followed by the content for each column. It automatically subtracts the gap (`gutter`) between columns so they stay within the page width.

**Signature:**

```typst
#split(gutter: 2, ..args)
```

- `gutter`: Gap between columns as a percentage of the page width (default: `2`, meaning `2%`).
- `..args`: The first $n$ arguments are width weights (for example, `50, 30, 20`); the next $n$ arguments are the content blocks for each column.

**Example (mixing Markdown & LaTeX inside columns):**

````markdown
```{=typst}
#split(50, 50)[
```
### Pros

- Compiles in milliseconds
- Clean Git diffs
- Built-in UTF-8 and Vietnamese support
```{=typst}
][
```
### Math support

Supports standard LaTeX math out of the box, for example:

$$
\int_{-\infty}^{\infty} e^{-x^2}\,dx = \sqrt{\pi}
$$
```{=typst}
]
```
````
