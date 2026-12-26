test_that("add_expr_tag adds !expr tag correctly", {
	tag <- list(
		"some_expression"
	)
	result <- add_expr_tag(
		tag
	)
	expect_equal(
		attr(
			result[[1]],
			"tag"
		),
		"!expr"
	)
})

test_that("add_expr_tag tags every element", {
	tag <- list(
		"first_expression",
		"second_expression",
		"third_expression"
	)
	result <- add_expr_tag(
		tag
	)
	expect_equal(
		lapply(
			result,
			attr,
			"tag"
		),
		list(
			"!expr",
			"!expr",
			"!expr"
		)
	)
})

# Helper function to create temporary YAML files
create_temp_yaml <- function() {
	file.copy(
		golem_sys(
			"shinyexample/inst/golem-config.yml"
		),
		tmp <- tempfile(
			fileext = ".yml"
		)
	)
	return(
		tmp
	)
}
test_that("find_and_tag_exprs tags expressions correctly", {
	conf_path <- create_temp_yaml()

	# Run the function
	result <- find_and_tag_exprs(
		conf_path
	)

	# Check that expressions are tagged correctly
	expect_equal(
		attr(
			result$dev$golem_wd,
			"tag"
		),
		"!expr"
	)

	# Check that non-expressions remain unchanged
	expect_equal(
		result$production$app_prod,
		TRUE
	)

	# Clean up
	unlink(
		conf_path
	)
})

test_that("find_and_tag_exprs tags every expression of a section", {
	conf_path <- tempfile(
		fileext = ".yml"
	)
	writeLines(
		c(
			"default:",
			"  golem_name: shinyexample",
			"dev:",
			"  golem_wd: !expr golem::pkg_path()",
			"  db_host: !expr Sys.getenv('DB_HOST', 'localhost')",
			"  db_port: 5432"
		),
		conf_path
	)

	result <- find_and_tag_exprs(
		conf_path
	)

	expect_equal(
		attr(
			result$dev$golem_wd,
			"tag"
		),
		"!expr"
	)
	expect_equal(
		attr(
			result$dev$db_host,
			"tag"
		),
		"!expr"
	)
	# Non-expressions are not tagged
	expect_null(
		attr(
			result$dev$db_port,
			"tag"
		)
	)

	unlink(
		conf_path
	)
})

test_that("amend_golem_config works", {
	run_quietly_in_a_dummy_golem({
		amend_golem_config(
			"this",
			"that",
			config = "default",
			golem_wd = ".",
			talkative = FALSE
		)
		expect_equal(
			read_yaml(
				eval.expr = FALSE,
				file.path(
					"inst",
					"golem-config.yml"
				)
			)$default$this,
			"that"
		)
		amend_golem_config(
			"this",
			"that",
			config = "pif",
			golem_wd = ".",
			talkative = FALSE
		)

		expect_equal(
			read_yaml(
				eval.expr = FALSE,
				file.path(
					"inst",
					"golem-config.yml"
				)
			)$pif$this,
			"that"
		)
	})
})

test_that("amend_golem_config keeps every !expr of a section", {
	run_quietly_in_a_dummy_golem({
		conf_path <- file.path(
			"inst",
			"golem-config.yml"
		)
		write(
			"  db_host: !expr Sys.getenv('DB_HOST', 'localhost')",
			conf_path,
			append = TRUE
		)

		amend_golem_config(
			"my_key",
			"my_value",
			golem_wd = ".",
			talkative = FALSE
		)

		conf_lines <- readLines(
			conf_path
		)
		expect_true(
			"  golem_wd: !expr golem::pkg_path()" %in% conf_lines
		)
		expect_true(
			"  db_host: !expr Sys.getenv('DB_HOST', 'localhost')" %in%
				conf_lines
		)
		expect_equal(
			read_yaml(
				eval.expr = FALSE,
				conf_path
			)$default$my_key,
			"my_value"
		)
	})
})
