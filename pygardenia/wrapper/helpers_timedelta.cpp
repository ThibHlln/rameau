#include "helpers_timedelta.h"

namespace nb = nanobind;
using namespace nb::literals;

duration<int> int_to_duration(int total_seconds) {
    duration<int> dt(total_seconds);
    return dt;
}

int duration_to_int(duration<int> dt) {
    return dt.count();
}