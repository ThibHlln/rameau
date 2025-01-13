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
#include "meteo.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void meteo_alloc(void *ptr);
extern "C" void meteo_dealloc(void *ptr);
extern "C" void meteo_get_zones_size(void *ptr, int *d);
extern "C" void meteo_get_zones(void *ptr, int *val, int *d);
extern "C" void meteo_set_zones(void *ptr, int *val, int *d);
extern "C" void meteo_get_weights_size(void *ptr, int *d);
extern "C" void meteo_get_weights(void *ptr, float *val, int *d);
extern "C" void meteo_set_weights(void *ptr, float *val, int *d);

CMeteo::CMeteo(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        meteo_alloc(&_ptr);
    }
}

CMeteo::~CMeteo() {
    if (_alloc) {
        meteo_dealloc(&_ptr);
    }
}

void CMeteo::setColumns(IntVector &v) {
    int d = v.size();
    meteo_set_zones(&_ptr, v.data(), &d);
}

IntVector CMeteo::getColumns() {
    int d;
    meteo_get_zones_size(&_ptr, &d);
    IntVector v(d);
    meteo_get_zones(&_ptr, v.data(), &d);
    return v;
}

void CMeteo::setWeights(FloatVector &v) {
    int d = v.size();
    meteo_set_weights(&_ptr, v.data(), &d);
}

FloatVector CMeteo::getWeights() {
    int d;
    meteo_get_weights_size(&_ptr, &d);
    FloatVector v(d);
    meteo_get_weights(&_ptr, v.data(), &d);
    return v;
}

void init_meteo(nb::module_ &m) {
    nb::class_<CMeteo>(m, "CMeteo")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getColumns", &CMeteo::getColumns)
        .def("setColumns", &CMeteo::setColumns)
        .def("getWeights", &CMeteo::getWeights)
        .def("setWeights", &CMeteo::setWeights);
}