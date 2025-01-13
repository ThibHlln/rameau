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

CCorrection::CCorrection(bool alloc) : _alloc {alloc} {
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

void CCorrection::setPet(CParameter &v) {
    correction_set_pet(&_ptr, &v._ptr);
}

CParameter CCorrection::getPet() {
    CParameter v(false);
    correction_get_pet(&_ptr, &v._ptr);
    return v;
}

void CCorrection::setRainfall(CParameter &v) {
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
        .def("getArea", &CCorrection::getArea)
        .def("setArea", &CCorrection::setArea)
        .def("getRainfall", &CCorrection::getRainfall)
        .def("setRainfall", &CCorrection::setRainfall)
        .def("getPet", &CCorrection::getPet)
        .def("setPet", &CCorrection::setPet);
}