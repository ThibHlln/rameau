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

COverflow::COverflow(bool alloc) : _alloc { alloc} {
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
        .def("getThreshold", &COverflow::getThreshold)
        .def("setThreshold", &COverflow::setThreshold)
        .def("getHalflife", &COverflow::getHalflife)
        .def("setHalflife", &COverflow::setHalflife)
        .def("getLoss", &COverflow::getLoss)
        .def("setLoss", &COverflow::setLoss);
}