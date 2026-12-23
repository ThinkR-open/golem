test_that("add_rstudio_files", {
	for (fun in list(
		add_positconnect_file,
		add_shinyappsio_file,
		add_shinyserver_file
	)) {
		run_quietly_in_a_dummy_golem({
			fun(
				open = FALSE
			)
			expect_exists(
				"app.R"
			)
			expect_true(
				grepl(
					"run_app",
					paste(
						readLines(
							"app.R"
						),
						collapse = " "
					)
				)
			)
		})
	}
})

test_that("app.R calls run_app() without namespacing the golem itself", {
	for (fun in list(
		add_positconnect_file,
		add_shinyappsio_file,
		add_shinyserver_file
	)) {
		run_quietly_in_a_dummy_golem({
			fun(
				open = FALSE
			)
			app_r <- readLines(
				"app.R"
			)
			expect_true(
				any(
					grepl(
						"^run_app\\(",
						app_r
					)
				)
			)
			expect_false(
				any(
					grepl(
						paste0(
							get_golem_name(),
							"::"
						),
						app_r,
						fixed = TRUE
					)
				)
			)
		})
	}
})

test_that("renv doesn't see the golem itself as a dependency of app.R", {
	# {rsconnect} relies on renv::dependencies() to list what must be
	# installed on the server. If the golem itself is detected there,
	# the deployment fails as soon as the golem is installed locally
	# (it has no reproducible source).
	skip_if_not_installed("renv")
	run_quietly_in_a_dummy_golem({
		add_positconnect_file(
			open = FALSE
		)
		deps <- renv::dependencies(
			"app.R",
			quiet = TRUE
		)
		# renv did parse the file
		expect_true(
			"pkgload" %in% deps$Package
		)
		expect_false(
			get_golem_name() %in% deps$Package
		)
	})
})
