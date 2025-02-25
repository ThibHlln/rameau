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
#include "tree.h"
#include <memory>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void tree_alloc(void *ptr);
extern "C" void tree_dealloc(void *ptr);
extern "C" void tree_get_watersheds_size(void *ptr, int* d);
extern "C" void tree_get_watersheds(void *ptr, void *ptr1, int* d);
extern "C" void tree_set_watersheds(void *ptr, void *ptr1, int *d);
extern "C" void tree_get_connection(void *ptr, void *ptr1, int* d);
extern "C" void tree_set_connection(void *ptr, void *ptr1, int *d);
extern "C" void tree_get_steps_to_update(void *ptr, int *ibas, int *d, float *val);
extern "C" void tree_get_steps_to_update_size(void *ptr, int *ibas, int *d);
extern "C" void tree_get_int(void *ptr, int *val, int *id);

CTree::CTree(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        tree_alloc(&_ptr);
    }
}

CTree::~CTree() {
    if (_alloc) {
        tree_dealloc(&_ptr);
    }
}

int CTree::getInt(int &id) {
    int v;
    tree_get_int(&_ptr, &v, &id);
    return v;
}

void CTree::setWatersheds(WatershedVector &v) {
    std::vector<void*> p;
    p.reserve(v.size());

    for (auto &res : v) {
        p.push_back(res->_ptr);
    }

    int d = p.size();
    tree_set_watersheds(&_ptr, p.data(), &d);
}

WatershedVector CTree::getWatersheds() {
    int d = 0;
    tree_get_watersheds_size(&_ptr, &d);

    std::vector<void*> p(d);
    tree_get_watersheds(&_ptr, p.data(), &d);

    WatershedVector v;
    v.reserve(d);

    for (void* ptr : p) {
        auto w = std::unique_ptr<CWatershed>(new CWatershed(false));
        w->_ptr = ptr;
        v.push_back(w.release());
    }
    return v;
}

void CTree::setConnection(SetIntNDArray &v) {
    int d[2] = {int(v.shape(0)), int(v.shape(1))};
    tree_set_connection(&_ptr, d, v.data());
}

GetIntNDArray CTree::getConnection() {
    int d = 0;
    tree_get_watersheds_size(&_ptr, &d);

    int *arr = new int [5 * d] {};
    int d2[2] = {5, d};
    tree_get_connection(&_ptr, d2, arr);
    size_t shape[2] = {size_t(d2[0]), size_t(d2[1])};
    int64_t strides[2] = {1, d2[0]};
    nb::capsule owner(arr, [](void *p) noexcept {
        delete[] (int *) p;
    });
    GetIntNDArray v(arr, 2, shape, owner, strides);
    return v;
}

GetFloatNDArray2 CTree::getStepsToUpdate(int ibas) {
    int d[2];
    tree_get_steps_to_update_size(&_ptr, &ibas, d);
    
    float *arr = new float [d[0] * d[1]] {};
    tree_get_steps_to_update(&_ptr, &ibas, d, arr);

    size_t shape[2] = {size_t(d[0]), size_t(d[1])};
    int64_t strides[2] = {1, d[0]};

    nb::capsule owner(arr, [](void *p) noexcept {
        delete[] (int *) p;
    });
    GetFloatNDArray2 v(arr, 2, shape, owner, strides);
    return v;
}

void init_tree(nb::module_ &m) {
    nb::class_<CTree>(m, "CTree")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getWatersheds", &CTree::getWatersheds)
        .def("setWatersheds", &CTree::setWatersheds)
        .def("getConnection", &CTree::getConnection)
        .def("setConnection", &CTree::setConnection)
        .def("getStepsToUpdate", &CTree::getStepsToUpdate)
        .def("getInt", &CTree::getInt);
}