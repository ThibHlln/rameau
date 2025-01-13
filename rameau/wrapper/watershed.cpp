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
#include "watershed.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void watershed_alloc(void *ptr);
extern "C" void watershed_dealloc(void *ptr);
extern "C" void watershed_get_forecast_correction(void *ptr, void *ptr1);
extern "C" void watershed_set_forecast_correction(void *ptr, void *ptr1);
extern "C" void watershed_get_river(void *ptr, void *ptr1);
extern "C" void watershed_set_river(void *ptr, void *ptr1);
extern "C" void watershed_get_correction(void *ptr, void *ptr1);
extern "C" void watershed_set_correction(void *ptr, void *ptr1);
extern "C" void watershed_get_thornthwaite_reservoir(void *ptr, void *ptr1);
extern "C" void watershed_set_thornthwaite_reservoir(void *ptr, void *ptr1);
extern "C" void watershed_get_progressive_reservoir(void *ptr, void *ptr1);
extern "C" void watershed_set_progressive_reservoir(void *ptr, void *ptr1);
extern "C" void watershed_get_transfer_reservoir(void *ptr, void *ptr1);
extern "C" void watershed_set_transfer_reservoir(void *ptr, void *ptr1);
extern "C" void watershed_get_snow_reservoir(void *ptr, void *ptr1);
extern "C" void watershed_set_snow_reservoir(void *ptr, void *ptr1);
extern "C" void watershed_get_pumping(void *ptr, void *ptr1);
extern "C" void watershed_set_pumping(void *ptr, void *ptr1);
extern "C" void watershed_get_groundwater(void *ptr, void *ptr1);
extern "C" void watershed_set_groundwater(void *ptr, void *ptr1);
extern "C" void watershed_get_meteo(void *ptr, void *ptr1);
extern "C" void watershed_set_meteo(void *ptr, void *ptr1);
extern "C" void watershed_get_name_size(void *ptr, int *d);
extern "C" void watershed_get_name(void *ptr, char *var, int *d);
extern "C" void watershed_set_name(void *ptr, char *var, int *d);
extern "C" void watershed_get_is_confluence(void *ptr, bool *val);
extern "C" void watershed_set_is_confluence(void *ptr, bool *val);
extern "C" void watershed_get_int(void *ptr, int *val, int *id);
extern "C" void watershed_get_float(void *ptr, float *val, int *id);


CWatershed::CWatershed(bool alloc) : _alloc {alloc} {
    if (_alloc) {
        watershed_alloc(&_ptr);
    }
}

CWatershed::~CWatershed() {
    if (_alloc) {
        watershed_dealloc(&_ptr);
    }
}

void CWatershed::setForecastCorrection(CForecastCorrection &v) {
    watershed_set_forecast_correction(&_ptr, &v._ptr);
}

CForecastCorrection CWatershed::getForecastCorrection() {
    CForecastCorrection v(false);
    watershed_get_forecast_correction(&_ptr, &v._ptr);
    return v;
}

void CWatershed::setRiver(CRiver &v) {
    watershed_set_river(&_ptr, &v._ptr);
}

CRiver CWatershed::getRiver() {
    CRiver v(false);
    watershed_get_river(&_ptr, &v._ptr);
    return v;
}

void CWatershed::setCorrection(CCorrection &v) {
    watershed_set_correction(&_ptr, &v._ptr);
}

CCorrection CWatershed::getCorrection() {
    CCorrection v(false);
    watershed_get_correction(&_ptr, &v._ptr);
    return v;
}

void CWatershed::setThornthwaiteReservoir(CThornthwaiteReservoir &v) {
    watershed_set_thornthwaite_reservoir(&_ptr, &v._ptr);
}

CThornthwaiteReservoir CWatershed::getThornthwaiteReservoir() {
    CThornthwaiteReservoir v(false);
    watershed_get_thornthwaite_reservoir(&_ptr, &v._ptr);
    return v;
}

void CWatershed::setProgressiveReservoir(CProgressiveReservoir &v) {
    watershed_set_progressive_reservoir(&_ptr, &v._ptr);
}

CProgressiveReservoir CWatershed::getProgressiveReservoir() {
    CProgressiveReservoir v(false);
    watershed_get_progressive_reservoir(&_ptr, &v._ptr);
    return v;
}

void CWatershed::setTransferReservoir(CTransferReservoir &v) {
    watershed_set_transfer_reservoir(&_ptr, &v._ptr);
}

CTransferReservoir CWatershed::getTransferReservoir() {
    CTransferReservoir v(false);
    watershed_get_transfer_reservoir(&_ptr, &v._ptr);
    return v;
}

void CWatershed::setSnowReservoir(CSnowReservoir &v) {
    watershed_set_snow_reservoir(&_ptr, &v._ptr);
}

CSnowReservoir CWatershed::getSnowReservoir() {
    CSnowReservoir v(false);
    watershed_get_snow_reservoir(&_ptr, &v._ptr);
    return v;
}

void CWatershed::setPumping(CPumping &v) {
    watershed_set_pumping(&_ptr, &v._ptr);
}

CPumping CWatershed::getPumping() {
    CPumping v(false);
    watershed_get_pumping(&_ptr, &v._ptr);
    return v;
}

void CWatershed::setGroundwater(CGroundwater &v) {
    watershed_set_groundwater(&_ptr, &v._ptr);
}

CGroundwater CWatershed::getGroundwater() {
    CGroundwater v(false);
    watershed_get_groundwater(&_ptr, &v._ptr);
    return v;
}

void CWatershed::setMeteo(CMeteo &v) {
    watershed_set_meteo(&_ptr, &v._ptr);
}

CMeteo CWatershed::getMeteo() {
    CMeteo v(false);
    watershed_get_meteo(&_ptr, &v._ptr);
    return v;
}

void CWatershed::setIsConfluence(bool &v) {
    watershed_set_is_confluence(&_ptr, &v);
}

bool CWatershed::getIsConfluence() {
    bool v;
    watershed_get_is_confluence(&_ptr, &v);
    return v;
}

int CWatershed::getInt(int &id) {
    int v;
    watershed_get_int(&_ptr, &v, &id);
    return v;
}

void CWatershed::setName(std::string &s) {
    char* v = s.data();
    int d = s.size();
    watershed_set_name(&_ptr, v, &d);
}

std::string CWatershed::getName() {
    int d;
    watershed_get_name_size(&_ptr, &d);
    char v[d + 1]; // Array of character
    std::string s; // C++ nanobind string
    watershed_get_name(&_ptr, v, &d);
    s = v;
    return s;
}

void init_watershed(nb::module_ &m) {
    nb::class_<CWatershed>(m, "CWatershed")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getRiver", &CWatershed::getRiver)
        .def("setRiver", &CWatershed::setRiver)
        .def("getForecastCorrection", &CWatershed::getForecastCorrection)
        .def("setForecastCorrection", &CWatershed::setForecastCorrection)
        .def("getCorrection", &CWatershed::getCorrection)
        .def("setCorrection", &CWatershed::setCorrection)
        .def("getThornthwaiteReservoir", &CWatershed::getThornthwaiteReservoir)
        .def("setThornthwaiteReservoir", &CWatershed::setThornthwaiteReservoir)
        .def("getProgressiveReservoir", &CWatershed::getProgressiveReservoir)
        .def("setProgressiveReservoir", &CWatershed::setProgressiveReservoir)
        .def("getTransferReservoir", &CWatershed::getTransferReservoir)
        .def("setTransferReservoir", &CWatershed::setTransferReservoir)
        .def("getSnowReservoir", &CWatershed::getSnowReservoir)
        .def("setSnowReservoir", &CWatershed::setSnowReservoir)
        .def("getPumping", &CWatershed::getPumping)
        .def("setPumping", &CWatershed::setPumping)
        .def("getGroundwater", &CWatershed::getGroundwater)
        .def("setGroundwater", &CWatershed::setGroundwater)
        .def("getMeteo", &CWatershed::getMeteo)
        .def("setMeteo", &CWatershed::setMeteo)
        .def("getName", &CWatershed::getName)
        .def("setName", &CWatershed::setName)
        .def("getIsConfluence", &CWatershed::getIsConfluence)
        .def("setIsConfluence", &CWatershed::setIsConfluence)
        .def("getInt", &CWatershed::getInt);
}