test_that("detach_all_attached works", {
	testthat::with_mocked_bindings(
		.package = "base",
		detach = function(
			...
		) {
			return(TRUE)
		},
		{
			res <- detach_all_attached()
		}
	)
	expect_true(
		res
	)
})

test_that("check_name_consistency works", {
	run_quietly_in_a_dummy_golem({
		res <- check_name_consistency(".")
		expect_true(
			res
		)
		silent_desc <- desc::desc_set(
			"Package",
			"pif",
			file = "DESCRIPTION"
		)
		expect_error(
			check_name_consistency(
				"."
			)
		)
	})
	run_quietly_in_a_dummy_golem({
		res <- check_name_consistency(
			"."
		)
		expect_true(
			res
		)
		write(
			"app_sys_2 <- function(...){system.file(..., package = 'blabla')}",
			"R/app_config.R",
			append = TRUE
		)
		expect_error(
			check_name_consistency(
				"."
			)
		)
	})
})

test_that("check_name_consistency skips empty arguments", {
	run_quietly_in_a_dummy_golem({
		write(
			"first_col <- function(df) df[, 1]",
			"R/app_config.R",
			append = TRUE
		)
		expect_true(
			check_name_consistency(
				"."
			)
		)
		# The code following an empty argument is still checked
		write(
			"app_sys_2 <- function(x) x[, system.file(package = 'blabla')]",
			"R/app_config.R",
			append = TRUE
		)
		expect_error(
			check_name_consistency(
				"."
			),
			"Package name does not match"
		)
	})
})

test_that("check_name_consistency restores the working directory on error", {
	dummy_golem <- create_dummy_golem()
	on.exit(
		unlink(
			dummy_golem,
			TRUE,
			TRUE
		),
		add = TRUE
	)
	write(
		"not valid R code (",
		file.path(
			dummy_golem,
			"R",
			"app_config.R"
		),
		append = TRUE
	)
	withr::with_dir(
		tempdir(),
		{
			current_dir <- getwd()
			expect_error(
				check_name_consistency(
					dummy_golem
				)
			)
			expect_equal(
				getwd(),
				current_dir
			)
		}
	)
})

test_that("test document_and_reload", {
	res <- perform_inside_a_new_golem(function() {
		file.create(
			"R/sum.R"
		)
		cat(
			"#' @export
    sum_golem <- function(a,b){a + b}",
			file = "R/sum.R"
		)
		golem::document_and_reload()
		sum_golem(
			1,
			2
		)
	})
	testthat::expect_equal(
		res,
		3
	)
	testthat::with_mocked_bindings(
		roxygen2_roxygenise = function(
			...
		) {
			return(
				TRUE
			)
		},
		pkgload_load_all = function(
			...
		) {
			return(
				TRUE
			)
		},
		{
			run_quietly_in_a_dummy_golem({
				expect_null(
					document_and_reload(
						"."
					)
				)
			})
		}
	)
})
