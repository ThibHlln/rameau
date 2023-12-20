#include <nanobind/nanobind.h>
#include "degree_day.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void degree_day_alloc(void *ptr);
extern "C" void degree_day_dealloc(void *ptr);
extern "C" void degree_day_get_coefficient(void *ptr, void *ptr1);
extern "C" void degree_day_set_coefficient(void *ptr, void *ptr1);
extern "C" void degree_day_get_temperature(void *ptr, void *ptr1);
extern "C" void degree_day_set_temperature(void *ptr, void *ptr1);

CDegreeDay::CDegreeDay(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        degree_day_alloc(&_ptr);
    }
}

CDegreeDay::~CDegreeDay() {
    if (_alloc) {
        degree_day_dealloc(&_ptr);
    }
}

void CDegreeDay::setTemperature(CParameter &v) {
    degree_day_set_temperature(&_ptr, &v._ptr);
}

CParameter CDegreeDay::getTemperature() {
    CParameter v(false);
    degree_day_get_temperature(&_ptr, &v._ptr);
    return v;
}

void CDegreeDay::setCoefficient(CParameter &v) {
    degree_day_set_coefficient(&_ptr, &v._ptr);
}

CParameter CDegreeDay::getCoefficient() {
    CParameter v(false);
    degree_day_get_coefficient(&_ptr, &v._ptr);
    return v;
}

void init_degree_day(nb::module_ &m) {
    nb::class_<CDegreeDay>(m, "CDegreeDay")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def_prop_rw("__temperature",
            [](CDegreeDay &t) { return t.getTemperature(); },
            [](CDegreeDay &t, CParameter &v) { t.setTemperature(v); }
        )
        .def_prop_rw("__coefficient",
            [](CDegreeDay &t) { return t.getCoefficient(); },
            [](CDegreeDay &t, CParameter &v) { t.setCoefficient(v); }
        );
}