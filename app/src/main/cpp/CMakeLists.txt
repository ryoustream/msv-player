cmake_minimum_required(VERSION 3.22.1)
project(msvp_engine LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# ------------------------------------------------------------------
# Proyek ini hanya menargetkan arm64-v8a (64-bit). Dukungan armeabi-v7a
# (32-bit) sengaja dihapus — gagalkan build eksplisit kalau ada yang
# mencoba compile untuk ABI lain, daripada diam-diam salah target.
# ------------------------------------------------------------------
if(NOT ANDROID_ABI STREQUAL "arm64-v8a")
    message(FATAL_ERROR "[MSVP] ABI '${ANDROID_ABI}' tidak didukung. Proyek ini hanya build untuk arm64-v8a.")
endif()

add_definitions(-DMSVP_RIFE_ENABLED=1)
add_definitions(-DMSVP_HW_ACCEL_FULL=1)
message(STATUS "[MSVP] Build untuk arm64-v8a — RIFE unlocked, full HW acceleration (mencakup ARMv9+ masa depan)")

# ------------------------------------------------------------------
# Dependensi pihak ketiga (libass + rantai dependensinya).
# PRASYARAT: file .a berikut dihasilkan oleh scripts/build_libass.sh
# untuk tiap ABI SEBELUM CMake ini dijalankan.
# ------------------------------------------------------------------
set(THIRD_PARTY_DIR ${CMAKE_SOURCE_DIR}/../../../../third_party)
set(LIBASS_DIR ${THIRD_PARTY_DIR}/libass/${ANDROID_ABI})

include_directories(
    ${LIBASS_DIR}/include
    ${THIRD_PARTY_DIR}/freetype/${ANDROID_ABI}/include
    ${THIRD_PARTY_DIR}/fribidi/${ANDROID_ABI}/include
    ${THIRD_PARTY_DIR}/harfbuzz/${ANDROID_ABI}/include
)

add_library(ass STATIC IMPORTED)
set_target_properties(ass PROPERTIES IMPORTED_LOCATION ${LIBASS_DIR}/lib/libass.a)

add_library(freetype STATIC IMPORTED)
set_target_properties(freetype PROPERTIES IMPORTED_LOCATION ${THIRD_PARTY_DIR}/freetype/${ANDROID_ABI}/lib/libfreetype.a)

add_library(fribidi STATIC IMPORTED)
set_target_properties(fribidi PROPERTIES IMPORTED_LOCATION ${THIRD_PARTY_DIR}/fribidi/${ANDROID_ABI}/lib/libfribidi.a)

add_library(harfbuzz STATIC IMPORTED)
set_target_properties(harfbuzz PROPERTIES IMPORTED_LOCATION ${THIRD_PARTY_DIR}/harfbuzz/${ANDROID_ABI}/lib/libharfbuzz.a)

# ------------------------------------------------------------------
# Library sistem NDK
# ------------------------------------------------------------------
find_library(log-lib log)
find_library(android-lib android)
find_library(aaudio-lib aaudio)
find_library(opensles-lib OpenSLES)
find_library(vulkan-lib vulkan)
find_library(egl-lib EGL)
find_library(gles-lib GLESv3)

# ------------------------------------------------------------------
# Source engine
# ------------------------------------------------------------------
file(GLOB_RECURSE MSVP_SOURCES
    ${CMAKE_SOURCE_DIR}/jni/*.cpp
    ${CMAKE_SOURCE_DIR}/audio/*.cpp
    ${CMAKE_SOURCE_DIR}/render/*.cpp
    ${CMAKE_SOURCE_DIR}/subtitle/*.cpp
    ${CMAKE_SOURCE_DIR}/rife/*.cpp
)

add_library(msvp_engine SHARED ${MSVP_SOURCES})

target_include_directories(msvp_engine PRIVATE ${CMAKE_SOURCE_DIR}/include)

target_link_libraries(msvp_engine
    ass
    freetype
    fribidi
    harfbuzz
    ${log-lib}
    ${android-lib}
    ${aaudio-lib}
    ${opensles-lib}
    ${vulkan-lib}
    ${egl-lib}
    ${gles-lib}
)
