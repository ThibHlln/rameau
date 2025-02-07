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
#include "groundwater.h"
#include <memory>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void groundwater_alloc(void *ptr);
extern "C" void groundwater_dealloc(void *ptr);
extern "C" void groundwater_get_baselevel(void *ptr, void *ptr1);
extern "C" void groundwater_set_baselevel(void *ptr, void *ptr1);
extern "C" void groundwater_get_observed_reservoir(void *ptr, int *val);
extern "C" void groundwater_set_observed_reservoir(void *ptr, int *val);
extern "C" void groundwater_get_weight(void *ptr, float *val);
extern "C" void groundwater_set_weight(void *ptr, float *val);
extern "C" void groundwater_get_reservoirs(void *ptr, void *ptr1, int *d);
extern "C" void groundwater_set_reservoirs(void *ptr, void *ptr1, int *d);
extern "C" void groundwater_get_reservoirs_size(void *ptr, int *d);
extern "C" void groundwater_get_storage(void *ptr, void *ptr1);
extern "C" void groundwater_set_storage(void *ptr, void *ptr1);
extern "C" void groundwater_get_obslim(void *ptr, float *val);
extern "C" void groundwater_set_obslim(void *ptr, float *val);

CGroundwater::CGroundwater(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        groundwater_alloc(&_ptr);
    }
}

CGroundwater::~CGroundwater() {
    if (_alloc) {
        groundwater_dealloc(&_ptr);
    }
}

void CGroundwater::setStorage(CStorage &v) {
    groundwater_set_storage(&_ptr, &v._ptr);
}

CStorage CGroundwater::getStorage() {
    CStorage v(false);
    groundwater_get_storage(&_ptr, &v._ptr);
    return v;
}

void CGroundwater::setBaseLevel(CParameter &v) {
    groundwater_set_baselevel(&_ptr, &v._ptr);
}

CParameter CGroundwater::getBaseLevel() {
    CParameter v(false);
    groundwater_get_baselevel(&_ptr, &v._ptr);
    return v;
}

void CGroundwater::setWeight(float &v) {
    groundwater_set_weight(&_ptr, &v);
}

float CGroundwater::getWeight() {
    float v;
    groundwater_get_weight(&_ptr, &v);
    return v;
}

void CGroundwater::setObslim(FloatArray2 &v) {
    groundwater_set_obslim(&_ptr, v.data());
}

FloatArray2 CGroundwater::getObslim() {
    FloatArray2 v;
    groundwater_get_obslim(&_ptr, v.data());
    return v;
}

void CGroundwater::setObservedReservoir(int &v) {
    groundwater_set_observed_reservoir(&_ptr, &v);
}

int CGroundwater::getObservedReservoir() {
    int v;
    groundwater_get_observed_reservoir(&_ptr, &v);
    return v;
}

void CGroundwater::setReservoirs(GwResVector &v) {
    std::vector<void*> p;
    p.reserve(v.size());

    for (auto &res : v) {
        p.push_back(res->_ptr);
    }

    int d = p.size();
    groundwater_set_reservoirs(&_ptr, p.data(), &d);
}

GwResVector CGroundwater::getReservoirs() {
    int d = 0;
    groundwater_get_reservoirs_size(&_ptr, &d);
    
    std::vector<void*> p(d);  // Remplace new[] / delete[]
    groundwater_get_reservoirs(&_ptr, p.data(), &d);

    GwResVector v;
    v.reserve(d);  // Optimisation pour éviter les allocations multiples

    for (void* ptr : p) {
        auto w = std::unique_ptr<CGroundwaterReservoir>(new CGroundwaterReservoir(false));  // Utilisation de unique_ptr si possible
        w->_ptr = ptr;
        v.push_back(w.release());  // Transfert de propriété
    }

    return v;
}

void init_groundwater(nb::module_ &m) {
    nb::class_<CGroundwater>(m, "CGroundwater")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getStorage", &CGroundwater::getStorage)
        .def("setStorage", &CGroundwater::setStorage)
        .def("getBaseLevel", &CGroundwater::getBaseLevel)
        .def("setBaseLevel", &CGroundwater::setBaseLevel)
        .def("getReservoirs", &CGroundwater::getReservoirs)
        .def("setReservoirs", &CGroundwater::setReservoirs)
        .def("getWeight", &CGroundwater::getWeight)
        .def("setWeight", &CGroundwater::setWeight)
        .def("getObslim", &CGroundwater::getObslim)
        .def("setObslim", &CGroundwater::setObslim)
        .def("getObservedReservoir", &CGroundwater::getObservedReservoir)
        .def("setObservedReservoir", &CGroundwater::setObservedReservoir);
}