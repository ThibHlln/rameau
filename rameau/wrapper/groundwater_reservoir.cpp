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
#include "groundwater_reservoir.h"
#include <iostream>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void groundwater_reservoir_alloc(void *ptr);
extern "C" void groundwater_reservoir_dealloc(void *ptr);
extern "C" void groundwater_reservoir_get_halflife_baseflow(void *ptr, void *ptr1);
extern "C" void groundwater_reservoir_set_halflife_baseflow(void *ptr, void *ptr1);
extern "C" void groundwater_reservoir_get_halflife_drainage(void *ptr, void *ptr1);
extern "C" void groundwater_reservoir_set_halflife_drainage(void *ptr, void *ptr1);
extern "C" void groundwater_reservoir_get_exchanges(void *ptr, void *ptr1);
extern "C" void groundwater_reservoir_set_exchanges(void *ptr, void *ptr1);
extern "C" void groundwater_reservoir_get_overflow(void *ptr, void *ptr1);
extern "C" void groundwater_reservoir_set_overflow(void *ptr, void *ptr1);
extern "C" void groundwater_reservoir_get_h(void *ptr, float *v);
extern "C" void groundwater_reservoir_set_h(void *ptr, float *v);
extern "C" void groundwater_reservoir_transfer(void *ptr, float *seepage, int *deltat, 
    float *baseflow, float *drainage, float *gw_overflow, float *exchanges);

CGroundwaterReservoir::CGroundwaterReservoir(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        groundwater_reservoir_alloc(&_ptr);
    }
}

CGroundwaterReservoir::~CGroundwaterReservoir() {
    if (_alloc) {
        groundwater_reservoir_dealloc(&_ptr);
    }
}

void CGroundwaterReservoir::setHalflifeBaseflow(CParameter &v) {
    groundwater_reservoir_set_halflife_baseflow(&_ptr, &v._ptr);
}

CParameter CGroundwaterReservoir::getHalflifeBaseflow() {
    CParameter v(false);
    groundwater_reservoir_get_halflife_baseflow(&_ptr, &v._ptr);
    return v;
}

void CGroundwaterReservoir::setHalflifeDrainage(CParameter &v) {
    groundwater_reservoir_set_halflife_drainage(&_ptr, &v._ptr);
}

CParameter CGroundwaterReservoir::getHalflifeDrainage() {
    CParameter v(false);
    groundwater_reservoir_get_halflife_drainage(&_ptr, &v._ptr);
    return v;
}

void CGroundwaterReservoir::setExchanges(CParameter &v) {
    groundwater_reservoir_set_exchanges(&_ptr, &v._ptr);
}

CParameter CGroundwaterReservoir::getExchanges() {
    CParameter v(false);
    groundwater_reservoir_get_exchanges(&_ptr, &v._ptr);
    return v;
}

void CGroundwaterReservoir::setOverflow(COverflow &v) {
    groundwater_reservoir_set_overflow(&_ptr, &v._ptr);
}

COverflow CGroundwaterReservoir::getOverflow() {
    COverflow v(false);
    groundwater_reservoir_get_overflow(&_ptr, &v._ptr);
    return v;
}

void CGroundwaterReservoir::setH(float v) {
    groundwater_reservoir_set_h(&_ptr, &v);
}

float CGroundwaterReservoir::getH() {
    float v;
    groundwater_reservoir_get_h(&_ptr, &v);
    return v;
}

nb::dict CGroundwaterReservoir::transfer(float seepage, int deltat) {
    float baseflow;
    float drainage;
    float gw_overflow;
    float exchanges;
    nb::dict res;
    groundwater_reservoir_transfer(&_ptr, &seepage, &deltat,
        &baseflow, &drainage, &gw_overflow, &exchanges);
    res["baseflow"] = baseflow;
    res["drainage"] = drainage;
    res["overflow"] = gw_overflow;
    res["exchanges"] = exchanges;
    return res;
}


void init_groundwater_reservoir(nb::module_ &m) {
    nb::class_<CGroundwaterReservoir>(m, "CGroundwaterReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getHalflifeBaseflow", &CGroundwaterReservoir::getHalflifeBaseflow)
        .def("setHalflifeBaseflow", &CGroundwaterReservoir::setHalflifeBaseflow)
        .def("getHalflifeDrainage", &CGroundwaterReservoir::getHalflifeDrainage)
        .def("setHalflifeDrainage", &CGroundwaterReservoir::setHalflifeDrainage)
        .def("getExchanges", &CGroundwaterReservoir::getExchanges)
        .def("setExchanges", &CGroundwaterReservoir::setExchanges)
        .def("getOverflow", &CGroundwaterReservoir::getOverflow)
        .def("setOverflow", &CGroundwaterReservoir::setOverflow)
        .def("getH", &CGroundwaterReservoir::getH)
        .def("setH", &CGroundwaterReservoir::setH)
        .def("transfer", &CGroundwaterReservoir::transfer);
}