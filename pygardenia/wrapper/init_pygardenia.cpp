#include <nanobind/nanobind.h>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void init_pygardenia();

void c_init_pygardenia() {
    init_pygardenia();
}

void init_pygardenia(nb::module_ &m) {
    m.def("_init_pygardenia", &c_init_pygardenia);
}