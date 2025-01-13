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
#include "snow_reservoir.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void snow_reservoir_alloc(void *ptr);
extern "C" void snow_reservoir_dealloc(void *ptr);
extern "C" void snow_reservoir_get_retention(void *ptr, void *ptr1);
extern "C" void snow_reservoir_set_retention(void *ptr, void *ptr1);
extern "C" void snow_reservoir_get_melting(void *ptr, void *ptr1);
extern "C" void snow_reservoir_set_melting(void *ptr, void *ptr1);
extern "C" void snow_reservoir_get_degree_day(void *ptr, void *ptr1);
extern "C" void snow_reservoir_set_degree_day(void *ptr, void *ptr1);
extern "C" void snow_reservoir_get_correction(void *ptr, void *ptr1);
extern "C" void snow_reservoir_set_correction(void *ptr, void *ptr1);
extern "C" void snow_reservoir_get_h(void *ptr, float *v);
extern "C" void snow_reservoir_set_h(void *ptr, float *v);
extern "C" void snow_reservoir_get_r(void *ptr, float *v);
extern "C" void snow_reservoir_set_r(void *ptr, float *v);
extern "C" void snow_reservoir_production(
    void *ptr, float *rain, float *pet,
    float* snow, float* temp, int* deltat, float* soilmelt,
    float* snowmelt, float* runoff, float *aet, float *upet
);

CSnowReservoir::CSnowReservoir(bool alloc) : _alloc { alloc}  {
    if (_alloc) {
        snow_reservoir_alloc(&_ptr);
    }
}

CSnowReservoir::~CSnowReservoir() {
    if (_alloc) {
        snow_reservoir_dealloc(&_ptr);
    }
}

void CSnowReservoir::setRetention(CParameter &v) {
    snow_reservoir_set_retention(&_ptr, &v._ptr);
}

CParameter CSnowReservoir::getRetention() {
    CParameter v(false);
    snow_reservoir_get_retention(&_ptr, &v._ptr);
    return v;
}

void CSnowReservoir::setMelting(CParameter &v) {
    snow_reservoir_set_melting(&_ptr, &v._ptr);
}

CParameter CSnowReservoir::getMelting() {
    CParameter v(false);
    snow_reservoir_get_melting(&_ptr, &v._ptr);
    return v;
}

void CSnowReservoir::setDegreeDay(CDegreeDay &v) {
    snow_reservoir_set_degree_day(&_ptr, &v._ptr);
}

CDegreeDay CSnowReservoir::getDegreeDay() {
    CDegreeDay v(false);
    snow_reservoir_get_degree_day(&_ptr, &v._ptr);
    return v;
}

void CSnowReservoir::setSnowCorrection(CSnowCorrection &v) {
    snow_reservoir_set_correction(&_ptr, &v._ptr);
}

CSnowCorrection CSnowReservoir::getSnowCorrection() {
    CSnowCorrection v(false);
    snow_reservoir_get_correction(&_ptr, &v._ptr);
    return v;
}

void CSnowReservoir::setSnowDepth(float v) {
    snow_reservoir_set_h(&_ptr, &v);
}

float CSnowReservoir::getSnowDepth() {
    float v;
    snow_reservoir_get_h(&_ptr, &v);
    return v;
}

void CSnowReservoir::setWaterRetention(float v) {
    snow_reservoir_set_r(&_ptr, &v);
}

float CSnowReservoir::getWaterRetention() {
    float v;
    snow_reservoir_get_r(&_ptr, &v);
    return v;
}

nb::dict CSnowReservoir::production(float rain, float pet, float snow,
    float temp, int deltat) {
    float soilmelt;
    float snowmelt;
    float runoff;
    float aet;
    float upet;
    nb::dict res;
    snow_reservoir_production(&_ptr, &rain, &pet, &snow, &temp, &deltat,
        &soilmelt, &snowmelt, &runoff, &aet, &upet);
    res["snow_melt_to_soil"] = soilmelt;
    res["snow_melt"] = snowmelt;
    res["runoff"] = runoff;
    res["aet"] = aet;
    res["upet"] = upet;
    return res;
}


void init_snow_reservoir(nb::module_ &m) {
    nb::class_<CSnowReservoir>(m, "CSnowReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getMelting", &CSnowReservoir::getMelting)
        .def("setMelting", &CSnowReservoir::setMelting)
        .def("getRetention", &CSnowReservoir::getRetention)
        .def("setRetention", &CSnowReservoir::setRetention)
        .def("getDegreeDay", &CSnowReservoir::getDegreeDay)
        .def("setDegreeDay", &CSnowReservoir::setDegreeDay)
        .def("getSnowCorrection", &CSnowReservoir::getSnowCorrection)
        .def("setSnowCorrection", &CSnowReservoir::setSnowCorrection)
        .def("production", &CSnowReservoir::production)
        .def("getSnowDepth", &CSnowReservoir::getSnowDepth)
        .def("setSnowDepth", &CSnowReservoir::setSnowDepth)
        .def("getWaterRetention", &CSnowReservoir::getWaterRetention)
        .def("setWaterRetention", &CSnowReservoir::setWaterRetention);
}