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
#include "output.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void output_alloc(void *ptr);
extern "C" void output_dealloc(void *ptr);
extern "C" void output_get_data_size(void *ptr, int *d);
extern "C" void output_get_data(void *ptr, int *d, float *val);
extern "C" void output_set_data(void *ptr, int *d, float *val);

COutput::COutput(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        output_alloc(&_ptr);
    }
}

COutput::~COutput() {
    if (_alloc) {
        output_dealloc(&_ptr);
    }
}

ndarray_2d_float COutput::getData() {
    int d[2];
    output_get_data_size(&_ptr, d);
    float *arr = new float [d[0] * d[1]] {};
    output_get_data(&_ptr, d, arr);
    size_t shape[2] = {size_t(d[0]), size_t(d[1])};
    int64_t strides[2] = {1, d[0]};
    nb::capsule owner(arr, [](void *p) noexcept {
        delete[] (float *) p;
    });
    ndarray_2d_float v(arr, 2, shape, owner, strides);
    return v;
}

void init_output(nb::module_ &m) {
    nb::class_<COutput>(m, "COutput")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getData", &COutput::getData);
}