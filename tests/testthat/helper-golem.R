# Throwaway golem projects for tests
perform_inside_a_new_golem <- function(fun) {
	im_testing_from <- where_am_i_testing_from()

	a_callr_session <- callr::r_session$new()

	if (
		im_testing_from %in%
			c(
				"covr::package_coverage",
				"rcmdcheck::rcmdcheck"
			)
	) {
		load_function <- function() {
			library(
				Sys.getenv(
					"TESTTHAT_PKG"
				),
				character.only = TRUE
			)
		}
	} else {
		load_function <- pkgload::load_all
	}

	res <- a_callr_session$run(
		function(
			f
		) {
			f()
		},
		args = list(
			f = load_function
		)
	)

	pkg_path <- a_callr_session$run(
		function() {
			## fake package
			pkg_reload <- file.path(
				tempdir(),
				paste0(
					sample(
						letters,
						10,
						TRUE
					),
					collapse = ""
				)
			)
			if (
				!dir.exists(
					pkg_reload
				)
			) {
				create_golem(
					pkg_reload,
					open = FALSE
				)
			}
			setwd(
				pkg_reload
			)
			return(
				pkg_reload
			)
		}
	)

	res <- a_callr_session$run(
		fun
	)

	a_callr_session$finalize()

	return(
		res
	)
}

create_dummy_golem <- function() {
	path_to_golem <- file.path(
		tempdir(),
		"dummygolem"
	)
	if (
		dir.exists(
			path_to_golem
		)
	) {
		unlink(
			path_to_golem,
			recursive = TRUE,
			force = TRUE
		)
	}
	withr::with_options(
		c(
			"usethis.quiet" = TRUE
		),
		{
			create_golem(
				path_to_golem,
				open = FALSE,
				package_name = "shinyexample"
			)
		}
	)

	dir.create(
		file.path(
			path_to_golem,
			"tests/testthat"
		),
		recursive = TRUE
	)
	file.create(
		file.path(
			path_to_golem,
			"tests/testthat.R"
		)
	)
	write(
		"# This file is part of the standard setup for testthat.
# It is recommended that you do not modify it.
#
# Where should you do additional test configuration?
# Learn more about the roles of various files in:
# * https://r-pkgs.org/testing-design.html#sec-tests-files-overview
# * https://testthat.r-lib.org/articles/special-files.html

library(testthat)
library(shinyexample)

test_check(\"shinyexample\")",
		file.path(
			path_to_golem,
			"tests/testthat.R"
		)
	)

	dir.create(
		file.path(
			path_to_golem,
			"vignettes"
		)
	)
	file.create(
		file.path(
			path_to_golem,
			"vignettes/myvignette.Rmd"
		)
	)
	write(
		"library(shinyexample)",
		file.path(
			path_to_golem,
			"vignettes/myvignette.Rmd"
		)
	)
	return(
		path_to_golem
	)
}

run_quietly_in_a_dummy_golem <- function(expr) {
	on.exit(
		{
			unlink(
				dummy_golem,
				TRUE,
				TRUE
			)
		},
		add = TRUE
	)
	dummy_golem <- create_dummy_golem()
	withr::with_options(
		c(
			"usethis.quiet" = TRUE
		),
		{
			withr::with_dir(
				dummy_golem,
				expr
			)
		}
	)
}

remove_file <- function(path) {
	if (
		file.exists(
			path
		)
	) {
		unlink(
			path,
			force = TRUE
		)
	}
}
