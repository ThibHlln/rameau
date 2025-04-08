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
#include "output_settings.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void output_settings_alloc(void *ptr);
extern "C" void output_settings_dealloc(void *ptr);
extern "C" void output_settings_get_bool(void *ptr, bool *val, int *id);
extern "C" void output_settings_set_bool(void *ptr, bool *val, int *id);

COutputSettings::COutputSettings(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        output_settings_alloc(&_ptr);
    }
}

COutputSettings::~COutputSettings() {
    if (_alloc) {
        output_settings_dealloc(&_ptr);
    }
}

void COutputSettings::setBool(bool &v, int &id) {
    output_settings_set_bool(&_ptr, &v, &id);
}

bool COutputSettings::getBool(int &id) {
    bool v;
    output_settings_get_bool(&_ptr, &v, &id);
    return v;
}

void init_output_settings(nb::module_ &m) {
    nb::class_<COutputSettings>(m, "COutputSettings")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getBool", &COutputSettings::getBool)
        .def("setBool", &COutputSettings::setBool);
}