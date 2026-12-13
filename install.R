packages <- c("tidyverse", "tsibble", "fable", "feasts", "fabletools", "urca", "ggtime", "testthat")

user_lib <- Sys.getenv("R_LIBS_USER")
dir.create(user_lib, recursive = TRUE, showWarnings = FALSE)
.libPaths(c(user_lib, .libPaths()))

missing <- setdiff(packages, rownames(installed.packages()))
if (length(missing) > 0) {
  install.packages(missing, lib = user_lib, repos = "https://cloud.r-project.org")
}
