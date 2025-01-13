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
#include "snow_correction.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void snow_correction_alloc(void *ptr);
extern "C" void snow_correction_dealloc(void *ptr);
extern "C" void snow_correction_get_rainfall(void *ptr, void *ptr1);
extern "C" void snow_correction_set_rainfall(void *ptr, void *ptr1);
extern "C" void snow_correction_get_pet(void *ptr, void *ptr1);
extern "C" void snow_correction_set_pet(void *ptr, void *ptr1);
extern "C" void snow_correction_get_temperature(void *ptr, void *ptr1);
extern "C" void snow_correction_set_temperature(void *ptr, void *ptr1);

CSnowCorrection::CSnowCorrection(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        snow_correction_alloc(&_ptr);
    }
}

CSnowCorrection::~CSnowCorrection() {
    if (_alloc) {
        snow_correction_dealloc(&_ptr);
    }
}

void CSnowCorrection::setTemperature(CParameter &v) {
    snow_correction_set_temperature(&_ptr, &v._ptr);
}

CParameter CSnowCorrection::getTemperature() {
    CParameter v(false);
    snow_correction_get_temperature(&_ptr, &v._ptr);
    return v;
}

void CSnowCorrection::setRainfall(CParameter &v) {
    snow_correction_set_rainfall(&_ptr, &v._ptr);
}

CParameter CSnowCorrection::getRainfall() {
    CParameter v(false);
    snow_correction_get_rainfall(&_ptr, &v._ptr);
    return v;
}

void CSnowCorrection::setPet(CParameter &v) {
    snow_correction_set_pet(&_ptr, &v._ptr);
}

CParameter CSnowCorrection::getPet() {
    CParameter v(false);
    snow_correction_get_pet(&_ptr, &v._ptr);
    return v;
}

void init_snow_correction(nb::module_ &m) {
    nb::class_<CSnowCorrection>(m, "CSnowCorrection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getTemperature", &CSnowCorrection::getTemperature)
        .def("setTemperature", &CSnowCorrection::setTemperature)
        .def("getPET", &CSnowCorrection::getPet)
        .def("setPET", &CSnowCorrection::setPet)
        .def("getRainfall", &CSnowCorrection::getRainfall)
        .def("setRainfall", &CSnowCorrection::setRainfall);
}