#include <nanobind/nanobind.h>
#include "snow_reservoir.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void snow_reservoir_alloc(void *ptr);
extern "C" void snow_reservoir_dealloc(void *ptr);
extern "C" void snow_reservoir_get_retention(void *ptr, void *ptr1);
extern "C" void snow_reservoir_set_retention(void *ptr, void *ptr1);
extern "C" void snow_reservoir_get_melting(void *ptr, void *ptr1);
extern "C" void snow_reservoir_set_melting(void *ptr, void *ptr1);
extern "C" void snow_reservoir_get_degree_day(void *ptr, void *ptr1);
extern "C" void snow_reservoir_set_degree_day(void *ptr, void *ptr1);
extern "C" void snow_reservoir_get_correction(void *ptr, void *ptr1);
extern "C" void snow_reservoir_set_correction(void *ptr, void *ptr1);

CSnowReservoir::CSnowReservoir(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        snow_reservoir_alloc(&_ptr);
    }
}

CSnowReservoir::~CSnowReservoir() {
    if (_alloc) {
        snow_reservoir_dealloc(&_ptr);
    }
}

void CSnowReservoir::setRetention(CParameter &v) {
    snow_reservoir_set_retention(&_ptr, &v._ptr);
}

CParameter CSnowReservoir::getRetention() {
    CParameter v(false);
    snow_reservoir_get_retention(&_ptr, &v._ptr);
    return v;
}

void CSnowReservoir::setMelting(CParameter &v) {
    snow_reservoir_set_melting(&_ptr, &v._ptr);
}

CParameter CSnowReservoir::getMelting() {
    CParameter v(false);
    snow_reservoir_get_melting(&_ptr, &v._ptr);
    return v;
}

void CSnowReservoir::setDegreeDay(CDegreeDay &v) {
    snow_reservoir_set_degree_day(&_ptr, &v._ptr);
}

CDegreeDay CSnowReservoir::getDegreeDay() {
    CDegreeDay v(false);
    snow_reservoir_get_degree_day(&_ptr, &v._ptr);
    return v;
}

void CSnowReservoir::setSnowCorrection(CSnowCorrection &v) {
    snow_reservoir_set_correction(&_ptr, &v._ptr);
}

CSnowCorrection CSnowReservoir::getSnowCorrection() {
    CSnowCorrection v(false);
    snow_reservoir_get_correction(&_ptr, &v._ptr);
    return v;
}

void init_snow_reservoir(nb::module_ &m) {
    nb::class_<CSnowReservoir>(m, "CSnowReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def_prop_rw("__melting",
            [](CSnowReservoir &t) { return t.getMelting(); },
            [](CSnowReservoir &t, CParameter &v) { t.setMelting(v); }
        )
        .def_prop_rw("__retention",
            [](CSnowReservoir &t) { return t.getRetention(); },
            [](CSnowReservoir &t, CParameter &v) { t.setRetention(v); }
        )
        .def_prop_rw("__degree_day",
            [](CSnowReservoir &t) { return t.getDegreeDay(); },
            [](CSnowReservoir &t, CDegreeDay &v) { t.setDegreeDay(v); }
        )
        .def_prop_rw("__snow_correction",
            [](CSnowReservoir &t) { return t.getSnowCorrection(); },
            [](CSnowReservoir &t, CSnowCorrection &v) { t.setSnowCorrection(v); }
        );
}