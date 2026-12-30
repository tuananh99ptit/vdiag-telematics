#include <gtest/gtest.h>
#include "vdiag/common/build_info.hpp"

TEST(SmokeTest, ProjectVersionIsNotEmpty) {
    EXPECT_FALSE(vdiag::common::project_version().empty());
    EXPECT_EQ(vdiag::common::project_version(), "0.1.0");
}
