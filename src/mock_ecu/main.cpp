#include <iostream>
#include "vdiag/common/build_info.hpp"

int main() {
    std::cout << "mock_ecu v" << vdiag::common::project_version() << " ready\n";
    return 0;
}
