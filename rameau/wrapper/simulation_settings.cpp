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
#include "simulation_settings.h"
#include "datetime_f.h"
#include <iostream>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void simulation_settings_alloc(void *ptr);
extern "C" void simulation_settings_dealloc(void *ptr);
extern "C" void simulation_settings_get_starting_date(void *ptr, void *ptr1);
extern "C" void simulation_settings_set_starting_date(void *ptr, void *ptr1);
extern "C" void simulation_settings_set_spinup_settings(void *ptr, void *ptr1);
extern "C" void simulation_settings_get_spinup_settings(void *ptr, void *ptr1);
extern "C" void simulation_settings_get_name_size(void *ptr, int * d);
extern "C" void simulation_settings_get_name(void *ptr, char *val, int * d);
extern "C" void simulation_settings_set_name(void *ptr, char *val, int * d);

CSimulationSettings::CSimulationSettings(bool alloc) : _alloc { alloc}  {
    if (_alloc) {
        simulation_settings_alloc(&_ptr);
    }
}

CSimulationSettings::~CSimulationSettings() {
    if (_alloc) {
        simulation_settings_dealloc(&_ptr);
    }
}

void CSimulationSettings::setStartingDate(datetime &v) {
    CDatetime_f date_f(true);
    date_f.setDatetime(v);
    simulation_settings_set_starting_date(&_ptr, &date_f._ptr);
}

datetime CSimulationSettings::getStartingDate() {
    CDatetime_f date_f(false);
    simulation_settings_get_starting_date(&_ptr, &date_f._ptr);
    datetime date = date_f.getDatetime();
    return date;
}

void CSimulationSettings::setSpinupSettings(CSpinupSettings &v) {
    simulation_settings_set_spinup_settings(&_ptr, &v._ptr);
}

CSpinupSettings CSimulationSettings::getSpinupSettings() {
    CSpinupSettings v(false);
    simulation_settings_get_spinup_settings(&_ptr, &v._ptr);
    return v;
}

void CSimulationSettings::setName(std::string &s) {
    char* v = s.data();
    int d = s.size();
    simulation_settings_set_name(&_ptr, v, &d);
}

std::string CSimulationSettings::getName() {
    int d;
    simulation_settings_get_name_size(&_ptr, &d);
    char v[d + 1]; // Array of character
    std::string s; // C++ nanobind string
    simulation_settings_get_name(&_ptr, v, &d);
    s = v; // Conversion 
    return s;
}

void init_simulation_settings(nb::module_ &m) {
    nb::class_<CSimulationSettings>(m, "CSimulationSettings")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getStartingDate", &CSimulationSettings::getStartingDate)
        .def("setStartingDate", &CSimulationSettings::setStartingDate)
        .def("getSpinupSettings", &CSimulationSettings::getSpinupSettings)
        .def("setSpinupSettings", &CSimulationSettings::setSpinupSettings)
        .def("getName", &CSimulationSettings::getName)
        .def("setName", &CSimulationSettings::setName);
}