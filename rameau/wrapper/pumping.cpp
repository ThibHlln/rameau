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
#include "pumping.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void pumping_alloc(void *ptr);
extern "C" void pumping_dealloc(void *ptr);
extern "C" void pumping_get_river(void *ptr, void *ptr1);
extern "C" void pumping_set_river(void *ptr, void *ptr1);
extern "C" void pumping_get_groundwater(void *ptr, void *ptr1);
extern "C" void pumping_set_groundwater(void *ptr, void *ptr1);

CPumping::CPumping(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        pumping_alloc(&_ptr);
    }
}

CPumping::~CPumping() {
    if (_alloc) {
        pumping_dealloc(&_ptr);
    }
}

void CPumping::setGroundwater(CPumpingReservoir &v) {
    pumping_set_groundwater(&_ptr, &v._ptr);
}

CPumpingReservoir CPumping::getGroundwater() {
    CPumpingReservoir v(false);
    pumping_get_groundwater(&_ptr, &v._ptr);
    return v;
}

void CPumping::setRiver(CPumpingReservoir &v) {
    pumping_set_river(&_ptr, &v._ptr);
}

CPumpingReservoir CPumping::getRiver() {
    CPumpingReservoir v(false);
    pumping_get_river(&_ptr, &v._ptr);
    return v;
}


void init_pumping(nb::module_ &m) {
    nb::class_<CPumping>(m, "CPumping")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getRiver", &CPumping::getRiver)
        .def("setRiver", &CPumping::setRiver)
        .def("getGroundwater", &CPumping::getGroundwater)
        .def("setGroundwater", &CPumping::setGroundwater);
}