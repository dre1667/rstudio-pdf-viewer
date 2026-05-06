#' View a PDF file in RStudio's Viewer pane
#'
#' Opens the tabbed PDF.js viewer from package-local assets staged under
#' tempdir(). PDF.js owns rendering, text selection, find/search, thumbnails,
#' outline, zoom, and page navigation.
#'
#' @param path Path to the PDF file. If NULL (default), opens a file
#'   picker dialog. Relative paths are resolved against current working dir.
#' @param remember Whether to remember this path for view_last_pdf().
#' @param open Where to open the viewer. "viewer" opens RStudio's Viewer pane;
#'   "browser" opens the system browser for debugging.
#' @return Invisibly returns the staged HTML wrapper path.
#' @export
view_pdf <- function(path = NULL, remember = TRUE, open = c("viewer", "browser")) {
  open <- match.arg(open)

  if (is.null(path)) {
    if (!rstudioapi::isAvailable()) {
      stop("The PDF file picker requires RStudio.", call. = FALSE)
    }
    path <- rstudioapi::selectFile(
      caption = "Select PDF to view",
      filter = "PDF files (*.pdf)",
      existing = TRUE
    )
    if (is.null(path) || !length(path) || !nzchar(path[[1L]])) {
      message("[pdfviewer] No file selected.")
      return(invisible(NULL))
    }
  }

  if (identical(open, "viewer") && !rstudioapi::isAvailable()) {
    stop("RStudio's Viewer pane is only available inside RStudio.", call. = FALSE)
  }

  path <- normalizePath(path, mustWork = TRUE)
  if (!grepl("\\.pdf$", path, ignore.case = TRUE)) {
    stop("Not a PDF file: ", path, call. = FALSE)
  }
  if (isTRUE(remember)) {
    .pdfviewer_remember_pdf(path)
    .pdfviewer_remember_pdf_tabs(path, 1L)
  }

  staged <- .pdfviewer_stage_pdfjs_tabs(path, 1L)
  if (identical(open, "browser")) {
    utils::browseURL(staged$html_path)
  } else {
    rstudioapi::viewer(staged$html_path, height = "maximize")
  }

  message("[pdfviewer] Showing: ", basename(path), " at ", staged$html_path)
  invisible(staged$html_path)
}


#' Reopen the most recently viewed PDF
#'
#' Opens the last successful path passed to view_pdf(). If no recent PDF is
#' available, falls back to the file picker.
#'
#' @return Invisibly returns the staged HTML wrapper path.
#' @export
view_last_pdf <- function() {
  path <- .pdfviewer_read_last_pdf()
  if (is.null(path) || !file.exists(path)) {
    message("[pdfviewer] No recent PDF found. Opening picker.")
    return(view_pdf())
  }
  view_pdf(path)
}


#' View multiple PDF files in one RStudio Viewer pane
#'
#' Opens a lightweight tab shell around separate official PDF.js viewer
#' instances. Each tab keeps PDF.js responsible for rendering, search,
#' text selection, thumbnails, outline, zoom, and page navigation.
#'
#' @param paths Character vector of PDF file paths. If NULL or omitted, opens
#'   a file picker for the first PDF. Relative paths are resolved against
#'   current working dir.
#' @param active One-based index of the tab to show first.
#' @param remember Whether to remember the active path for view_last_pdf().
#' @param open Where to open the viewer. "viewer" opens RStudio's Viewer pane;
#'   "browser" opens the system browser for debugging.
#' @return Invisibly returns the staged HTML wrapper path.
#' @export
view_pdfs <- function(paths = NULL, active = 1L, remember = TRUE, open = c("viewer", "browser")) {
  open <- match.arg(open)
  if (is.null(paths) || !length(paths)) {
    if (!rstudioapi::isAvailable()) {
      stop("The PDF file picker requires RStudio.", call. = FALSE)
    }
    paths <- rstudioapi::selectFile(
      caption = "Select PDF to view",
      filter = "PDF files (*.pdf)",
      existing = TRUE
    )
    if (is.null(paths) || !length(paths) || !nzchar(paths[[1L]])) {
      message("[pdfviewer] No file selected.")
      return(invisible(NULL))
    }
  }
  if (identical(open, "viewer") && !rstudioapi::isAvailable()) {
    stop("RStudio's Viewer pane is only available inside RStudio.", call. = FALSE)
  }

  paths <- normalizePath(paths, mustWork = TRUE)
  bad <- !grepl("\\.pdf$", paths, ignore.case = TRUE)
  if (any(bad)) {
    stop("Not a PDF file: ", paths[[which(bad)[[1L]]]], call. = FALSE)
  }

  active <- suppressWarnings(as.integer(active))
  if (is.na(active) || active < 1L || active > length(paths)) {
    stop("active must be an index between 1 and ", length(paths), ".", call. = FALSE)
  }
  if (isTRUE(remember)) {
    .pdfviewer_remember_pdf(paths[[active]])
    .pdfviewer_remember_pdf_tabs(paths, active)
  }

  staged <- .pdfviewer_stage_pdfjs_tabs(paths, active)
  if (identical(open, "browser")) {
    utils::browseURL(staged$html_path)
  } else {
    rstudioapi::viewer(staged$html_path, height = "maximize")
  }

  message("[pdfviewer] Showing ", length(paths), " PDFs at ", staged$html_path)
  invisible(staged$html_path)
}


#' Launch the tabbed PDF viewer addin
#'
#' Zero-argument wrapper used by RStudio's Addins menu.
#'
#' @return Invisibly returns the staged HTML wrapper path.
#' @export
view_pdf_tabs_addin <- function() {
  view_pdfs(paths = NULL, open = "viewer")
}


#' Add a PDF tab to the current tabbed PDF viewer
#'
#' Opens a file picker, appends the selected PDF to the remembered tab set,
#' and reopens the tabbed Viewer pane with the new PDF active.
#'
#' @param path Path to the PDF file. If NULL (default), opens a file picker.
#' @param remember Whether to remember the updated tab set.
#' @param open Where to open the viewer. "viewer" opens RStudio's Viewer pane;
#'   "browser" opens the system browser for debugging.
#' @return Invisibly returns the staged HTML wrapper path.
#' @export
add_pdf_tab <- function(path = NULL, remember = TRUE, open = c("viewer", "browser")) {
  open <- match.arg(open)
  if (is.null(path)) {
    if (!rstudioapi::isAvailable()) {
      stop("The PDF file picker requires RStudio.", call. = FALSE)
    }
    path <- rstudioapi::selectFile(
      caption = "Add PDF tab",
      filter = "PDF files (*.pdf)",
      existing = TRUE
    )
    if (is.null(path) || !length(path) || !nzchar(path[[1L]])) {
      message("[pdfviewer] No file selected.")
      return(invisible(NULL))
    }
  }
  if (identical(open, "viewer") && !rstudioapi::isAvailable()) {
    stop("RStudio's Viewer pane is only available inside RStudio.", call. = FALSE)
  }

  path <- normalizePath(path, mustWork = TRUE)
  if (!grepl("\\.pdf$", path, ignore.case = TRUE)) {
    stop("Not a PDF file: ", path, call. = FALSE)
  }

  state <- .pdfviewer_read_pdf_tabs()
  paths <- if (is.null(state)) character() else state$paths
  paths <- paths[file.exists(paths)]
  if (!length(paths)) {
    last <- .pdfviewer_read_last_pdf()
    if (!is.null(last) && file.exists(last)) {
      paths <- last
    }
  }

  existing <- match(path, paths, nomatch = 0L)
  if (existing > 0L) {
    active <- existing
  } else {
    paths <- c(paths, path)
    active <- length(paths)
  }

  view_pdfs(paths, active = active, remember = remember, open = open)
}


.pdfviewer_stage_pdfjs_viewer <- function(path) {
  pdfjs_source <- .pdfviewer_pdfjs_source_dir()
  staging <- tempfile("pdfview_")
  if (!dir.create(staging, recursive = TRUE, showWarnings = FALSE)) {
    stop("Could not create PDF viewer staging directory: ", staging, call. = FALSE)
  }

  pdf_name <- basename(path)
  pdf_path <- file.path(staging, pdf_name)
  copied_pdf <- file.copy(path, pdf_path, overwrite = TRUE)
  if (!isTRUE(copied_pdf) || !file.exists(pdf_path)) {
    stop("Could not stage PDF file: ", path, call. = FALSE)
  }

  copied_pdfjs <- file.copy(pdfjs_source, staging, recursive = TRUE, copy.date = TRUE)
  viewer_path <- file.path(staging, "pdfjs", "web", "viewer.html")
  if (!isTRUE(copied_pdfjs) || !file.exists(viewer_path)) {
    stop("Could not stage bundled PDF.js assets.", call. = FALSE)
  }

  pdf_relative_path <- file.path("..", "..", pdf_name)
  pdf_url <- utils::URLencode(pdf_relative_path, reserved = TRUE, repeated = TRUE)
  viewer_url <- paste0("pdfjs/web/viewer.html?file=", pdf_url, "#zoom=page-width")

  html_path <- file.path(staging, "viewer.html")
  writeLines(
    .pdfviewer_pdfjs_redirect_html(viewer_url, pdf_name),
    html_path,
    useBytes = TRUE
  )

  list(
    html_path = html_path,
    viewer_path = viewer_path,
    viewer_url = viewer_url,
    pdf_path = pdf_path,
    staging = staging
  )
}


.pdfviewer_pdfjs_source_dir <- function() {
  pdfjs <- system.file("pdfjs", package = "pdfviewer")
  viewer <- file.path(pdfjs, "web", "viewer.html")
  if (!nzchar(pdfjs) || !file.exists(viewer)) {
    stop(
      "Bundled PDF.js assets were not found. Reinstall the pdfviewer package.",
      call. = FALSE
    )
  }
  pdfjs
}


.pdfviewer_pdfjs_redirect_html <- function(viewer_url, title) {
  viewer_url_json <- jsonlite::toJSON(viewer_url, auto_unbox = TRUE)
  title <- .pdfviewer_html_escape(title)
  paste0(
    "<!DOCTYPE html>\n",
    "<html>\n",
    "<head>\n",
    "<meta charset=\"utf-8\">\n",
    "<meta name=\"viewport\" content=\"width=device-width,initial-scale=1\">\n",
    "<title>", title, "</title>\n",
    "<style>\n",
    "html,body{height:100%;margin:0;background:#2b2b2b;color:#f8fafc;",
    "font-family:-apple-system,BlinkMacSystemFont,\"Segoe UI\",sans-serif}\n",
    "body{display:grid;place-items:center}.fallback{max-width:34rem;padding:1rem}",
    "a{color:#93c5fd}\n",
    "</style>\n",
    "</head>\n",
    "<body>\n",
    "<div class=\"fallback\">Opening PDF.js viewer. ",
    "<a href=\"", .pdfviewer_html_escape(viewer_url), "\">Open PDF</a></div>\n",
    "<script>\n",
    "window.location.replace(", viewer_url_json, ");\n",
    "</script>\n",
    "</body>\n",
    "</html>"
  )
}


.pdfviewer_stage_pdfjs_tabs <- function(paths, active) {
  pdfjs_source <- .pdfviewer_pdfjs_source_dir()
  staging <- tempfile("pdfview_tabs_")
  pdf_dir <- file.path(staging, "pdfs")
  if (!dir.create(pdf_dir, recursive = TRUE, showWarnings = FALSE)) {
    stop("Could not create PDF viewer staging directory: ", staging, call. = FALSE)
  }

  copied_pdfjs <- file.copy(pdfjs_source, staging, recursive = TRUE, copy.date = TRUE)
  viewer_path <- file.path(staging, "pdfjs", "web", "viewer.html")
  if (!isTRUE(copied_pdfjs) || !file.exists(viewer_path)) {
    stop("Could not stage bundled PDF.js assets.", call. = FALSE)
  }

  tabs <- lapply(seq_along(paths), function(index) {
    staged_name <- sprintf("pdf-%03d.pdf", index)
    staged_path <- file.path(pdf_dir, staged_name)
    copied <- file.copy(paths[[index]], staged_path, overwrite = TRUE)
    if (!isTRUE(copied) || !file.exists(staged_path)) {
      stop("Could not stage PDF file: ", paths[[index]], call. = FALSE)
    }

    pdf_relative_path <- file.path("..", "..", "pdfs", staged_name)
    pdf_url <- utils::URLencode(pdf_relative_path, reserved = TRUE, repeated = TRUE)
    list(
      id = paste0("pdf-", index),
      title = basename(paths[[index]]),
      source_path = paths[[index]],
      staged_path = staged_path,
      url = paste0("pdfjs/web/viewer.html?file=", pdf_url, "#zoom=page-width")
    )
  })

  html_path <- file.path(staging, "viewer.html")
  writeLines(
    .pdfviewer_pdfjs_tabs_html(tabs, active),
    html_path,
    useBytes = TRUE
  )

  list(
    html_path = html_path,
    viewer_path = viewer_path,
    tabs = tabs,
    active = active,
    staging = staging
  )
}


.pdfviewer_pdfjs_tabs_html <- function(tabs, active) {
  tab_json <- jsonlite::toJSON(tabs, auto_unbox = TRUE)
  active_json <- jsonlite::toJSON(active, auto_unbox = TRUE)
  title <- if (length(tabs) == 1L) tabs[[1L]]$title else paste0(length(tabs), " PDFs")

  paste0(
    "<!DOCTYPE html>\n",
    "<html>\n",
    "<head>\n",
    "<meta charset=\"utf-8\">\n",
    "<meta name=\"viewport\" content=\"width=device-width,initial-scale=1\">\n",
    "<title>", .pdfviewer_html_escape(title), "</title>\n",
    "<style>\n",
    ":root{color-scheme:light dark;--bar:#111827;--tab:#293241;",
    "--tab-active:#f8fafc;--line:#475569;--text:#dbeafe}\n",
    "html,body{height:100%;margin:0;overflow:hidden;",
    "font-family:-apple-system,BlinkMacSystemFont,\"Segoe UI\",sans-serif;",
    "background:#111827;color:#111827}\n",
    "button{font:inherit}\n",
    "#app{height:100vh;display:grid;grid-template-rows:42px minmax(0,1fr)}\n",
    "#topbar{min-width:0;display:grid;grid-template-columns:minmax(0,1fr) auto;",
    "align-items:center;gap:8px;box-sizing:border-box;background:var(--bar);",
    "border-bottom:1px solid #020617;padding-right:8px}\n",
    "#tabs{min-width:0;display:flex;align-items:center;gap:4px;",
    "box-sizing:border-box;padding:5px 8px;overflow-x:auto;overflow-y:hidden}\n",
    "#actions{display:flex;align-items:center;gap:6px}\n",
    "#addPdfButton{height:31px;box-sizing:border-box;border:1px solid var(--line);",
    "border-radius:7px;background:#1f2937;color:#e5e7eb;padding:0 12px;",
    "font-size:12px;font-weight:700;cursor:pointer;white-space:nowrap}\n",
    "#addPdfButton:hover{background:#334155;border-color:#64748b}\n",
    "#addPdfInput{display:none}\n",
    ".tab{height:31px;min-width:8rem;max-width:17rem;display:grid;",
    "grid-template-columns:minmax(0,1fr) 24px;align-items:center;gap:5px;",
    "box-sizing:border-box;padding:0 4px 0 10px;border:1px solid var(--line);",
    "border-radius:7px;background:var(--tab);color:var(--text);cursor:pointer}\n",
    ".tab:hover{background:#334155}.tab.active{background:var(--tab-active);",
    "border-color:#cbd5e1;color:#0f172a}.tab-title{min-width:0;overflow:hidden;",
    "text-overflow:ellipsis;white-space:nowrap;font-size:12px;font-weight:650;",
    "text-align:left}.tab-close{width:22px;height:22px;border:0;border-radius:5px;",
    "background:transparent;color:inherit;line-height:1;cursor:pointer}\n",
    ".tab-close:hover{background:rgba(148,163,184,.25)}\n",
    "#frames{min-height:0;position:relative;background:#2b2b2b}\n",
    ".pdf-frame{position:absolute;inset:0;width:100%;height:100%;border:0;",
    "background:#2b2b2b}.pdf-frame.hidden{display:none}\n",
    "#empty{height:100%;display:none;place-items:center;color:#cbd5e1;font-size:13px}\n",
    "#empty.visible{display:grid}\n",
    "</style>\n",
    "</head>\n",
    "<body>\n",
    "<div id=\"app\">\n",
    "<div id=\"topbar\">\n",
    "<div id=\"tabs\" role=\"tablist\" aria-label=\"PDF tabs\"></div>\n",
    "<div id=\"actions\"><button id=\"addPdfButton\" type=\"button\" title=\"Add PDF tabs\">Add PDF</button>",
    "<input id=\"addPdfInput\" type=\"file\" accept=\"application/pdf,.pdf\" multiple></div>\n",
    "</div>\n",
    "<div id=\"frames\"><div id=\"empty\">No PDFs open.</div></div>\n",
    "</div>\n",
    "<script>\n",
    "const tabs = ", tab_json, ";\n",
    "let activeId = tabs[Math.max(0, Math.min(tabs.length - 1, ", active_json, " - 1))]?.id || null;\n",
    "const mounted = new Map();\n",
    "const tabbar = document.getElementById('tabs');\n",
    "const frames = document.getElementById('frames');\n",
    "const empty = document.getElementById('empty');\n",
    "const addPdfButton = document.getElementById('addPdfButton');\n",
    "const addPdfInput = document.getElementById('addPdfInput');\n",
    "let nextTabNumber = tabs.length + 1;\n",
    "function escapeText(value){return String(value == null ? '' : value)}\n",
    "function viewerUrlForBlob(file){\n",
    "  const objectUrl = URL.createObjectURL(file);\n",
    "  return {\n",
    "    objectUrl,\n",
    "    url: 'pdfjs/web/viewer.html?file=' + encodeURIComponent(objectUrl + '#' + file.name) + '#zoom=page-width'\n",
    "  };\n",
    "}\n",
    "function activeFrame(){return activeId ? mounted.get(activeId) : null}\n",
    "function focusActiveFrame(){\n",
    "  const frame = activeFrame();\n",
    "  if (!frame) return;\n",
    "  try { frame.contentWindow.focus(); } catch(e) {}\n",
    "}\n",
    "function focusFindInActiveFrame(){\n",
    "  const frame = activeFrame();\n",
    "  if (!frame) return;\n",
    "  try {\n",
    "    const doc = frame.contentDocument;\n",
    "    const findbar = doc.getElementById('findbar');\n",
    "    if (findbar?.classList.contains('hidden')) doc.getElementById('viewFindButton')?.click();\n",
    "    const input = doc.getElementById('findInput');\n",
    "    input?.focus();\n",
    "    input?.select();\n",
    "  } catch(e) { focusActiveFrame(); }\n",
    "}\n",
    "function mount(tab){\n",
    "  if (mounted.has(tab.id)) return mounted.get(tab.id);\n",
    "  const frame = document.createElement('iframe');\n",
    "  frame.className = 'pdf-frame hidden';\n",
    "  frame.title = tab.title;\n",
    "  frame.src = tab.url;\n",
    "  frame.addEventListener('load', () => { if (tab.id === activeId) focusActiveFrame(); });\n",
    "  frames.appendChild(frame);\n",
    "  mounted.set(tab.id, frame);\n",
    "  return frame;\n",
    "}\n",
    "function activate(id){\n",
    "  if (!tabs.some(tab => tab.id === id)) return;\n",
    "  activeId = id;\n",
    "  const tab = tabs.find(item => item.id === id);\n",
    "  mount(tab);\n",
    "  for (const [frameId, frame] of mounted) frame.classList.toggle('hidden', frameId !== id);\n",
    "  for (const button of tabbar.querySelectorAll('.tab')) {\n",
    "    const active = button.dataset.id === id;\n",
    "    button.classList.toggle('active', active);\n",
    "    button.setAttribute('aria-selected', String(active));\n",
    "  }\n",
    "  empty.classList.toggle('visible', tabs.length === 0);\n",
    "  setTimeout(focusActiveFrame, 60);\n",
    "}\n",
    "function closeTab(id){\n",
    "  const index = tabs.findIndex(tab => tab.id === id);\n",
    "  if (index < 0) return;\n",
    "  const closing = tabs[index];\n",
    "  tabs.splice(index, 1);\n",
    "  mounted.get(id)?.remove();\n",
    "  mounted.delete(id);\n",
    "  if (closing?.objectUrl) URL.revokeObjectURL(closing.objectUrl);\n",
    "  if (activeId === id) activeId = tabs[Math.min(index, tabs.length - 1)]?.id || null;\n",
    "  renderTabs();\n",
    "  if (activeId) activate(activeId); else empty.classList.add('visible');\n",
    "}\n",
    "function addFiles(fileList){\n",
    "  const files = [...fileList].filter(file => file.type === 'application/pdf' || /\\.pdf$/i.test(file.name));\n",
    "  if (!files.length) return;\n",
    "  let lastId = null;\n",
    "  for (const file of files) {\n",
    "    const viewer = viewerUrlForBlob(file);\n",
    "    const id = 'added-' + nextTabNumber++;\n",
    "    tabs.push({\n",
    "      id,\n",
    "      title: file.name,\n",
    "      source_path: file.name,\n",
    "      objectUrl: viewer.objectUrl,\n",
    "      url: viewer.url\n",
    "    });\n",
    "    lastId = id;\n",
    "  }\n",
    "  renderTabs();\n",
    "  if (lastId) activate(lastId);\n",
    "}\n",
    "function renderTabs(){\n",
    "  tabbar.replaceChildren();\n",
    "  tabs.forEach(tab => {\n",
    "    const button = document.createElement('button');\n",
    "    button.className = 'tab';\n",
    "    button.type = 'button';\n",
    "    button.dataset.id = tab.id;\n",
    "    button.role = 'tab';\n",
    "    button.title = tab.source_path || tab.title;\n",
    "    const label = document.createElement('span');\n",
    "    label.className = 'tab-title';\n",
    "    label.textContent = escapeText(tab.title);\n",
    "    const close = document.createElement('button');\n",
    "    close.className = 'tab-close';\n",
    "    close.type = 'button';\n",
    "    close.title = 'Close tab';\n",
    "    close.setAttribute('aria-label', 'Close ' + tab.title);\n",
    "    close.textContent = 'x';\n",
    "    close.addEventListener('click', event => { event.stopPropagation(); closeTab(tab.id); });\n",
    "    button.append(label, close);\n",
    "    button.addEventListener('click', () => activate(tab.id));\n",
    "    tabbar.appendChild(button);\n",
    "  });\n",
    "}\n",
    "document.addEventListener('keydown', event => {\n",
    "  if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === 'f') {\n",
    "    event.preventDefault();\n",
    "    focusFindInActiveFrame();\n",
    "  }\n",
    "});\n",
    "addPdfButton.addEventListener('click', () => addPdfInput.click());\n",
    "addPdfInput.addEventListener('change', () => {\n",
    "  addFiles(addPdfInput.files || []);\n",
    "  addPdfInput.value = '';\n",
    "});\n",
    "renderTabs();\n",
    "if (activeId) activate(activeId); else empty.classList.add('visible');\n",
    "</script>\n",
    "</body>\n",
    "</html>"
  )
}


.pdfviewer_html_escape <- function(x) {
  x <- enc2utf8(as.character(x))
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  x <- gsub('"', "&quot;", x, fixed = TRUE)
  x
}


.pdfviewer_pdf_state_dir <- function() {
  state_dir <- file.path(tools::R_user_dir("pdfviewer", which = "config"), "pdf-viewer")
  if (!dir.exists(state_dir)) {
    dir.create(state_dir, recursive = TRUE, showWarnings = FALSE)
  }
  state_dir
}


.pdfviewer_pdf_state_file <- function() {
  file.path(.pdfviewer_pdf_state_dir(), "last-pdf")
}


.pdfviewer_pdf_tabs_state_file <- function() {
  file.path(.pdfviewer_pdf_state_dir(), "tabs.json")
}


.pdfviewer_remember_pdf <- function(path) {
  tryCatch(
    writeLines(path, .pdfviewer_pdf_state_file(), useBytes = TRUE),
    error = function(e) NULL
  )
  invisible(path)
}


.pdfviewer_remember_pdf_tabs <- function(paths, active) {
  paths <- normalizePath(paths, mustWork = FALSE)
  active <- suppressWarnings(as.integer(active))
  if (is.na(active) || active < 1L || active > length(paths)) {
    active <- 1L
  }
  state <- list(paths = unname(paths), active = active)
  tryCatch(
    writeLines(
      jsonlite::toJSON(state, auto_unbox = TRUE, pretty = TRUE),
      .pdfviewer_pdf_tabs_state_file(),
      useBytes = TRUE
    ),
    error = function(e) NULL
  )
  invisible(state)
}


.pdfviewer_read_pdf_tabs <- function() {
  state_file <- .pdfviewer_pdf_tabs_state_file()
  if (!file.exists(state_file)) {
    return(NULL)
  }
  state <- tryCatch(
    jsonlite::fromJSON(state_file, simplifyVector = TRUE),
    error = function(e) NULL
  )
  if (is.null(state) || is.null(state$paths) || !length(state$paths)) {
    return(NULL)
  }
  paths <- unname(as.character(state$paths))
  paths <- paths[nzchar(paths)]
  if (!length(paths)) {
    return(NULL)
  }
  active <- suppressWarnings(as.integer(state$active))
  if (is.na(active) || active < 1L || active > length(paths)) {
    active <- 1L
  }
  list(paths = paths, active = active)
}


.pdfviewer_read_last_pdf <- function() {
  state_file <- .pdfviewer_pdf_state_file()
  if (!file.exists(state_file)) {
    return(NULL)
  }
  path <- readLines(state_file, n = 1, warn = FALSE)
  if (!length(path) || !nzchar(path)) {
    return(NULL)
  }
  path
}
