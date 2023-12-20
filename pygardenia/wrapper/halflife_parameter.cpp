#include <nanobind/nanobind.h>
#include "halflife_parameter.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void halflife_parameter_alloc(void *ptr);
extern "C" void halflife_parameter_dealloc(void *ptr);
extern "C" void halflife_parameter_set_halflife(void *ptr, float *val);
extern "C" void halflife_parameter_get_halflife(void *ptr, float *val);

CHalflifeParameter::CHalflifeParameter(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        halflife_parameter_alloc(&_ptr);
    }
}

CHalflifeParameter::~CHalflifeParameter() {
    if (_alloc) {
        halflife_parameter_dealloc(&_ptr);
    }
}

void CHalflifeParameter::setHalflife(float v) {
    halflife_parameter_set_halflife(&_ptr, &v);
}

float CHalflifeParameter::getHalflife() {
    float v;
    halflife_parameter_get_halflife(&_ptr, &v);
    return v;
}

void init_halflife_parameter(nb::module_ &m) {
    nb::class_<CHalflifeParameter>(m, "CHalflifeParameter")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def_prop_rw("halflife",
            [](CHalflifeParameter &t) { return t.getHalflife(); },
            [](CHalflifeParameter &t, float v) { t.setHalflife(v); }
        );
}
