#include <nanobind/nanobind.h>
#include "states_collection.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void states_collection_alloc(void *ptr);
extern "C" void states_collection_dealloc(void *ptr);
extern "C" void states_collection_get_states_size(void *ptr, int *d);
extern "C" void states_collection_get_states(void *ptr, void * ptr1, int *d);
extern "C" void states_collection_set_states(void *ptr, void * ptr1, int *d);
//extern "C" void states_collection_sub_config_states_from_file(void * ptr, char *var, int *len1);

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
    int d = v.size();
    void **p = new void* [d];
    for (int i = 0; i < d; i++) {
        p[i] = v[i]->_ptr;
    }
    states_collection_set_states(&_ptr, p, &d);
}

StatesVector CStatesCollection::getStates() {
    int d;
    states_collection_get_states_size(&_ptr, &d);
    void **p = new void* [d];
    states_collection_get_states(&_ptr, p, &d);
    StatesVector v;
    for (int i = 0; i < d; i++) {
        CStates * w = new CStates(false);
        w->_ptr = p[i];
        v.push_back(w);
    }
    return v;
}

void init_states_collection(nb::module_ &m) {
    nb::class_<CStatesCollection>(m, "CStatesCollection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getStates", &CStatesCollection::getStates)
        .def("setStates", &CStatesCollection::setStates);
}