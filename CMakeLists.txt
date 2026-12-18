cmake_minimum_required(VERSION 3.20)
project(algo_forge LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set_property(GLOBAL PROPERTY USE_FOLDERS ON)

# One executable per problem: problems/<category>/<id>-<slug>/solution.cpp -> p<id>
# CONFIGURE_DEPENDS makes newly added problem folders get picked up on rebuild.
file(GLOB SOLUTIONS CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/problems/*/*/solution.cpp")

foreach(src IN LISTS SOLUTIONS)
    get_filename_component(problem_dir "${src}" DIRECTORY)
    get_filename_component(problem_name "${problem_dir}" NAME)       # 0217-contains-duplicate
    get_filename_component(category_dir "${problem_dir}" DIRECTORY)
    get_filename_component(category_name "${category_dir}" NAME)     # 01-arrays-hashing
    string(REGEX MATCH "^[0-9]+" problem_id "${problem_name}")
    set(target "p${problem_id}")

    add_executable(${target} "${src}")
    target_include_directories(${target} PRIVATE "${CMAKE_SOURCE_DIR}/include")
    set_target_properties(${target} PROPERTIES
        FOLDER "${category_name}"                                    # groups targets in Visual Studio
        RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin$<0:>"      # build/bin/p0217.exe for every config
        VS_DEBUGGER_WORKING_DIRECTORY "${problem_dir}")

    if(MSVC)
        target_compile_options(${target} PRIVATE /W4 /permissive- /utf-8)
    else()
        target_compile_options(${target} PRIVATE -Wall -Wextra -Wshadow)
    endif()
endforeach()
