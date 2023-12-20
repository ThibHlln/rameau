#include <nanobind/nanobind.h>
#include "snow_correction.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void snow_correction_alloc(void *ptr);
extern "C" void snow_correction_dealloc(void *ptr);
extern "C" void snow_correction_get_rainfall(void *ptr, void *ptr1);
extern "C" void snow_correction_set_rainfall(void *ptr, void *ptr1);
extern "C" void snow_correction_get_pet(void *ptr, void *ptr1);
extern "C" void snow_correction_set_pet(void *ptr, void *ptr1);
extern "C" void snow_correction_get_temperature(void *ptr, void *ptr1);
extern "C" void snow_correction_set_temperature(void *ptr, void *ptr1);

CSnowCorrection::CSnowCorrection(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        snow_correction_alloc(&_ptr);
    }
}

CSnowCorrection::~CSnowCorrection() {
    if (_alloc) {
        snow_correction_dealloc(&_ptr);
    }
}

void CSnowCorrection::setTemperature(CParameter &v) {
    snow_correction_set_temperature(&_ptr, &v._ptr);
}

CParameter CSnowCorrection::getTemperature() {
    CParameter v(false);
    snow_correction_get_temperature(&_ptr, &v._ptr);
    return v;
}

void CSnowCorrection::setRainfall(CParameter &v) {
    snow_correction_set_rainfall(&_ptr, &v._ptr);
}

CParameter CSnowCorrection::getRainfall() {
    CParameter v(false);
    snow_correction_get_rainfall(&_ptr, &v._ptr);
    return v;
}

void CSnowCorrection::setPet(CParameter &v) {
    snow_correction_set_pet(&_ptr, &v._ptr);
}

CParameter CSnowCorrection::getPet() {
    CParameter v(false);
    snow_correction_get_pet(&_ptr, &v._ptr);
    return v;
}

void init_snow_correction(nb::module_ &m) {
    nb::class_<CSnowCorrection>(m, "CSnowCorrection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def_prop_rw("__temperature",
            [](CSnowCorrection &t) { return t.getTemperature(); },
            [](CSnowCorrection &t, CParameter &v) { t.setTemperature(v); }
        )
        .def_prop_rw("__pet",
            [](CSnowCorrection &t) { return t.getPet(); },
            [](CSnowCorrection &t, CParameter &v) { t.setPet(v); }
        )
        .def_prop_rw("__rainfall",
            [](CSnowCorrection &t) { return t.getRainfall(); },
            [](CSnowCorrection &t, CParameter &v) { t.setRainfall(v); }
        );
}