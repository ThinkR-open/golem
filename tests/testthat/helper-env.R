# Detects which tool runs the tests, to load golem the same way in callr
# sessions
am_i_in_covrmode <- function() {
	Sys.getenv(
		"R_COVR"
	) !=
		""
}

am_i_in_testfile <- function() {
	Sys.getenv(
		"TESTTHAT_PKG"
	) ==
		""
}

am_i_in_devtools_test <- function() {
	Sys.getenv(
		"TESTTHAT_IS_CHECKING"
	) ==
		""
}

where_am_i_testing_from <- function() {
	# covr::package_coverage =>
	# package is installed in a temp lib
	# and launched via library()
	if (am_i_in_covrmode()) {
		return(
			"covr::package_coverage"
		)
	}
	# testthat::test_file =>
	# current package is pkgload::load_all()
	# and the libPath is the  same as the  current
	# session
	if (am_i_in_testfile()) {
		return(
			"testthat::test_file"
		)
	}
	# devtools::test =>
	# current package is pkgload::load_all()
	# and the libPath is the  same as the  current
	# session but you have access to the package
	# name via Sys.getenv("TESTTHAT_PKG")
	if (am_i_in_devtools_test()) {
		return(
			"devtools::test"
		)
	}

	# rcmdcheck::rcmdcheck or devtools::check()
	# current package is installed in a temp lib
	# and is library()
	return(
		"rcmdcheck::rcmdcheck"
	)
}
