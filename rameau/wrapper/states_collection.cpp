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
#include "states_collection.h"
#include <memory>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void states_collection_alloc(void *ptr);
extern "C" void states_collection_dealloc(void *ptr);
extern "C" void states_collection_get_states_size(void *ptr, int *d);
extern "C" void states_collection_get_states(void *ptr, void * ptr1, int *d);
extern "C" void states_collection_set_states(void *ptr, void * ptr1, int *d);
extern "C" void states_collection_get_error(void *ptr, void *ptr1);
extern "C" void states_collection_from_file(void * ptr, char *var, int *len1);
extern "C" void states_collection_to_file(void * ptr, char *var, int *len1, int *ids, int *d);

CStatesCollection::CStatesCollection(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        states_collection_alloc(&_ptr);
    }
}

CStatesCollection::~CStatesCollection() {
    if (_alloc) {
        states_collection_dealloc(&_ptr);
    }
}

void CStatesCollection::setStates(StatesVector &v) {
    std::vector<void*> p;
    p.reserve(v.size());

    for (auto &res : v) {
        p.push_back(res->_ptr);
    }

    int d = p.size();
    states_collection_set_states(&_ptr, p.data(), &d);
}

StatesVector CStatesCollection::getStates() {
    int d = 0;
    states_collection_get_states_size(&_ptr, &d);

    std::vector<void*> p(d);  // Remplace new[] / delete[]
    states_collection_get_states(&_ptr, p.data(), &d);

    StatesVector v;
    v.reserve(d);

    for (void* ptr : p) {
        auto w = std::unique_ptr<CStates>(new CStates(false));  // Utilisation de unique_ptr si possible
        w->_ptr = ptr;
        v.push_back(w.release());  // Transfert de propriété
    }

    return v;
}

CErrorType CStatesCollection::from_file(std::string &v) {
    int d = v.size();
    CErrorType e(false);
    states_collection_from_file(&_ptr, v.data(), &d);
    states_collection_get_error(&_ptr, &e._ptr);
    return e;
}

void CStatesCollection::to_file(std::string &v, IntVector &ids) {
    int d = v.size();
    int d2 = ids.size();
    states_collection_to_file(&_ptr, v.data(), &d, ids.data(), &d2);
}

void init_states_collection(nb::module_ &m) {
    nb::class_<CStatesCollection>(m, "CStatesCollection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getStates", &CStatesCollection::getStates)
        .def("setStates", &CStatesCollection::setStates)
        .def("from_file", &CStatesCollection::from_file)
        .def("to_file", &CStatesCollection::to_file);
}