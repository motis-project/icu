file(STRINGS sources.txt ICU_COMMON_SOURCES)

add_library(icuuc STATIC ${ICU_COMMON_SOURCES})

target_include_directories(icuuc SYSTEM PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}
)

if (MSVC)
    target_compile_options(icuuc PRIVATE /utf-8)
endif()

target_compile_definitions(icuuc PRIVATE U_COMMON_IMPLEMENTATION)
target_compile_definitions(icuuc PUBLIC U_STATIC_IMPLEMENTATION)

# ICU enables internal self-checks (U_DEBUG) whenever _DEBUG is defined
# (MSVC Debug). Some of them read data that is not part of the trimmed data
# package (e.g. supplementalData/idValidity in LikelySubtags) and crash.
target_compile_definitions(icuuc PUBLIC U_DEBUG=0)
