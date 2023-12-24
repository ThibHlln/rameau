#include <nanobind/nanobind.h>
#include "storage.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void storage_alloc(void *ptr);
extern "C" void storage_dealloc(void *ptr);
extern "C" void storage_get_coefficient(void *ptr, void *ptr1);
extern "C" void storage_set_coefficient(void *ptr, void *ptr1);
extern "C" void storage_get_regression(void *ptr, bool *v);
extern "C" void storage_set_regression(void *ptr, bool *v);

CStorage::CStorage(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        storage_alloc(&_ptr);
    }
}

CStorage::~CStorage() {
    if (_alloc) {
        storage_dealloc(&_ptr);
    }
}

void CStorage::setCoefficient(CParameter &v) {
    storage_set_coefficient(&_ptr, &v._ptr);
}

CParameter CStorage::getCoefficient() {
    CParameter v(false);
    storage_get_coefficient(&_ptr, &v._ptr);
    return v;
}

void CStorage::setRegression(bool &v) {
    storage_set_regression(&_ptr, &v);
}

bool CStorage::getRegression() {
    bool v;
    storage_get_regression(&_ptr, &v);
    return v;
}


void init_storage(nb::module_ &m) {
    nb::class_<CStorage>(m, "CStorage")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def_prop_rw("coefficient",
            [](CStorage &t) { return t.getCoefficient(); },
            [](CStorage &t, CParameter &v) { t.setCoefficient(v); }
        )
        .def_prop_rw("regression",
            [](CStorage &t) { return t.getRegression(); },
            [](CStorage &t, bool &v) { t.setRegression(v); }
        );
}