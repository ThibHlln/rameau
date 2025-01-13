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
#include "progressive_reservoir.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void edijatno_reservoir_alloc(void *ptr);
extern "C" void edijatno_reservoir_dealloc(void *ptr);
extern "C" void edijatno_reservoir_get_capacity(void *ptr, void *ptr1);
extern "C" void edijatno_reservoir_set_capacity(void *ptr, void *ptr1);
extern "C" void edijatno_reservoir_get_pet_decrease(void *ptr, bool *v);
extern "C" void edijatno_reservoir_set_pet_decrease(void *ptr, bool *v);
extern "C" void edijatno_reservoir_get_sw(void *ptr, float *v);
extern "C" void edijatno_reservoir_set_sw(void *ptr, float *v);
extern "C" void edijatno_reservoir_production(void *ptr, float *rain, float *pet, float *runoff, float *aet, float *upet);

CProgressiveReservoir::CProgressiveReservoir(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        edijatno_reservoir_alloc(&_ptr);
    }
}

CProgressiveReservoir::~CProgressiveReservoir() {
    if (_alloc) {
        edijatno_reservoir_dealloc(&_ptr);
    }
}

void CProgressiveReservoir::setSoilMoistureStorage(float v) {
    edijatno_reservoir_set_sw(&_ptr, &v);
}

float CProgressiveReservoir::getSoilMoistureStorage() {
    float v;
    edijatno_reservoir_get_sw(&_ptr, &v);
    return v;
}

void CProgressiveReservoir::setCapacity(CParameter &v) {
    edijatno_reservoir_set_capacity(&_ptr, &v._ptr);
}

CParameter CProgressiveReservoir::getCapacity() {
    CParameter v(false);
    edijatno_reservoir_get_capacity(&_ptr, &v._ptr);
    return v;
}

void CProgressiveReservoir::setPetDecrease(bool &v) {
    edijatno_reservoir_set_pet_decrease(&_ptr, &v);
}

bool CProgressiveReservoir::getPetDecrease() {
    bool v;
    edijatno_reservoir_get_pet_decrease(&_ptr, &v);
    return v;
}

nb::dict CProgressiveReservoir::production(float rain, float pet) {
    float runoff;
    float aet;
    float upet;
    nb::dict res;
    edijatno_reservoir_production(&_ptr, &rain, &pet, &runoff, &aet, &upet);
    res["effective_rainfall"] = runoff;
    res["aet"] = aet;
    res["unsatisfied_pet"] = upet;
    return res;
}

void init_progressive_reservoir(nb::module_ &m) {
    nb::class_<CProgressiveReservoir>(m, "CProgressiveReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getCapacity", &CProgressiveReservoir::getCapacity)
        .def("setCapacity", &CProgressiveReservoir::setCapacity)
        .def("getPetDecrease", &CProgressiveReservoir::getPetDecrease)
        .def("setPetDecrease", &CProgressiveReservoir::setPetDecrease)
        .def("production", &CProgressiveReservoir::production)
        .def("getSoilMoistureStorage", &CProgressiveReservoir::getSoilMoistureStorage)
        .def("setSoilMoistureStorage", &CProgressiveReservoir::setSoilMoistureStorage);
}