cmake_minimum_required(VERSION 3.20)

# Resolve roots (../../ gets you to .../code)
get_filename_component(ROOT_ABS "${CMAKE_CURRENT_LIST_DIR}/../.." ABSOLUTE)
set(CCODE_ROOT "${ROOT_ABS}/ccode")
set(PCODE_ROOT "${ROOT_ABS}/pcode")
message(STATUS "ccode root = ${CCODE_ROOT}")
message(STATUS "pcode root = ${PCODE_ROOT}")

# Collect sources
file(GLOB_RECURSE CCODE_CLI    CONFIGURE_DEPENDS "${CCODE_ROOT}/src/cli/*.cpp")
file(GLOB        CCODE_XBASE  CONFIGURE_DEPENDS "${CCODE_ROOT}/src/xbase/*.cpp")
file(GLOB        CCODE_XINDEX CONFIGURE_DEPENDS "${CCODE_ROOT}/src/xindex/*.cpp")
set(CCODE_SOURCES ${CCODE_CLI} ${CCODE_XBASE} ${CCODE_XINDEX})

# Drop anything under a stray "New folder" dir
if (CCODE_SOURCES)
  list(FILTER CCODE_SOURCES EXCLUDE REGEX ".*/src/cli/New folder/.*")
endif()

# If nothing matched, keep sandbox buildable
if (NOT CCODE_SOURCES)
  message(WARNING "No ccode sources found — using placeholder + stub main.")
  add_executable(xdot
    ${CMAKE_CURRENT_LIST_DIR}/ccode_placeholder.cpp
    ${CMAKE_CURRENT_LIST_DIR}/ccode_main_stub.cpp
  )
else()
  # Build objects for all ccode .cpp files
  add_library(ccode_obj OBJECT ${CCODE_SOURCES})
  target_compile_features(ccode_obj PUBLIC cxx_std_17)

  # All the includes ccode files use
  target_include_directories(ccode_obj PUBLIC
    "${CCODE_ROOT}/include"   # <-- main headers like xbase.hpp, parse.hpp, etc.
    "${CCODE_ROOT}/src"       # some headers live next to sources
    "${CCODE_ROOT}/src/cli"
    "${CCODE_ROOT}/src/xbase"
    "${CCODE_ROOT}/src/xindex"
  )

  # Minimal runner that links those objects
  add_executable(xdot $<TARGET_OBJECTS:ccode_obj>)
endif()

# Link pcode’s stub (added by top-level xcode CMakeLists already)
target_link_libraries(xdot PRIVATE index_stub)

# xdot also needs the includes (linking via objects doesn’t propagate includes)
target_include_directories(xdot PRIVATE
  "${CCODE_ROOT}/include"
  "${CCODE_ROOT}/src"
  "${CCODE_ROOT}/src/cli"
  "${CCODE_ROOT}/src/xbase"
  "${CCODE_ROOT}/src/xindex"
  "${PCODE_ROOT}/include"
)

# Helpful on MSVC to avoid UTF-8/secure CRT noise (optional)
if (MSVC)
  target_compile_options(xdot PRIVATE /utf-8)
  target_compile_definitions(xdot PRIVATE _CRT_SECURE_NO_WARNINGS)
endif()
