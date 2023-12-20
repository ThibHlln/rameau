#include <nanobind/nanobind.h>
#include <nanobind/stl/string.h>
#include "overflow.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void overflow_alloc(void *ptr);
extern "C" void overflow_dealloc(void *ptr);
extern "C" void overflow_get_threshold(void *ptr, void *ptr1);
extern "C" void overflow_set_threshold(void *ptr, void *ptr1);
extern "C" void overflow_get_halflife(void *ptr, void *ptr1);
extern "C" void overflow_set_halflife(void *ptr, void *ptr1);
extern "C" void overflow_get_loss(void *ptr, char *v);
extern "C" void overflow_set_loss(void *ptr, char *v);

COverflow::COverflow(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        overflow_alloc(&_ptr);
    }
}

COverflow::~COverflow() {
    if (_alloc) {
        overflow_dealloc(&_ptr);
    }
}

void COverflow::setThreshold(CParameter &v) {
    overflow_set_threshold(&_ptr, &v._ptr);
}

CParameter COverflow::getThreshold() {
    CParameter v(false);
    overflow_get_threshold(&_ptr, &v._ptr);
    return v;
}

void COverflow::setHalflife(CParameter &v) {
    overflow_set_halflife(&_ptr, &v._ptr);
}

CParameter COverflow::getHalflife() {
    CParameter v(false);
    overflow_get_halflife(&_ptr, &v._ptr);
    return v;
}

void COverflow::setLoss(std::string &s) {
    char* v = s.data();
    overflow_set_loss(&_ptr, v);
}

std::string COverflow::getLoss() {
    char v[21]; // Array of character
    std::string s; // C++ nanobind string
    overflow_get_loss(&_ptr, v);
    s = v; // Conversion 
    return s;
}

void init_overflow(nb::module_ &m) {
    nb::class_<COverflow>(m, "COverflow")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("_getThreshold", &COverflow::getThreshold)
        .def("_setThreshold", &COverflow::setThreshold)
        .def("_getHalflife", &COverflow::getHalflife)
        .def("_setHalflife", &COverflow::setHalflife)
        .def("_getLoss", &COverflow::getLoss)
        .def("_setLoss", &COverflow::setLoss);
        //.def_prop_rw("__threshold",
        //    [](COverflow &t) { return t.getThreshold(); },
        //    [](COverflow &t, CParameter &v) { t.setThreshold(v); }
        //)
        //.def_prop_rw("__halflife",
        //    [](COverflow &t) { return t.getHalflife(); },
        //    [](COverflow &t, CParameter &v) { t.setHalflife(v); }
        //)
        //.def_prop_rw("__loss",
        //    [](COverflow &t) { return t.getLoss(); },
        //    [](COverflow &t, std::string v) { t.setLoss(v); }
        //);
}