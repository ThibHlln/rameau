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
#include "optimization_settings.h"
#include "datetime_f.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void optimization_settings_alloc(void *ptr);
extern "C" void optimization_settings_dealloc(void *ptr);
extern "C" void optimization_settings_get_starting_date(void *ptr, void *ptr1);
extern "C" void optimization_settings_set_starting_date(void *ptr, void *ptr1);
extern "C" void optimization_settings_get_ending_date(void *ptr, void *ptr1);
extern "C" void optimization_settings_set_ending_date(void *ptr, void *ptr1);
extern "C" void optimization_settings_get_transformation_size(void *ptr, int* d);
extern "C" void optimization_settings_get_transformation(void *ptr, void *ptr1, int* d);
extern "C" void optimization_settings_set_transformation(void *ptr, void *ptr1, int* d);
extern "C" void optimization_settings_get_method_size(void *ptr, int* d);
extern "C" void optimization_settings_get_method(void *ptr, void *ptr1, int* d);
extern "C" void optimization_settings_set_method(void *ptr, void *ptr1, int* d);
extern "C" void optimization_settings_get_objective_function_size(void *ptr, int* d);
extern "C" void optimization_settings_get_objective_function(void *ptr, void *ptr1, int* d);
extern "C" void optimization_settings_set_objective_function(void *ptr, void *ptr1, int* d);
extern "C" void optimization_settings_get_maxit(void *ptr, int *val);
extern "C" void optimization_settings_set_maxit(void *ptr, int *val);
extern "C" void optimization_settings_get_verbose(void *ptr, bool *val);
extern "C" void optimization_settings_set_verbose(void *ptr, bool *val);
extern "C" void optimization_settings_get_selected_watersheds_size(void *ptr, int *d);
extern "C" void optimization_settings_get_selected_watersheds(void *ptr, int *val, int *d);
extern "C" void optimization_settings_set_selected_watersheds(void *ptr, int *val, int *d);

COptimizationSettings::COptimizationSettings(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        optimization_settings_alloc(&_ptr);
    }
}

COptimizationSettings::~COptimizationSettings() {
    if (_alloc) {
        optimization_settings_dealloc(&_ptr);
    }
}

void COptimizationSettings::setStartingDate(datetime &v) {
    CDatetime_f date_f(true);
    date_f.setDatetime(v);
    optimization_settings_set_starting_date(&_ptr, &date_f._ptr);
}

datetime COptimizationSettings::getStartingDate() {
    CDatetime_f date_f(false);
    optimization_settings_get_starting_date(&_ptr, &date_f._ptr);
    datetime date = date_f.getDatetime();
    return date;
}

void COptimizationSettings::setEndingDate(datetime &v) {
    CDatetime_f date_f(true);
    date_f.setDatetime(v);
    optimization_settings_set_ending_date(&_ptr, &date_f._ptr);
}

datetime COptimizationSettings::getEndingDate() {
    CDatetime_f date_f(false);
    optimization_settings_get_ending_date(&_ptr, &date_f._ptr);
    datetime date = date_f.getDatetime();
    return date;
}

void COptimizationSettings::setTransformation(std::string &s) {
    char* v = s.data();
    int d = s.size();
    optimization_settings_set_transformation(&_ptr, v, &d);
}

std::string COptimizationSettings::getTransformation() {
    int d;
    optimization_settings_get_transformation_size(&_ptr, &d);
    char v[d + 1]; // Array of character
    std::string s; // C++ nanobind string
    optimization_settings_get_transformation(&_ptr, v, &d);
    s = v; // Conversion 
    return s;
}

void COptimizationSettings::setMethod(std::string &s) {
    char* v = s.data();
    int d = s.size();
    optimization_settings_set_method(&_ptr, v, &d);
}

std::string COptimizationSettings::getMethod() {
    int d;
    optimization_settings_get_method_size(&_ptr, &d);
    char v[d + 1]; // Array of character
    std::string s; // C++ nanobind string
    optimization_settings_get_method(&_ptr, v, &d);
    s = v; // Conversion 
    return s;
}

void COptimizationSettings::setObjectiveFunction(std::string &s) {
    char* v = s.data();
    int d = s.size();
    optimization_settings_set_objective_function(&_ptr, v, &d);
}

std::string COptimizationSettings::getObjectiveFunction() {
    int d;
    optimization_settings_get_objective_function_size(&_ptr, &d);
    char v[d + 1]; // Array of character
    std::string s; // C++ nanobind string
    optimization_settings_get_objective_function(&_ptr, v, &d);
    s = v; // Conversion 
    return s;
}

void COptimizationSettings::setSelectedWatersheds(IntVector &v) {
    int d = v.size();
    optimization_settings_set_selected_watersheds(&_ptr, v.data(), &d);
}

IntVector COptimizationSettings::getSelectedWatersheds() {
    int d;
    optimization_settings_get_selected_watersheds_size(&_ptr, &d);
    IntVector v(d);
    optimization_settings_get_selected_watersheds(&_ptr, v.data(), &d);
    return v;
}

void COptimizationSettings::setMaxit(int &v) {
    optimization_settings_set_maxit(&_ptr, &v);
}

int COptimizationSettings::getMaxit() {
    int d;
    optimization_settings_get_maxit(&_ptr, &d);
    return d;
}

void COptimizationSettings::setVerbose(bool &v) {
    optimization_settings_set_verbose(&_ptr, &v);
}

bool COptimizationSettings::getVerbose() {
    bool d;
    optimization_settings_get_verbose(&_ptr, &d);
    return d;
}


void init_optimization_settings(nb::module_ &m) {
    nb::class_<COptimizationSettings>(m, "COptimizationSettings")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getStartingDate", &COptimizationSettings::getStartingDate)
        .def("setStartingDate", &COptimizationSettings::setStartingDate)
        .def("getEndingDate", &COptimizationSettings::getEndingDate)
        .def("setEndingDate", &COptimizationSettings::setEndingDate)
        .def("getTransformation", &COptimizationSettings::getTransformation)
        .def("setTransformation", &COptimizationSettings::setTransformation)
        .def("getMethod", &COptimizationSettings::getMethod)
        .def("setMethod", &COptimizationSettings::setMethod)
        .def("getObjectiveFunction", &COptimizationSettings::getObjectiveFunction)
        .def("setObjectiveFunction", &COptimizationSettings::setObjectiveFunction)
        .def("getMaxit", &COptimizationSettings::getMaxit)
        .def("setMaxit", &COptimizationSettings::setMaxit)
        .def("getVerbose", &COptimizationSettings::getVerbose)
        .def("setVerbose", &COptimizationSettings::setVerbose)
        .def("getSelectedWatersheds", &COptimizationSettings::getSelectedWatersheds)
        .def("setSelectedWatersheds", &COptimizationSettings::setSelectedWatersheds);
}