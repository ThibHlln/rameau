#include <nanobind/stl/chrono.h>

using namespace std::chrono;

duration<int> int_to_duration(int total_seconds);
int duration_to_int(duration<int> dt);