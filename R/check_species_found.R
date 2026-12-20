check_species_found <- function(id,
                                species,
                                method) {
    ## map_species() returns NULL when a species can't be found.
    if (length(id) == 0) {
        stop_msg <- paste0(
            "'", species, "' is not available when method='", method, "'.\n",
            "Use map_species(method='", method, "') to see all options,",
            " or try a different method."
        )
        stop(stop_msg)
    }
}
