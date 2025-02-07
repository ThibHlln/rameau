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
#include "input.h"
#include <memory>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void input_alloc(void *ptr);
extern "C" void input_dealloc(void *ptr);
extern "C" void input_get_nodata(void *ptr, float *val);
extern "C" void input_set_nodata(void *ptr, float *val);
extern "C" void input_get_nwatershed(void *ptr, int *val);
extern "C" void input_set_nwatershed(void *ptr, int *val);
extern "C" void input_get_data_size(void *ptr, int *d);
extern "C" void input_get_data(void *ptr, int *d, float *val);
extern "C" void input_set_data(void *ptr, int *d, float *val);
extern "C" void input_get_dates_size(void *ptr, int *d);
extern "C" void input_get_dates(void *ptr, void *ptr1, int *d);
extern "C" void input_set_dates(void *ptr, void *ptr1, int *d);

CInput::CInput(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        input_alloc(&_ptr);
    }
}

CInput::~CInput() {
    if (_alloc) {
        input_dealloc(&_ptr);
    }
}

void CInput::setNodata(float &v) {
    input_set_nodata(&_ptr, &v);
}

float CInput::getNodata() {
    float v;
    input_get_nodata(&_ptr, &v);
    return v;
}

void CInput::setData(SetFloatNDArray &v) {
    int d[2] = {int(v.shape(0)), int(v.shape(1))};
    input_set_data(&_ptr, d, v.data());
}

GetFloatNDArray2 CInput::getData() {
    int d[2];
    input_get_data_size(&_ptr, d);
    float *arr = new float [d[0] * d[1]] {};
    input_get_data(&_ptr, d, arr);
    size_t shape[2] = {size_t(d[0]), size_t(d[1])};
    int64_t strides[2] = {1, d[0]};
    nb::capsule owner(arr, [](void *p) noexcept {
        delete[] (float *) p;
    });
    GetFloatNDArray2 v(arr, 2, shape, owner, strides);
    return v;
}

void CInput::setDates(DatesVector &v) {
    std::vector<void*> p;
    p.reserve(v.size());

    for (auto &res : v) {
        p.push_back(res->_ptr);
    }

    int d = p.size();
    input_set_dates(&_ptr, p.data(), &d);
}

DatesVector CInput::getDates() {
    int d = 0;
    input_get_dates_size(&_ptr, &d);

    std::vector<void*> p(d);  // Remplace new[] / delete[]
    input_get_dates(&_ptr, p.data(), &d);

    DatesVector v;
    v.reserve(d);

    for (void* ptr : p) {
        auto w = std::unique_ptr<CDatetime_f>(new CDatetime_f(false));  // Utilisation de unique_ptr si possible
        w->_ptr = ptr;
        v.push_back(w.release());  // Transfert de propriété
    }

    return v;
}

void init_input(nb::module_ &m) {
    nb::class_<CInput>(m, "CInput")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getNodata", &CInput::getNodata)
        .def("setNodata", &CInput::setNodata)
        .def("getData", &CInput::getData)
        .def("setData", &CInput::setData)
        .def("getDates", &CInput::getDates)
        .def("setDates", &CInput::setDates);
}