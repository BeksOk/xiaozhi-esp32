# For more information about build system see
# https://docs.espressif.com/projects/esp-idf/en/latest/api-guides/build-system.html
# The following five lines of boilerplate have to be in your project's
# CMakeLists in this exact order for cmake to work correctly
cmake_minimum_required(VERSION 3.16)

set(PROJECT_VER "2.1.0")

# Add this line to disable the specific warning
add_compile_options(-Wno-missing-field-initializers)

include($ENV{IDF_PATH}/tools/cmake/project.cmake)
project(xiaozhi)

# managed_components/espressif2022__esp_emote_gfx uses %d/%lu for uint32_t,
# which GCC 14 (IDF 5.4 toolchain) flags. Demote format errors to warnings.
# Must come AFTER project() so IDF build properties exist.
idf_build_set_property(COMPILE_OPTIONS "-Wno-error=format" APPEND)

