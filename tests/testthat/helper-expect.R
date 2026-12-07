expect_exists <- function(fls) {
	act <- list(
		val = fls,
		lab = fls
	)

	act$val <- file.exists(
		fls
	)
	expect(
		isTRUE(
			act$val
		),
		sprintf(
			"File %s doesn't exist.",
			fls
		)
	)

	invisible(
		act$val
	)
}
