add_library(vdiag_common STATIC
    src/build_info.cpp
)

target_include_directories(vdiag_common
    PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}/include
)

target_link_libraries(vdiag_common
    PRIVATE
        vdiag_warnings
)
