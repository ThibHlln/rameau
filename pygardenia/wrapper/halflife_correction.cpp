#include <ISO_Fortran_binding.h>
#include <nanobind/nanobind.h>
#include "halflife_correction.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void halflife_correction_alloc(void *ptr);
extern "C" void halflife_correction_dealloc(void *ptr);
extern "C" void halflife_correction_set_river(void *ptr, void *ptr1);
extern "C" void halflife_correction_get_river(void *ptr, void *ptr1);
extern "C" void halflife_correction_set_groundwater(void *ptr, void *ptr1);
extern "C" void halflife_correction_get_groundwater(void *ptr, void *ptr1);

CHalflifeCorrection::CHalflifeCorrection(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        halflife_correction_alloc(&_ptr);
    }
}

CHalflifeCorrection::~CHalflifeCorrection() {
    if (_alloc) {
        halflife_correction_dealloc(&_ptr);
    }
}

void CHalflifeCorrection::setRiver(CHalflifeParameter &v) {
    halflife_correction_set_river(&_ptr, &v._ptr);
}

CHalflifeParameter CHalflifeCorrection::getRiver() {
    CHalflifeParameter v(false);
    halflife_correction_get_river(&_ptr, &v._ptr);
    return v;
}

void CHalflifeCorrection::setGroundwater(CHalflifeParameter &v) {
    halflife_correction_set_groundwater(&_ptr, &v._ptr);
}

CHalflifeParameter CHalflifeCorrection::getGroundwater() {
    CHalflifeParameter v(false);
    halflife_correction_get_groundwater(&_ptr, &v._ptr);
    return v;
}


void init_halflife_correction(nb::module_ &m) {
    nb::class_<CHalflifeCorrection>(m, "CHalflifeCorrection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def_prop_rw("__river",
            [](CHalflifeCorrection &t) { return t.getRiver(); },
            [](CHalflifeCorrection &t, CHalflifeParameter &v) { t.setRiver(v); }
        )
        .def_prop_rw("__groundwater",
            [](CHalflifeCorrection &t) { return t.getGroundwater(); },
            [](CHalflifeCorrection &t, CHalflifeParameter &v) { t.setGroundwater(v); }
        );
}
