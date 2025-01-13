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
#include "storage.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void storage_alloc(void *ptr);
extern "C" void storage_dealloc(void *ptr);
extern "C" void storage_get_coefficient(void *ptr, void *ptr1);
extern "C" void storage_set_coefficient(void *ptr, void *ptr1);
extern "C" void storage_get_regression(void *ptr, bool *v);
extern "C" void storage_set_regression(void *ptr, bool *v);

CStorage::CStorage(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        storage_alloc(&_ptr);
    }
}

CStorage::~CStorage() {
    if (_alloc) {
        storage_dealloc(&_ptr);
    }
}

void CStorage::setCoefficient(CParameter &v) {
    storage_set_coefficient(&_ptr, &v._ptr);
}

CParameter CStorage::getCoefficient() {
    CParameter v(false);
    storage_get_coefficient(&_ptr, &v._ptr);
    return v;
}

void CStorage::setRegression(bool &v) {
    storage_set_regression(&_ptr, &v);
}

bool CStorage::getRegression() {
    bool v;
    storage_get_regression(&_ptr, &v);
    return v;
}


void init_storage(nb::module_ &m) {
    nb::class_<CStorage>(m, "CStorage")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getCoefficient", &CStorage::getCoefficient)
        .def("setCoefficient", &CStorage::setCoefficient)
        .def("getRegression", &CStorage::getRegression)
        .def("setRegression", &CStorage::setRegression);
}