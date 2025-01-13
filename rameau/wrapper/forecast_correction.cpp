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
#include "forecast_correction.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void forecast_correction_alloc(void *ptr);
extern "C" void forecast_correction_dealloc(void *ptr);
extern "C" void forecast_correction_get_da_priority(void *ptr, char *v);
extern "C" void forecast_correction_set_da_priority(void *ptr, char *v);
extern "C" void forecast_correction_set_river(void *ptr, void *ptr1);
extern "C" void forecast_correction_get_river(void *ptr, void *ptr1);
extern "C" void forecast_correction_set_groundwater(void *ptr, void *ptr1);
extern "C" void forecast_correction_get_groundwater(void *ptr, void *ptr1);

CForecastCorrection::CForecastCorrection(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        forecast_correction_alloc(&_ptr);
    }
}

CForecastCorrection::~CForecastCorrection() {
    if (_alloc) {
        forecast_correction_dealloc(&_ptr);
    }
}

void CForecastCorrection::setDAPriority(std::string &s) {
    char* v = s.data();
    forecast_correction_set_da_priority(&_ptr, v);
}

std::string CForecastCorrection::getDAPriority() {
    char v[21]; // Array of character
    std::string s; // C++ nanobind string
    forecast_correction_get_da_priority(&_ptr, v);
    s = v; // Conversion 
    return s;
}

void CForecastCorrection::setRiver(CForecastParameter &v) {
    forecast_correction_set_river(&_ptr, &v._ptr);
}

CForecastParameter CForecastCorrection::getRiver() {
    CForecastParameter v(false);
    forecast_correction_get_river(&_ptr, &v._ptr);
    return v;
}

void CForecastCorrection::setGroundwater(CForecastParameter &v) {
    forecast_correction_set_groundwater(&_ptr, &v._ptr);
}

CForecastParameter CForecastCorrection::getGroundwater() {
    CForecastParameter v(false);
    forecast_correction_get_groundwater(&_ptr, &v._ptr);
    return v;
}


void init_forecast_correction(nb::module_ &m) {
    nb::class_<CForecastCorrection>(m, "CForecastCorrection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getDAPriority", &CForecastCorrection::getDAPriority)
        .def("setDAPriority", &CForecastCorrection::setDAPriority)
        .def("getRiver", &CForecastCorrection::getRiver)
        .def("setRiver", &CForecastCorrection::setRiver)
        .def("getGroundwater", &CForecastCorrection::getGroundwater)
        .def("setGroundwater", &CForecastCorrection::setGroundwater);
}
