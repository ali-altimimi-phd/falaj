# `iwqi()` reads the bundled `iwqi_ratings` data frame by name. R CMD check's
# code analysis does not know about lazy-loaded datasets, so declare it.
utils::globalVariables("iwqi_ratings")
