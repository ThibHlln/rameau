#include <nanobind/nanobind.h>
#include "states.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void states_alloc(void *ptr);
extern "C" void states_dealloc(void *ptr);
extern "C" void states_get_float(void *ptr, float *val, int *id);
extern "C" void states_set_float(void *ptr, float *val, int *id);
extern "C" void states_get_array_size(void *ptr, int *id, int *d);
extern "C" void states_get_array(void *ptr, float *val, int *id, int *d);
extern "C" void states_set_array(void *ptr, float *val, int *id, int *d);

CStates::CStates(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        states_alloc(&_ptr);
    }
}

CStates::~CStates() {
    if (_alloc) {
        states_dealloc(&_ptr);
    }
}

void CStates::setFloat(float &v, int &id) {
    states_set_float(&_ptr, &v, &id);
}

float CStates::getFloat(int &id) {
    float v;
    states_get_float(&_ptr, &v, &id);
    return v;
}

void CStates::setArray(FloatVector &v, int &id) {
    int d = v.size();
    states_set_array(&_ptr, v.data(), &id, &d);
}

FloatVector CStates::getArray(int &id) {
    int d;
    states_get_array_size(&_ptr, &id, &d);
    FloatVector v(d);
    states_get_array(&_ptr, v.data(), &id, &d);
    return v;
}

void init_states(nb::module_ &m) {
    nb::class_<CStates>(m, "CStates")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getFloat", &CStates::getFloat)
        .def("setFloat", &CStates::setFloat)
        .def("getArray", &CStates::getArray)
        .def("setArray", &CStates::setArray);
}