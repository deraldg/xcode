cmake_minimum_required(VERSION 3.20)
project(dottalkpp_xcode LANGUAGES CXX)

# Options to toggle pieces without touching pcode/ccode
option(XCODE_BUILD_PCODE_DEMO "Build pcode's demo app" OFF)
option(XCODE_ENABLE_INDEX_STUB "Link pcode's index_stub into ccode app" ON)

# --- Bring in pcode (index stub) as a subdir ---
add_subdirectory(../pcode /_pcode_build EXCLUDE_FROM_ALL)

# --- Bring in ccode (DotTalk++) as a subdir ---
# NOTE: if ccode already has a CMakeLists, this is ideal.
# If ccode uses another build system, we can add a shim later.
add_subdirectory(ccode_shim ${CMAKE_BINARY_DIR}/_ccode_build)

# Optionally re-expose pcode's demo (kept off by default)
if (XCODE_BUILD_PCODE_DEMO)
  add_custom_target(pcode_demo ALL DEPENDS index_demo)
endif()

# Example: make a combined target if ccode defines a main target we can link against.
# Replace 'dottalkpp' with ccode's real target name if it exists.
# target_link_libraries(dottalkpp PRIVATE index_stub)
