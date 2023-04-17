# cmake -D CMAKE_C_COMPILER=icc -D CMAKE_CXX_COMPILER=icpc -D CMAKE_Fortran_COMPILER=ifort -D CMAKE_BUILD_TYPE=Release ../
# cmake --preset configure_preset
# cmake --build --preset build_preset
cmake_minimum_required(VERSION 3.21)
enable_language(Fortran)

project(Avengers VERSION 7.3)
include(CTest)
enable_testing()

cmake_policy(SET CMP0091 NEW)
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded")
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)
set(CMAKE_Fortran_MODULE_DIRECTORY ${CMAKE_BINARY_DIR}/modules)

# Add subdirectories                                                         #
add_subdirectory(src)
add_subdirectory(src/utils/datetime-fortran)
add_subdirectory(src/utils/toml-f)
add_subdirectory(wrappers)
add_subdirectory(tests)

# Avengers                                                                   #
add_executable(avengers 
    src/main.f90
)

add_dependencies(avengers
    libavengers
)
add_dependencies(libavengers
    libtoml
    libdatetime
)

target_include_directories(avengers
    PUBLIC ${CMAKE_BINARY_DIR}/modules
)

target_link_libraries(avengers
    $<TARGET_FILE:libavengers>
    $<TARGET_FILE:libdatetime>
    $<TARGET_FILE:libtoml>
)

add_dependencies(libwrapper
    libavengers
    libdatetime
)

