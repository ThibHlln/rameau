#include <nanobind/nanobind.h>
#include "pumping_reservoir.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void pumping_reservoir_alloc(void *ptr);
extern "C" void pumping_reservoir_dealloc(void *ptr);
extern "C" void pumping_reservoir_get_halflife_rise(void *ptr, void *ptr1);
extern "C" void pumping_reservoir_set_halflife_rise(void *ptr, void *ptr1);
extern "C" void pumping_reservoir_get_halflife_fall(void *ptr, void *ptr1);
extern "C" void pumping_reservoir_set_halflife_fall(void *ptr, void *ptr1);
extern "C" void pumping_reservoir_get_coefficient(void *ptr, void *ptr1);
extern "C" void pumping_reservoir_set_coefficient(void *ptr, void *ptr1);

CPumpingReservoir::CPumpingReservoir(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        pumping_reservoir_alloc(&_ptr);
    }
}

CPumpingReservoir::~CPumpingReservoir() {
    if (_alloc) {
        pumping_reservoir_dealloc(&_ptr);
    }
}

void CPumpingReservoir::setHalflifeRise(CParameter &v) {
    pumping_reservoir_set_halflife_rise(&_ptr, &v._ptr);
}

CParameter CPumpingReservoir::getHalflifeRise() {
    CParameter v(false);
    pumping_reservoir_get_halflife_rise(&_ptr, &v._ptr);
    return v;
}

void CPumpingReservoir::setHalflifeFall(CParameter &v) {
    pumping_reservoir_set_halflife_fall(&_ptr, &v._ptr);
}

CParameter CPumpingReservoir::getHalflifeFall() {
    CParameter v(false);
    pumping_reservoir_get_halflife_fall(&_ptr, &v._ptr);
    return v;
}

void CPumpingReservoir::setCoefficient(CParameter &v) {
    pumping_reservoir_set_coefficient(&_ptr, &v._ptr);
}

CParameter CPumpingReservoir::getCoefficient() {
    CParameter v(false);
    pumping_reservoir_get_coefficient(&_ptr, &v._ptr);
    return v;
}

void init_pumping_reservoir(nb::module_ &m) {
    nb::class_<CPumpingReservoir>(m, "CPumpingReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def_prop_rw("__halflife_rise",
            [](CPumpingReservoir &t) { return t.getHalflifeRise(); },
            [](CPumpingReservoir &t, CParameter &v) { t.setHalflifeRise(v); }
        )
        .def_prop_rw("__halflife_fall",
            [](CPumpingReservoir &t) { return t.getHalflifeFall(); },
            [](CPumpingReservoir &t, CParameter &v) { t.setHalflifeFall(v); }
        )
        .def_prop_rw("__coefficient",
            [](CPumpingReservoir &t) { return t.getCoefficient(); },
            [](CPumpingReservoir &t, CParameter &v) { t.setCoefficient(v); }
        );
}