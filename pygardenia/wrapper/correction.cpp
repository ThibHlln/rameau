#include <ISO_Fortran_binding.h>
#include <nanobind/nanobind.h>
#include "correction.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void correction_alloc(void *ptr);
extern "C" void correction_dealloc(void *ptr);
extern "C" void correction_get_area(void *ptr, void *ptr1);
extern "C" void correction_set_area(void *ptr, void *ptr1);
extern "C" void correction_get_rainfall(void *ptr, void *ptr1);
extern "C" void correction_set_rainfall(void *ptr, void *ptr1);
extern "C" void correction_get_pet(void *ptr, void *ptr1);
extern "C" void correction_set_pet(void *ptr, void *ptr1);

CCorrection::CCorrection(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        correction_alloc(&_ptr);
    }
}

CCorrection::~CCorrection() {
    if (_alloc) {
        correction_dealloc(&_ptr);
    }
}

void CCorrection::setArea(CParameter &v) {
    correction_set_area(&_ptr, &v._ptr);
}

CParameter CCorrection::getArea() {
    CParameter v(false);
    correction_get_area(&_ptr, &v._ptr);
    return v;
}

void CCorrection::setPet(CParameter v) {
    correction_set_pet(&_ptr, &v._ptr);
}

CParameter CCorrection::getPet() {
    CParameter v(false);
    correction_get_pet(&_ptr, &v._ptr);
    return v;
}

void CCorrection::setRainfall(CParameter v) {
    correction_set_rainfall(&_ptr, &v._ptr);
}

CParameter CCorrection::getRainfall() {
    CParameter v(false);
    correction_get_rainfall(&_ptr, &v._ptr);
    return v;
}

void init_correction(nb::module_ &m) {
    nb::class_<CCorrection>(m, "CCorrection")
        .def(nb::init<bool>(), "alloc"_a = true)
        //.def("getArea", &CCorrection::getArea)
        //.def("setArea", &CCorrection::setArea);
        .def_prop_rw("_area",
            [](CCorrection &t) { return t.getArea(); },
            [](CCorrection &t, CParameter &v) { t.setArea(v); }
        )
        .def_prop_rw("_rainfall",
            [](CCorrection &t) { return t.getRainfall(); },
            [](CCorrection &t, CParameter &v) { t.setRainfall(v); }
        )
        .def_prop_rw("_pet",
            [](CCorrection &t) { return t.getPet(); },
            [](CCorrection &t, CParameter &v) { t.setPet(v); }
        );
}