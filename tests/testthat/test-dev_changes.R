test_that("dev_change_kind() sorts files into reload, restart and ignore", {
	root <- withr::local_tempdir()
	files <- c(
		"R/app_ui.R" = "reload",
		"R/mod_main.r" = "reload",
		"inst/app/www/custom.css" = "reload",
		"inst/golem-config.yml" = "reload",
		"DESCRIPTION" = "restart",
		"NAMESPACE" = "restart",
		"src/fast.cpp" = "restart",
		".Renviron" = "restart",
		".Rprofile" = "restart",
		"tests/testthat/test-app.R" = "ignore",
		"dev/02_dev.R" = "ignore",
		"renv/library/pkg/R/pkg.R" = "ignore",
		"vignettes/intro.Rmd" = "ignore",
		"inst/app/www/.custom.css.swp" = "ignore",
		"R/app_ui.R~" = "ignore"
	)
	expect_equal(
		dev_change_kind(file.path(root, names(files)), root),
		unname(files)
	)
	expect_equal(
		dev_change_kind(names(files), root),
		unname(files)
	)
})

test_that("dev_change_kind() handles Windows separators", {
	expect_equal(
		dev_change_kind(
			c("C:\\app\\R\\app_ui.R", "C:\\app\\tests\\test-a.R"),
			"C:/app"
		),
		c("reload", "ignore")
	)
})

test_that("dev_reload_pattern() only matches reloadable files under the root", {
	# a parent folder named R and regex characters in the path must not matter
	root <- file.path(withr::local_tempdir(), "R", "my.app (dev)")
	dir.create(root, recursive = TRUE)
	pattern <- dev_reload_pattern(root)
	root <- normalizePath(root, winslash = "/")

	matched <- c("R/app_ui.R", "inst/app/www/custom.css")
	ignored <- c("DESCRIPTION", "tests/testthat/test-app.R", "dev/run_dev.R")
	expect_match(file.path(root, matched), pattern, ignore.case = TRUE)
	expect_no_match(file.path(root, ignored), pattern, ignore.case = TRUE)
	expect_match(
		gsub("/", "\\", file.path(root, "R", "app_ui.R"), fixed = TRUE),
		pattern,
		ignore.case = TRUE
	)
	expect_no_match("/elsewhere/R/app_ui.R", pattern, ignore.case = TRUE)
})
