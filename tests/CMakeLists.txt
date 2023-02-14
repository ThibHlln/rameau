add_test(
    NAME SommeGapeau
    COMMAND avengers somme_gapeau.toml
    WORKING_DIRECTORY ${PROJECT_SOURCE_DIR}/tests/somme_gapeau
)
add_test(
    NAME SelleMorvillers
    COMMAND avengers selle_morvillers.toml
    WORKING_DIRECTORY ${PROJECT_SOURCE_DIR}/tests/selle_morvillers
)
add_test(
    NAME GardonAnduze
    COMMAND avengers gardon_anduze.toml
    WORKING_DIRECTORY ${PROJECT_SOURCE_DIR}/tests/gardon_anduze
)