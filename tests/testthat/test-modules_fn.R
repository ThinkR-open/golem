test_that("add_module works", {
	run_quietly_in_a_dummy_golem({
		add_module(
			"mod1",
			open = FALSE,
			golem_wd = ".",
			with_test = TRUE
		)
		expect_exists(
			file.path(
				"R",
				"mod_mod1.R"
			)
		)
		expect_exists(
			file.path(
				"tests",
				"testthat",
				"test-mod_mod1.R"
			)
		)
	})
})

test_that("use_module_test", {
	run_quietly_in_a_dummy_golem({
		add_module(
			"mod1",
			open = FALSE,
			golem_wd = ".",
			with_test = FALSE
		)
		use_module_test(
			"mod1",
			golem_wd = ".",
			open = FALSE
		)
		expect_exists(
			file.path(
				"tests",
				"testthat",
				"test-mod_mod1.R"
			)
		)
		expect_error(
			use_module_test(
				"phatom",
				golem_wd = ".",
				open = FALSE
			),
			regex = "The module 'phatom' does not exist"
		)
	})
})

test_that("add_module sanitizes names and keeps their case", {
	run_quietly_in_a_dummy_golem({
		add_module(
			"my module",
			open = FALSE,
			golem_wd = "."
		)
		expect_exists(
			file.path(
				"R",
				"mod_my_module.R"
			)
		)
		expect_no_error(
			parse(
				file.path(
					"R",
					"mod_my_module.R"
				)
			)
		)
		mod_content <- readLines(
			file.path(
				"R",
				"mod_my_module.R"
			)
		)
		expect_true(
			any(grepl(
				"mod_my_module_ui <- function",
				mod_content,
				fixed = TRUE
			))
		)
		expect_true(
			any(grepl(
				"mod_my_module_server <- function",
				mod_content,
				fixed = TRUE
			))
		)

		add_module(
			"Data-Viewer",
			open = FALSE,
			golem_wd = "."
		)
		expect_exists(
			file.path(
				"R",
				"mod_Data_Viewer.R"
			)
		)

		add_module(
			"01_home",
			open = FALSE,
			golem_wd = "."
		)
		expect_exists(
			file.path(
				"R",
				"mod_01_home.R"
			)
		)

		use_module_test(
			"my module",
			golem_wd = ".",
			open = FALSE
		)
		expect_exists(
			file.path(
				"tests",
				"testthat",
				"test-mod_my_module.R"
			)
		)

		expect_error(
			add_module(
				"!!!",
				open = FALSE,
				golem_wd = "."
			),
			regexp = "alphanumeric"
		)
	})
})

test_that("module_template works", {
	module_template(
		"mod1",
		path <- tempfile(),
		export = TRUE,
		open = FALSE
	)
	on.exit({
		unlink(
			path,
			recursive = TRUE,
			force = TRUE
		)
	})
	mod_read <- paste(
		readLines(
			path
		),
		collapse = " "
	)
	expect_true(
		grepl(
			"mod_mod1",
			mod_read
		)
	)
	expect_true(
		grepl(
			"@export",
			mod_read
		)
	)
})


test_that("mod_remove work", {
	expect_equal(
		mod_remove(
			"mod_a"
		),
		"a"
	)
	expect_equal(
		mod_remove(
			"mod__moda"
		),
		"_moda"
	)
	expect_equal(
		mod_remove(
			"a_mod_a"
		),
		"a_mod_a"
	)
	expect_equal(
		mod_remove(
			"mod_mod1"
		),
		"mod1"
	)
})
