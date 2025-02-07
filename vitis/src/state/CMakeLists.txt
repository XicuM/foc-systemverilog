add_library(module1 state.cpp)
add_subdirectory(submodule1)
add_subdirectory(submodule2)

# Link module1 with submodules
target_link_libraries(module1 PRIVATE submodule1 submodule2)