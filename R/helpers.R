# Internal helpers shared by every module.
#
# These were called throughout the package (designs, genetics, data ingestion)
# but never defined, so most exported functions stopped with
# "could not find function". Keep them small, boring and well tested:
# a validation helper with a personality is a validation helper with bugs.

#' Is `x` a single whole number?
#' @param x Object to test.
#' @param tol Numeric tolerance for floating-point values such as `3.0000001`.
#' @return `TRUE` or `FALSE`.
#' @noRd
.is_whole_number <- function(x, tol = sqrt(.Machine$double.eps)) {
  is.numeric(x) && length(x) == 1L && is.finite(x) && abs(x - round(x)) < tol
}

#' Stop unless `x` is a non-empty data frame
#' @param x Object to check.
#' @param arg Argument name used in the error message.
#' @return `x`, invisibly.
#' @noRd
.validate_data_frame <- function(x, arg = deparse(substitute(x))) {
  if (!is.data.frame(x)) {
    stop(sprintf("`%s` must be a data frame, not %s.", arg, class(x)[1L]),
         call. = FALSE)
  }
  if (nrow(x) == 0L) {
    stop(sprintf("`%s` has no rows.", arg), call. = FALSE)
  }
  invisible(x)
}

#' Stop unless every column in `cols` exists in `data`
#' @param data A data frame.
#' @param cols Character vector of required column names.
#' @param arg Argument name used in the error message.
#' @return `data`, invisibly.
#' @noRd
.check_column_exists <- function(data, cols, arg = "data") {
  missing_cols <- setdiff(cols, names(data))
  if (length(missing_cols) > 0L) {
    stop(sprintf("Column(s) not found in `%s`: %s.", arg,
                 paste(missing_cols, collapse = ", ")), call. = FALSE)
  }
  invisible(data)
}

#' Format p-values for printed output
#'
#' Values below 0.001 print as `"< 0.001"`: nobody's conclusion changes
#' between p = 1e-7 and p = 1e-12, however tempting the extra zeros look.
#' @param p Numeric vector of p-values.
#' @param digits Decimal places for p >= 0.001.
#' @return Character vector, `"NA"` for missing values.
#' @noRd
format_p_value <- function(p, digits = 4L) {
  p <- as.numeric(p)
  out <- formatC(p, format = "f", digits = digits)
  out[!is.na(p) & p < 0.001] <- "< 0.001"
  out[is.na(p)] <- "NA"
  out
}

#' Format test statistics for printed output
#' @param x Numeric vector.
#' @param digits Decimal places.
#' @return Character vector, `"NA"` for missing values.
#' @noRd
format_statistic <- function(x, digits = 3L) {
  x <- as.numeric(x)
  out <- formatC(x, format = "f", digits = digits)
  out[is.na(x)] <- "NA"
  out
}

#' Format an estimate with its standard error, e.g. "0.1235 (SE 0.0123)"
#' @param estimate,se Numeric vectors.
#' @param digits Decimal places.
#' @return Character vector.
#' @noRd
format_effect_size <- function(estimate, se, digits = 3L) {
  sprintf("%s (SE %s)", format_statistic(estimate, digits),
          format_statistic(se, digits))
}
