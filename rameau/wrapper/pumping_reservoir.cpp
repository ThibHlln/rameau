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
#include "pumping_reservoir.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void pumping_reservoir_alloc(void *ptr);
extern "C" void pumping_reservoir_dealloc(void *ptr);
extern "C" void pumping_reservoir_get_halflife_rise(void *ptr, void *ptr1);
extern "C" void pumping_reservoir_set_halflife_rise(void *ptr, void *ptr1);
extern "C" void pumping_reservoir_get_halflife_fall(void *ptr, void *ptr1);
extern "C" void pumping_reservoir_set_halflife_fall(void *ptr, void *ptr1);
extern "C" void pumping_reservoir_get_coefficient(void *ptr, void *ptr1);
extern "C" void pumping_reservoir_set_coefficient(void *ptr, void *ptr1);

CPumpingReservoir::CPumpingReservoir(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        pumping_reservoir_alloc(&_ptr);
    }
}

CPumpingReservoir::~CPumpingReservoir() {
    if (_alloc) {
        pumping_reservoir_dealloc(&_ptr);
    }
}

void CPumpingReservoir::setHalflifeRise(CParameter &v) {
    pumping_reservoir_set_halflife_rise(&_ptr, &v._ptr);
}

CParameter CPumpingReservoir::getHalflifeRise() {
    CParameter v(false);
    pumping_reservoir_get_halflife_rise(&_ptr, &v._ptr);
    return v;
}

void CPumpingReservoir::setHalflifeFall(CParameter &v) {
    pumping_reservoir_set_halflife_fall(&_ptr, &v._ptr);
}

CParameter CPumpingReservoir::getHalflifeFall() {
    CParameter v(false);
    pumping_reservoir_get_halflife_fall(&_ptr, &v._ptr);
    return v;
}

void CPumpingReservoir::setCoefficient(CParameter &v) {
    pumping_reservoir_set_coefficient(&_ptr, &v._ptr);
}

CParameter CPumpingReservoir::getCoefficient() {
    CParameter v(false);
    pumping_reservoir_get_coefficient(&_ptr, &v._ptr);
    return v;
}

void init_pumping_reservoir(nb::module_ &m) {
    nb::class_<CPumpingReservoir>(m, "CPumpingReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getCoefficient", &CPumpingReservoir::getCoefficient)
        .def("setCoefficient", &CPumpingReservoir::setCoefficient)
        .def("getHalflifeRise", &CPumpingReservoir::getHalflifeRise)
        .def("setHalflifeRise", &CPumpingReservoir::setHalflifeRise)
        .def("getHalflifeFall", &CPumpingReservoir::getHalflifeFall)
        .def("setHalflifeFall", &CPumpingReservoir::setHalflifeFall)
        .def("getCoefficient", &CPumpingReservoir::getCoefficient)
        .def("setCoefficient", &CPumpingReservoir::setCoefficient);
}