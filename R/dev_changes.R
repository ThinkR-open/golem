# Which files matter while an app runs in development, and how. Shared by
# every way of reloading a dev app, so they all react to the same changes:
# - "reload": absorbed by reloading the package (pkgload::load_all())
# - "restart": needs a fresh R process (new dependencies, compiled code,
#   startup files)
# - "ignore": anything else (tests/, dev/, docs/, renv/, vignettes/, ...)
dev_change_rules <- list(
	reload = c(
		"^R/.+\\.[Rr]$",
		"^inst/"
	),
	restart = c(
		"^DESCRIPTION$",
		"^NAMESPACE$",
		"^src/",
		"^\\.Renviron$",
		"^\\.Rprofile$"
	)
)

# Classifies changed files, given as absolute paths (as file watchers report
# them) or relative to the golem root.
dev_change_kind <- function(
	paths,
	golem_wd = get_golem_wd()
) {
	rel <- dev_change_relative(
		paths,
		golem_wd
	)
	kind <- rep(
		"ignore",
		length(rel)
	)
	for (k in c("reload", "restart")) {
		hit <- grepl(
			paste(dev_change_rules[[k]], collapse = "|"),
			rel
		)
		kind[hit] <- k
	}
	# editor swap and backup files, e.g. .app.css.swp or app_ui.R~
	kind[grepl("(^|/)\\.[^/]*$|~$", rel) & kind != "restart"] <- "ignore"
	kind
}

# A shiny.autoreload.pattern for the files shiny can reload by itself, anchored
# at the golem root so that a parent folder named R/ or inst/ cannot match.
dev_reload_pattern <- function(golem_wd = get_golem_wd()) {
	root <- gsub(
		"([][{}()+*^$|\\\\?.])",
		"\\\\\\1",
		normalizePath(golem_wd, winslash = "/", mustWork = FALSE)
	)
	root <- gsub(
		"/",
		"[/\\\\]",
		root,
		fixed = TRUE
	)
	# the rules use "/" only as a separator, so it can be widened for Windows
	rules <- gsub(
		"/",
		"[/\\\\]",
		sub("^\\^", "", dev_change_rules$reload),
		fixed = TRUE
	)
	paste0(
		"^",
		root,
		"[/\\\\](",
		paste(rules, collapse = "|"),
		")"
	)
}

dev_change_relative <- function(
	paths,
	golem_wd
) {
	root <- normalizePath(golem_wd, winslash = "/", mustWork = FALSE)
	paths <- gsub(
		"\\",
		"/",
		paths,
		fixed = TRUE
	)
	inside <- startsWith(
		paths,
		paste0(root, "/")
	)
	paths[inside] <- substring(
		paths[inside],
		nchar(root) + 2
	)
	paths
}
