add_library(libdatetime datetime_module.f90)

if(WIN32)
  enable_language(CXX)
  add_library(strptime OBJECT strptime.cpp)
  target_compile_features(strptime PUBLIC cxx_std_11)
  target_link_libraries(libdatetime PRIVATE strptime)
endif()