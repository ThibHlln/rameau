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
#include "parameter.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void parameter_alloc(void *ptr);
extern "C" void parameter_dealloc(void *ptr);
extern "C" void parameter_set_value(void *ptr, float *val);
extern "C" void parameter_get_value(void *ptr, float *val);
extern "C" void parameter_set_lower(void *ptr, float *val);
extern "C" void parameter_get_lower(void *ptr, float *val);
extern "C" void parameter_set_upper(void *ptr, float *val);
extern "C" void parameter_get_upper(void *ptr, float *val);
extern "C" void parameter_set_opti(void *ptr, bool *val);
extern "C" void parameter_get_opti(void *ptr, bool *val);
extern "C" void parameter_set_sameas(void *ptr, int *val);
extern "C" void parameter_get_sameas(void *ptr, int *val);

CParameter::CParameter(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        parameter_alloc(&_ptr);
    }
}

CParameter::~CParameter() {
    if (_alloc) {
        parameter_dealloc(&_ptr);
    }
}

void CParameter::setValue(float v) {
    parameter_set_value(&_ptr, &v);
}

float CParameter::getValue() {
    float v;
    parameter_get_value(&_ptr, &v);
    return v;
}

void CParameter::setLower(float v) {
    parameter_set_lower(&_ptr, &v);
}

float CParameter::getLower() {
    float v;
    parameter_get_lower(&_ptr, &v);
    return v;
}

void CParameter::setUpper(float v) {
    parameter_set_upper(&_ptr, &v);
}

float CParameter::getUpper() {
    float v;
    parameter_get_upper(&_ptr, &v);
    return v;
}

void CParameter::setSameas(int v) {
    parameter_set_sameas(&_ptr, &v);
}

float CParameter::getSameas() {
    int v;
    parameter_get_sameas(&_ptr, &v);
    return v;
}

void CParameter::setOpti(bool v) {
    parameter_set_opti(&_ptr, &v);
}

bool CParameter::getOpti() {
    bool v;
    parameter_get_opti(&_ptr, &v);
    return v;
}

void init_parameter(nb::module_ &m) {
    nb::class_<CParameter>(m, "CParameter")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def_prop_rw("value",
            [](CParameter &t) { return t.getValue(); },
            [](CParameter &t, float v) { t.setValue(v); }
        )
        .def_prop_rw("lower",
            [](CParameter &t) { return t.getLower(); },
            [](CParameter &t, float v) { t.setLower(v); }
        )
        .def_prop_rw("upper",
            [](CParameter &t) { return t.getUpper(); },
            [](CParameter &t, float v) { t.setUpper(v); }
        )
        .def_prop_rw("opti",
            [](CParameter &t) { return t.getOpti(); },
            [](CParameter &t, bool v) { t.setOpti(v); }
        )
        .def_prop_rw("sameas",
            [](CParameter &t) { return t.getSameas(); },
            [](CParameter &t, int v) { t.setSameas(v); }
        );
}
