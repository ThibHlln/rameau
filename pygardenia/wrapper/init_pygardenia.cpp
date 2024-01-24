#include <nanobind/nanobind.h>
#include <signal.h>
#include <iostream>


namespace nb = nanobind;
using namespace nb::literals;

extern "C" void init_pygardenia();

extern "C" void my_sig_handler(int signum){
    if (signum != 0) {
        PyErr_SetInterrupt();
        if (PyErr_CheckSignals() != 0) {
            throw nb::python_error();
        }
    }
}

void c_init_pygardenia() {
    init_pygardenia();
}

void init_pygardenia(nb::module_ &m) {
    m.def("_init_pygardenia", &c_init_pygardenia);
}