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
#include "toml_error.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void toml_error_alloc(void *ptr);
extern "C" void toml_error_dealloc(void *ptr);
extern "C" void toml_error_set_stat(void *ptr, int *val);
extern "C" void toml_error_get_stat(void *ptr, int *val);
extern "C" void toml_error_get_message_size(void *ptr, int *d);
extern "C" void toml_error_get_message(void *ptr, char *val, int *d);
extern "C" void toml_error_set_message(void *ptr, char *val, int *d);

CTomlError::CTomlError(bool alloc) : _alloc {alloc} {
    if (_alloc) {
        toml_error_alloc(&_ptr);
    }
}

CTomlError::~CTomlError() {
    if (_alloc) {
        toml_error_dealloc(&_ptr);
    }
}

void CTomlError::setStat(int &v) {
    toml_error_set_stat(&_ptr, &v);
}

int CTomlError::getStat() {
    int v;
    if (_ptr != nullptr) {
        toml_error_get_stat(&_ptr, &v);
    } else {
        v = 0;
    }
    return v;
}

void CTomlError::setMessage(std::string &s) {
    char* v = s.data();
    int d = s.size();
    toml_error_set_message(&_ptr, v, &d);
}

std::string CTomlError::getMessage() {
    int d;
    toml_error_get_message_size(&_ptr, &d);
    char v[d + 1]; // Array of character
    std::string s; // C++ nanobind string
    toml_error_get_message(&_ptr, v, &d);
    s = v; // Conversion 
    return s;
}

void init_toml_error(nb::module_ &m) {
    nb::class_<CTomlError>(m, "CTomlError")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getStat", &CTomlError::getStat)
        .def("setStat", &CTomlError::setStat)
        .def("getMessage", &CTomlError::getMessage)
        .def("setMessage", &CTomlError::setMessage);
}