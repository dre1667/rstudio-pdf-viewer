\name{view_pdf}
\alias{view_pdf}
\alias{view_pdfs}
\alias{add_pdf_tab}
\alias{view_last_pdf}
\alias{view_pdf_tabs_addin}
\title{Open PDFs in RStudio with a tabbed PDF.js viewer}
\description{
Open one or more PDF files in RStudio's Viewer pane using the bundled Mozilla
PDF.js viewer. The package adds a lightweight tab shell around official PDF.js
instances so PDF.js remains responsible for rendering, search, text selection,
thumbnails, outlines, zoom, and page navigation.
}
\usage{
view_pdf(path = NULL, remember = TRUE, open = c("viewer", "browser"))

view_pdfs(paths = NULL, active = 1L, remember = TRUE,
  open = c("viewer", "browser"))

add_pdf_tab(path = NULL, remember = TRUE, open = c("viewer", "browser"))

view_last_pdf()

view_pdf_tabs_addin()
}
\arguments{
\item{path}{Path to a PDF file. If \code{NULL}, opens an RStudio file picker.}
\item{remember}{Whether to remember the PDF path or tab set for later commands.}
\item{open}{Where to open the viewer. \code{"viewer"} opens RStudio's Viewer
pane; \code{"browser"} opens the system browser for debugging.}
\item{paths}{Character vector of PDF paths. If \code{NULL}, opens an RStudio
file picker for the first PDF.}
\item{active}{One-based index of the tab to show first.}
}
\details{
\code{view_pdf()} opens a single PDF in the tabbed viewer.
\code{view_pdfs()} opens multiple PDFs as tabs.
\code{add_pdf_tab()} appends a PDF to the remembered tab set and reopens the
Viewer pane with the new tab active.
\code{view_last_pdf()} reopens the most recently viewed PDF.
\code{view_pdf_tabs_addin()} is a zero-argument wrapper for RStudio's Addins
menu.
}
\value{
Invisibly returns the staged HTML wrapper path, or \code{NULL} if the user
cancels a file picker.
}
\examples{
\dontrun{
pdfviewer::view_pdf("~/papers/article.pdf")

pdfviewer::view_pdfs(c(
  "~/papers/article.pdf",
  "~/papers/supplement.pdf"
))

pdfviewer::add_pdf_tab("~/papers/appendix.pdf")
}
}
