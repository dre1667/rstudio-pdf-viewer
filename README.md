# pdfviewer

Tabbed, searchable PDF reading inside RStudio.

`pdfviewer` gives RStudio a real PDF workflow: open a PDF in the Viewer pane, add more PDFs as tabs, search with PDF.js, use thumbnails and outlines, copy text, and stay inside the IDE.

It is built around Mozilla's official PDF.js viewer, not a custom canvas renderer. That matters: PDF.js owns text selection, search highlighting, thumbnails, outlines, zoom, page navigation, and rendering fidelity.

## Why

RStudio can show PDFs, but the built-in Viewer experience is cramped and hard to control when you are reading papers, protocols, supplemental appendices, or generated reports next to your R code.

This package adds a small R wrapper around the full PDF.js viewer:

- Official PDF.js rendering and text layer
- Clean text selection and copy
- Full-document scrolling
- Search with match navigation
- Thumbnails sidebar
- Outline/table of contents when the PDF provides one
- Zoom, fit-width, and page navigation
- Multiple PDF tabs in one RStudio Viewer pane
- RStudio Addins menu commands for opening and adding PDFs
- No Shiny server, no CDN, no internet required at runtime

## Install

```r
install.packages("remotes")
remotes::install_github("dre1667/rstudio-pdf-viewer")
```

Restart RStudio after installing so the Addins menu refreshes.

Then:

```r
library(pdfviewer)
```

## Quick Start

Open one PDF:

```r
pdfviewer::view_pdf("~/papers/MATTERHORN_Trial.pdf")
```

Open several PDFs as tabs:

```r
pdfviewer::view_pdfs(c(
  "~/papers/MATTERHORN_Trial.pdf",
  "~/papers/supplement.pdf"
))
```

Add another PDF tab later:

```r
pdfviewer::add_pdf_tab("~/papers/appendix.pdf")
```

Open the last PDF you viewed:

```r
pdfviewer::view_last_pdf()
```

## RStudio Addins

After install and RStudio restart, use:

| Addin | What it does |
| --- | --- |
| **View PDF** | Pick one PDF and open it in the tabbed Viewer pane |
| **View PDF Tabs** | Launch the tabbed viewer from a picker |
| **Add PDF Tab** | Pick another PDF and reopen the tabbed viewer with it added |
| **View Last PDF** | Reopen your most recent PDF |

The viewer itself also has an **Add PDF** button in the top tab bar. Use either the in-viewer button or the **Add PDF Tab** addin.

## How It Works

`pdfviewer` stages a temporary local viewer bundle:

1. Copies the selected PDF files into a `tempdir()` subtree
2. Copies bundled PDF.js assets into the same subtree
3. Writes a tiny tab shell HTML file
4. Opens that shell with `rstudioapi::viewer()`

Each PDF tab is an iframe running the official `pdfjs/web/viewer.html` app. The outer shell only handles tabs and file adding. It does not touch PDF.js text-layer, search-controller, rendering, or annotation internals.

That design is why text selection and search behave like PDF.js instead of like a brittle hand-rolled PDF viewer.

## Browser Debug Mode

For debugging outside the RStudio Viewer pane:

```r
pdfviewer::view_pdf("~/papers/MATTERHORN_Trial.pdf", open = "browser")
pdfviewer::view_pdfs(c("~/papers/a.pdf", "~/papers/b.pdf"), open = "browser")
```

## Notes and Limits

- This is a reader, not a persistent annotation editor.
- Added tabs selected from the in-viewer **Add PDF** button are browser-local for that viewer session.
- Added tabs selected from the RStudio **Add PDF Tab** addin are remembered by R and can be reopened.
- RStudio may cache addin metadata. Restart RStudio after installing or updating.
- The package vendors Mozilla PDF.js so it works offline and does not depend on a CDN.

## Development

Install from a local checkout:

```r
install.packages(".", repos = NULL, type = "source")
```

Basic smoke test:

```r
pdf <- "~/papers/MATTERHORN_Trial.pdf"
pdfviewer::view_pdf(pdf)
pdfviewer::add_pdf_tab("~/papers/supplement.pdf")
```

Run package checks:

```sh
R CMD check --no-manual .
```

## Credits

PDF rendering is powered by [Mozilla PDF.js](https://mozilla.github.io/pdf.js/), vendored from the official generic viewer distribution.

`pdfviewer` is intentionally thin: R handles staging and RStudio integration; PDF.js handles the hard PDF work.
