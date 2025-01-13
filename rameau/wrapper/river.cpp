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
#include "river.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void river_alloc(void *ptr);
extern "C" void river_dealloc(void *ptr);
extern "C" void river_get_area(void *ptr, void *ptr1);
extern "C" void river_set_area(void *ptr, void *ptr1);
extern "C" void river_get_minimum_riverflow(void *ptr, void *ptr1);
extern "C" void river_set_minimum_riverflow(void *ptr, void *ptr1);
extern "C" void river_get_concentration(void *ptr, void *ptr1);
extern "C" void river_set_concentration(void *ptr, void *ptr1);
extern "C" void river_get_propagation(void *ptr, void *ptr1);
extern "C" void river_set_propagation(void *ptr, void *ptr1);
extern "C" void river_get_float(void *ptr, float *val, int* id);
extern "C" void river_set_float(void *ptr, float *val, int* id);
extern "C" void river_get_obslim(void *ptr, float *val);
extern "C" void river_set_obslim(void *ptr, float *val);

CRiver::CRiver(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        river_alloc(&_ptr);
    }
}

CRiver::~CRiver() {
    if (_alloc) {
        river_dealloc(&_ptr);
    }
}

void CRiver::setArea(CParameter &v) {
    river_set_area(&_ptr, &v._ptr);
}

CParameter CRiver::getArea() {
    CParameter v(false);
    river_get_area(&_ptr, &v._ptr);
    return v;
}

void CRiver::setMinimumRiverflow(CParameter &v) {
    river_set_minimum_riverflow(&_ptr, &v._ptr);
}

CParameter CRiver::getMinimumRiverflow() {
    CParameter v(false);
    river_get_minimum_riverflow(&_ptr, &v._ptr);
    return v;
}

void CRiver::setConcentrationTime(CParameter &v) {
    river_set_concentration(&_ptr, &v._ptr);
}

CParameter CRiver::getConcentrationTime() {
    CParameter v(false);
    river_get_concentration(&_ptr, &v._ptr);
    return v;
}

void CRiver::setPropagationTime(CParameter &v) {
    river_set_propagation(&_ptr, &v._ptr);
}

CParameter CRiver::getPropagationTime() {
    CParameter v(false);
    river_get_propagation(&_ptr, &v._ptr);
    return v;
}

void CRiver::setFloat(float &v, int &d) {
    river_set_float(&_ptr, &v, &d);
}

float CRiver::getFloat(int &d) {
    float v;
    river_get_float(&_ptr, &v, &d);
    return v;
}

void CRiver::setObslim(FloatArray2 &v) {
    river_set_obslim(&_ptr, v.data());
}

FloatArray2 CRiver::getObslim() {
    FloatArray2 v;
    river_get_obslim(&_ptr, v.data());
    return v;
}

void init_river(nb::module_ &m) {
    nb::class_<CRiver>(m, "CRiver")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getArea", &CRiver::getArea)
        .def("setArea", &CRiver::setArea)
        .def("getMinimumRiverflow", &CRiver::getMinimumRiverflow)
        .def("setMinimumRiverflow", &CRiver::setMinimumRiverflow)
        .def("getConcentrationTime", &CRiver::getConcentrationTime)
        .def("setConcentrationTime", &CRiver::setConcentrationTime)
        .def("getPropagationTime", &CRiver::getPropagationTime)
        .def("setPropagationTime", &CRiver::setPropagationTime)
        .def("getFloat", &CRiver::getFloat)
        .def("setFloat", &CRiver::setFloat)
        .def("getObslim", &CRiver::getObslim)
        .def("setObslim", &CRiver::setObslim);
}