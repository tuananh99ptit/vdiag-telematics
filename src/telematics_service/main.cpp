#include <iostream>
#include "vdiag/common/build_info.hpp"

int main() {
    std::cout << "telematics_service v" << vdiag::common::project_version() << " ready\n";
    return 0;
}
