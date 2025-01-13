/*
Copyright 2025, BRGM

This file is part of Rameau.

Rameau is free software: you can redistribute it and/or modify it under the
terms of the GNU General Public License as published by the Free Software
Foundation, either version 3 of the License, or (at your option) any later
version.

Rameau is distributed in the hope that it will be useful, but WITHOUT ANY
WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
PARTICULAR PURPOSE. See the GNU General Public License for more details.

You should have received a copy of the GNU General Public License along with
Rameau. If not, see <https://www.gnu.org/licenses/>.
*/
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