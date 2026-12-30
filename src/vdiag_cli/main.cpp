#include <iostream>
#include "vdiag/common/build_info.hpp"

int main() {
    std::cout << "vdiag_cli v" << vdiag::common::project_version() << " ready\n";
    return 0;
}
