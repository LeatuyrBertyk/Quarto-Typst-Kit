# Academic and technical publishing kit using Quarto + Typst

[![Quarto](https://img.shields.io/badge/Quarto-report-75AADB?logo=quarto&logoColor=white)](https://quarto.org/)
[![Typst](https://img.shields.io/badge/Typst-typesetting-239DAD?logo=typst&logoColor=white)](https://typst.app/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A ready-to-use collection of templates for building clean PDF documents (coursework reports, lab benchmarks, problem sets, contest solutions, and especially data-driven research briefs) with **[Quarto](https://quarto.org/)** and **[Typst](https://typst.app/)**.

---

## What is Quarto + Typst?

**[Quarto](https://quarto.org/)** is an open-source publishing tool built on Pandoc. It lets you combine normal text (Markdown), math equations (LaTeX), and runnable code (R, Python, Julia, or Observable JS) inside a single plain-text `.qmd` file.

**[Typst](https://typst.app/)** is a modern, fast alternative to LaTeX written in Rust. Since Quarto 1.4+, Typst comes built into the Quarto CLI, so you can produce clean, publication-ready PDFs in milliseconds without installing LaTeX.

Together, Quarto + Typst gives you:

1. Simple Markdown writing: easy to read, fast to edit, and clean in Git diffs.
2. Flexible Typst layouts: custom headers, footers, multi-column grids, stat cards, and built-in vector diagrams.
3. Live code and data: charts, tables, and numbers are generated straight from your code so everything stays up to date.

---

## Why this stack is powerful?

### Comparison with other tools

| Aspect | Traditional LaTeX | Word / Google Docs | **Quarto + Typst** |
| --- | --- | --- | --- |
| **Compile speed** | Seconds to minutes (multiple passes) | Instant, manual formatting | **Milliseconds** (built-in Rust engine) |
| **Install size** | 2–5 GB TeX distribution | Proprietary desktop/web app | **Single Quarto CLI install** |
| **Writing & Git diffs** | Heavy macro syntax | Binary `.docx` (no clean Git diffs) | **Plain Markdown + LaTeX math** |
| **Custom layouts** | Hard to learn (TikZ, PGF) | Tedious manual alignment | **Simple Typst helper functions** |
| **Data & code** | External scripts + manual copy-paste | Manual screenshots and tables | **Runs R / Python / Julia directly** |
| **Vietnamese & Unicode** | Needs XeLaTeX/LuaLaTeX setup | Built-in | **Works out of the box (UTF-8)** |
| **Generating many reports** | Complex shell or Make scripts | Not practical | **Parameterized `.qmd` (`params:`)** |

### Highlights included in this kit

- Easy YAML settings: Change `title`, `subtitle`, `author`, `date`, `lang`, `logo`, `paper`, `fontsize`, fonts, and colors right at the top of your `.qmd` file, no need to touch `.typ` files for each new document.
- Works 100% offline: No external Typst packages need to be downloaded to compile.
- Smart header styles: Add `logo: "assets/fit_logo.png"` to show an organization logo at the top, or leave it out for a clean, minimal text header.
- Page-friendly tables and figures: Long tables and tall figures flow cleanly across pages instead of getting cut off or leaving awkward empty gaps.
- Reusable Typst components: Built-in helpers for multi-column layouts (`#split`), stat cards (`#status-boxes`), connected badges (`#connected-boxes`), figure boxes (`#panel`), divider lines (`#blueline`), and source notes (`#source`).
- Built-in vector diagrams: Draw sharp decision trees, flowcharts, and diagrams directly inside your `.qmd` file using Typst shapes (`rect`, `line`, `place`, `scale`),no external drawing app needed.
- Reproducible R/ggplot2 workflow: Includes a helper (`R/render.R`) that exports transparent SVG charts and places them into styled multi-panel Typst boxes automatically.

---

## Repository structure

```plaintext
Quarto-Typst-Kit/
├── README.md                          # Overview
├── .gitignore                         # Clean ignore rules
├── docs/
│   ├── guide.md                       # Complete workflow and guide
│   └── components.md                  # Reference for custom Typst components
└── templates/
    ├── basic-report/                  # Zero-dependency starter (Quarto CLI only)
    │   ├── report.qmd                 # Sample document (math, code, tables, columns, diagram)
    │   ├── typst-template.typ         # Configurable Typst layout and component library
    │   ├── typst-show.typ             # Connects Quarto YAML options to the Typst template
    │   └── assets/
    │       └── fit_logo.png           # Sample organization logo (optional)
    └── data-report-r/                 # Data report template (Quarto + R + ggplot2)
        ├── report.qmd                 # Benchmark report with auto-generated R charts
        ├── typst-template.typ         # Shared Typst template
        ├── typst-show.typ             # Shared YAML-to-Typst bridge
        ├── air.toml                   # R code formatting settings
        ├── R/
        │   ├── data.R                 # Sample benchmark dataset
        │   └── render.R               # Exports transparent ggplot2 SVGs into Typst panels
        └── assets/
            └── fit_logo.png           # Sample organization logo (optional)
```

---

## Quick start

### 0. Prerequisites

- **[Quarto CLI](https://quarto.org/docs/get-started/)** (v1.5+ recommended; Typst is already included).
- *(Optional)* Recommended fonts: **[Bitter](https://fonts.google.com/specimen/Bitter)** (headings) and **Arial**, **Inter**, or **Times New Roman** (body text). If these are not installed, the template falls back automatically to `DejaVu Serif`, `DejaVu Sans`, and `DejaVu Sans Mono`.
- *(Optional, only for `templates/data-report-r/`)* **[R](https://cran.r-project.org/)** with `ggplot2`, `tidyr`, and `latex2exp`:

  ```r
  install.packages(c("ggplot2", "tidyr", "latex2exp"))
  ```

### 1. Clone the repository

```bash
git clone https://github.com/LeatuyrBertyk/Quarto-Typst-Kit
cd Quarto-Typst-Kit
```

### 2. Render the basic starter template

```bash
cd templates/basic-report
quarto render report.qmd
```

This creates `report.pdf` (and keeps `report.typ` when `keep-typ: true` is set, so you can inspect the generated Typst code).

### 3. Live preview while editing

```bash
quarto preview report.qmd
```

Quarto watches your `.qmd` and `.typ` files and updates the PDF automatically every time you save.

### 4. Start a new document

Copy either starter folder into a new project folder and edit the YAML settings at the top of `report.qmd`:

```yaml
---
title: "Algorithm performance analysis"
subtitle: "Multi-pattern string matching benchmark"
author: "Your Name"
date: today
date-format: "MMMM, YYYY"
lang: en                    # Use "vi" for Vietnamese
logo: "assets/fit_logo.png" # Remove this line for a minimal header
paper: "a4"                 # "us-letter" or "a4"
fontsize: 11pt
mainfont: "Arial"           # e.g., "Times New Roman", "Inter", "Arial"
headingfont: "Bitter"
format:
  typst:
    keep-typ: true
    template-partials:
      - typst-template.typ
      - typst-show.typ
---
```

---

## Built-in Typst components

Every template includes ready-made Typst helpers you can use inside raw ` ```{=typst} ... ``` ` blocks (see [`docs/components.md`](docs/components.md) for full examples):

| Component | What it does |
| --- | --- |
| `#blueline()` | Full-width colored divider line. |
| `#source("...")` | Right-aligned italic source note or caption. |
| `#chart-title("...")` | Centered bold title for charts and figure groups. |
| `#panel(title: ..., source-text: ...)[...]` | Light-gray rounded box for charts, summaries, or highlights. |
| `#status-boxes(top-text: ..., bottom-text: ...)` | Stat card with a colored header and a large value below. |
| `#connected-boxes(text1: ..., text2: ...)` | Two badges joined side by side with a colored connector line. |
| `#split(w1, w2, ...)[...][...]` | Multi-column layout with automatic spacing—supports Markdown and LaTeX inside each column. |

---

## Documentation

- [Complete usage and customization guide](docs/guide.md): How the build pipeline works, all YAML options, writing math, drawing vector diagrams, R/Python chart workflows, and batch report generation.
- [Typst component reference](docs/components.md): Parameters, styling tips, and copy-paste examples for every custom component.

---

## Proven use cases

This template setup works well for many kinds of academic and technical documents:

- Lab and benchmark reports: Automated R/ggplot2 charts placed cleanly inside styled multi-panel boxes.
- Math and physics problem sets: Full LaTeX equations, piecewise formulas, derivations, and manual `{{< pagebreak >}}` page breaks.
- Programming and MATLAB guides: Syntax-highlighted code blocks paired with math formulas and explanations.
- Contest and contest solutions: Clean problem-by-problem formatting with custom Typst vector diagrams (such as decision trees).
- Essays and policy briefs: Structured multi-section reports with custom fonts, full Vietnamese support, and automatic page numbers.

---

## Inspiration

- Built with **[Quarto](https://quarto.org/)** and **[Typst](https://typst.app/)**.
- Visual style and Typst template layout inspired by the [Johns Hopkins International Vaccine Access Center (IVAC) state-level childhood immunization report template](https://github.com/claritydatastudio/state-immunization-reports).

---

## License

This project is licensed under the [MIT License](LICENSE).
