cmake_minimum_required(VERSION 3.16)
project(vdiag_telematics VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

option(ENABLE_ASAN "Enable AddressSanitizer and UndefinedBehaviorSanitizer" OFF)

add_library(vdiag_warnings INTERFACE)
target_compile_options(vdiag_warnings INTERFACE
    -Wall -Wextra -Wpedantic
)

if(ENABLE_ASAN)
    target_compile_options(vdiag_warnings INTERFACE
        -fsanitize=address,undefined -fno-omit-frame-pointer -g
    )
    target_link_options(vdiag_warnings INTERFACE
        -fsanitize=address,undefined
    )
endif()

add_subdirectory(src/common)

add_executable(mock_ecu src/mock_ecu/main.cpp)
target_link_libraries(mock_ecu PRIVATE vdiag_common vdiag_warnings)

add_executable(vehicle_middleware src/vehicle_middleware/main.cpp)
target_link_libraries(vehicle_middleware PRIVATE vdiag_common vdiag_warnings)

add_executable(telematics_service src/telematics_service/main.cpp)
target_link_libraries(telematics_service PRIVATE vdiag_common vdiag_warnings)

add_executable(vdiag_cli src/vdiag_cli/main.cpp)
target_link_libraries(vdiag_cli PRIVATE vdiag_common vdiag_warnings)

include(CTest)
if(BUILD_TESTING)
    add_subdirectory(tests/unit)
endif()
