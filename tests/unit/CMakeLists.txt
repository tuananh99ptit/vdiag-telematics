find_package(GTest REQUIRED)

add_executable(vdiag_unit_tests
    test_smoke.cpp
)

target_link_libraries(vdiag_unit_tests
    PRIVATE
        vdiag_common
        vdiag_warnings
        GTest::gtest_main
)

include(GoogleTest)
gtest_discover_tests(vdiag_unit_tests)
