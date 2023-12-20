#include <nanobind/nanobind.h>
#include "pumping.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void pumping_alloc(void *ptr);
extern "C" void pumping_dealloc(void *ptr);
extern "C" void pumping_get_river(void *ptr, void *ptr1);
extern "C" void pumping_set_river(void *ptr, void *ptr1);
extern "C" void pumping_get_groundwater(void *ptr, void *ptr1);
extern "C" void pumping_set_groundwater(void *ptr, void *ptr1);

CPumping::CPumping(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        pumping_alloc(&_ptr);
    }
}

CPumping::~CPumping() {
    if (_alloc) {
        pumping_dealloc(&_ptr);
    }
}

void CPumping::setGroundwater(CPumpingReservoir &v) {
    pumping_set_groundwater(&_ptr, &v._ptr);
}

CPumpingReservoir CPumping::getGroundwater() {
    CPumpingReservoir v(false);
    pumping_get_groundwater(&_ptr, &v._ptr);
    return v;
}

void CPumping::setRiver(CPumpingReservoir &v) {
    pumping_set_river(&_ptr, &v._ptr);
}

CPumpingReservoir CPumping::getRiver() {
    CPumpingReservoir v(false);
    pumping_get_river(&_ptr, &v._ptr);
    return v;
}


void init_pumping(nb::module_ &m) {
    nb::class_<CPumping>(m, "CPumping")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def_prop_rw("__river",
            [](CPumping &t) { return t.getRiver(); },
            [](CPumping &t, CPumpingReservoir &v) { t.setRiver(v); }
        )
        .def_prop_rw("__groundwater",
            [](CPumping &t) { return t.getGroundwater(); },
            [](CPumping &t, CPumpingReservoir &v) { t.setGroundwater(v); }
        );
}