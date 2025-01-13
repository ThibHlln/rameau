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
#include "forecast_settings.h"
#include "datetime_f.h"
#include "helpers_timedelta.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void forecast_settings_alloc(void *ptr);
extern "C" void forecast_settings_dealloc(void *ptr);
extern "C" void forecast_settings_get_quantiles_output(void *ptr, bool *val);
extern "C" void forecast_settings_set_quantiles_output(void *ptr, bool *val);
extern "C" void forecast_settings_get_emission_date(void *ptr, void *ptr1);
extern "C" void forecast_settings_set_emission_date(void *ptr, void *ptr1);
extern "C" void forecast_settings_get_pumping_date(void *ptr, void *ptr1);
extern "C" void forecast_settings_set_pumping_date(void *ptr, void *ptr1);
extern "C" void forecast_settings_get_scope(void *ptr, int *val);
extern "C" void forecast_settings_set_scope(void *ptr, int *val);
extern "C" void forecast_settings_get_year_members_size(void *ptr, int *d);
extern "C" void forecast_settings_get_year_members(void *ptr, int *val, int *d);
extern "C" void forecast_settings_set_year_members(void *ptr, int *val, int *d);
extern "C" void forecast_settings_get_quantiles_size(void *ptr, int *d);
extern "C" void forecast_settings_get_quantiles(void *ptr, int *val, int *d);
extern "C" void forecast_settings_set_quantiles(void *ptr, int *val, int *d);
extern "C" void forecast_settings_get_correction_size(void *ptr, int* d);
extern "C" void forecast_settings_get_correction(void *ptr, void *ptr1, int* d);
extern "C" void forecast_settings_set_correction(void *ptr, void *ptr1, int* d);
extern "C" void forecast_settings_get_norain(void *ptr, bool *val);
extern "C" void forecast_settings_set_norain(void *ptr, bool *val);

CForecastSettings::CForecastSettings(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        forecast_settings_alloc(&_ptr);
    }
}

CForecastSettings::~CForecastSettings() {
    if (_alloc) {
        forecast_settings_dealloc(&_ptr);
    }
}

void CForecastSettings::setQuantilesOutput(bool &v) {
    forecast_settings_set_quantiles_output(&_ptr, &v);
}

bool CForecastSettings::getQuantilesOutput() {
    bool v;
    forecast_settings_get_quantiles_output(&_ptr, &v);
    return v;
}

void CForecastSettings::setEmissionDate(datetime &v) {
    CDatetime_f date_f(true);
    date_f.setDatetime(v);
    forecast_settings_set_emission_date(&_ptr, &date_f._ptr);
}

datetime CForecastSettings::getEmissionDate() {
    CDatetime_f date_f(false);
    forecast_settings_get_emission_date(&_ptr, &date_f._ptr);
    datetime date = date_f.getDatetime();
    return date;
}

void CForecastSettings::setPumpingDate(datetime &v) {
    CDatetime_f date_f(true);
    date_f.setDatetime(v);
    forecast_settings_set_pumping_date(&_ptr, &date_f._ptr);
}

datetime CForecastSettings::getPumpingDate() {
    CDatetime_f date_f(false);
    forecast_settings_get_pumping_date(&_ptr, &date_f._ptr);
    datetime date = date_f.getDatetime();
    return date;
}

void CForecastSettings::setScope(duration<int> &dt) {
    int v = duration_to_int(dt);
    forecast_settings_set_scope(&_ptr, &v);
}

duration<int> CForecastSettings::getScope() {
    int v;
    forecast_settings_get_scope(&_ptr, &v);
    duration dt = int_to_duration(v);
    return dt;
}

void CForecastSettings::setNoRain(bool &v) {
    forecast_settings_set_norain(&_ptr, &v);
}

bool CForecastSettings::getNoRain() {
    bool v;
    forecast_settings_get_norain(&_ptr, &v);
    return v;
}

void CForecastSettings::setYearMembers(IntVector &v) {
    int d = v.size();
    forecast_settings_set_year_members(&_ptr, v.data(), &d);
}

IntVector CForecastSettings::getYearMembers() {
    int d;
    forecast_settings_get_year_members_size(&_ptr, &d);
    IntVector v(d);
    forecast_settings_get_year_members(&_ptr, v.data(), &d);
    return v;
}

void CForecastSettings::setQuantiles(IntVector &v) {
    int d = v.size();
    forecast_settings_set_quantiles(&_ptr, v.data(), &d);
}

IntVector CForecastSettings::getQuantiles() {
    int d;
    forecast_settings_get_quantiles_size(&_ptr, &d);
    IntVector v(d);
    forecast_settings_get_quantiles(&_ptr, v.data(), &d);
    return v;
}

void CForecastSettings::setCorrection(std::string &s) {
    char* v = s.data();
    int d = s.size();
    forecast_settings_set_correction(&_ptr, v, &d);
}

std::string CForecastSettings::getCorrection() {
    int d;
    forecast_settings_get_correction_size(&_ptr, &d);
    char v[d + 1]; // Array of character
    std::string s; // C++ nanobind string
    forecast_settings_get_correction(&_ptr, v, &d);
    s = v; // Conversion 
    return s;
}

void init_forecast_settings(nb::module_ &m) {
    nb::class_<CForecastSettings>(m, "CForecastSettings")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getQuantilesOutput", &CForecastSettings::getQuantilesOutput)
        .def("setQuantilesOutput", &CForecastSettings::setQuantilesOutput)
        .def("getQuantiles", &CForecastSettings::getQuantiles)
        .def("setQuantiles", &CForecastSettings::setQuantiles)
        .def("getEmissionDate", &CForecastSettings::getEmissionDate)
        .def("setEmissionDate", &CForecastSettings::setEmissionDate)
        .def("getPumpingDate", &CForecastSettings::getPumpingDate)
        .def("setPumpingDate", &CForecastSettings::setPumpingDate)
        .def("getScope", &CForecastSettings::getScope)
        .def("setScope", &CForecastSettings::setScope)
        .def("getNoRain", &CForecastSettings::getNoRain)
        .def("setNoRain", &CForecastSettings::setNoRain)
        .def("getYearMembers", &CForecastSettings::getYearMembers)
        .def("setYearMembers", &CForecastSettings::setYearMembers)
        .def("getCorrection", &CForecastSettings::getCorrection)
        .def("setCorrection", &CForecastSettings::setCorrection);
}