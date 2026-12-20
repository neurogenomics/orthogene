test_that("map_species works", {
    
    species_sn <- map_species(
        species = c("human", 9544, "mus musculus", "fruit fly", "Celegans"),
        output_format = "scientific_name"
    )
    species_id <- map_species(
        species = c("human", 9544, "mus musculus", "fruit fly", "Celegans"),
        method = "grpofiler",
        output_format = "id"
    )
    species_tid <- map_species(
        species = c("human", 9544, "mus musculus", "fruit fly", "Celegans"),
        output_format = "taxonomy_id"
    )
    testthat::expect_equal(sum(sapply(species_sn, is.null)), 0)
    testthat::expect_equal(sum(sapply(species_id, is.null)), 0)
    testthat::expect_equal(sum(sapply(species_tid, is.null)), 0)
    testthat::expect_error(
        map_species(
        species = c("human"), 
        output_format = "taxonomy_idTYPO"
        )
    )
})

test_that("map_species prefers the named species over partial matches", {

    ids <- map_species(
        species = c("Bos taurus", "cow", "Sus scrofa", "pig",
                    "Ovis aries", "sheep", "human", "mouse"),
        method = "gprofiler",
        output_format = "id",
        verbose = FALSE
    )
    testthat::expect_equal(
        unname(ids),
        c("btaurus", "btaurus", "sscrofa", "sscrofa",
          "oaries", "oarambouillet", "hsapiens", "mmusculus")
    )
})

test_that("map_species prefers the main genome of a species", {

    ## Several genomes share these names. g:Profiler has orthologs
    ## in most species for the main one only.
    ids <- map_species(
        species = c("worm", "Caenorhabditis elegans", "6239",
                    "Oryza sativa", "Magnaporthe oryzae", "arabidopsis"),
        method = "gprofiler",
        output_format = "id",
        verbose = FALSE
    )
    testthat::expect_equal(
        unname(ids),
        c("celegans", "celegans", "celegans",
          "osativa", "moryzae", "athaliana")
    )
})

test_that("map_species maps a genus name to its model organism", {

    ids <- map_species(
        species = c("Drosophila", "Caenorhabditis"),
        method = "gprofiler",
        output_format = "id",
        verbose = FALSE
    )
    testthat::expect_equal(unname(ids), c("dmelanogaster", "celegans"))
})
