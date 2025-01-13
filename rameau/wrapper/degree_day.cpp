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
#include "degree_day.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void degree_day_alloc(void *ptr);
extern "C" void degree_day_dealloc(void *ptr);
extern "C" void degree_day_get_coefficient(void *ptr, void *ptr1);
extern "C" void degree_day_set_coefficient(void *ptr, void *ptr1);
extern "C" void degree_day_get_temperature(void *ptr, void *ptr1);
extern "C" void degree_day_set_temperature(void *ptr, void *ptr1);

CDegreeDay::CDegreeDay(bool alloc) : _alloc {alloc} {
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
        .def("getTemperature", &CDegreeDay::getTemperature)
        .def("setTemperature", &CDegreeDay::setTemperature)
        .def("getCoefficient", &CDegreeDay::getCoefficient)
        .def("setCoefficient", &CDegreeDay::setCoefficient);
}