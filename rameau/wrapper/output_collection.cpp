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
#include "output_collection.h"
#include <memory>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void output_collection_alloc(void *ptr);
extern "C" void output_collection_dealloc(void *ptr);
extern "C" void output_collection_get_dates_size(void *ptr, int *val);
extern "C" void output_collection_get_dates(void *ptr, void *ptr1, int *val);
extern "C" void output_collection_get_metrics_gw_size(void *ptr, int *val);
extern "C" void output_collection_get_metrics_gw(void *ptr, void *ptr1, int *val);
extern "C" void output_collection_get_metrics_riv_size(void *ptr, int *val);
extern "C" void output_collection_get_metrics_riv(void *ptr, void *ptr1, int *val);
extern "C" void output_collection_get_metrics_opti_gw_size(void *ptr, int *val);
extern "C" void output_collection_get_metrics_opti_gw(void *ptr, void *ptr1, int *val);
extern "C" void output_collection_get_metrics_opti_riv_size(void *ptr, int *val);
extern "C" void output_collection_get_metrics_opti_riv(void *ptr, void *ptr1, int *val);
extern "C" void output_collection_get_final_states(void *ptr, void *ptr1);
extern "C" void output_collection_get_variable(void *ptr, void *ptr1, int *i, int *k);

COutputCollection::COutputCollection(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        output_collection_alloc(&_ptr);
    }
}

COutputCollection::~COutputCollection() {
    if (_alloc) {
        output_collection_dealloc(&_ptr);
    }
}

COutput COutputCollection::getVariable(int &i, int &k) {
    COutput v(false);
    output_collection_get_variable(&_ptr, &v._ptr, &i, &k);
    return v;
}

CStatesCollection COutputCollection::getFinalStates() {
    CStatesCollection v(false);
    output_collection_get_final_states(&_ptr, &v._ptr);
    return v;
}

DatesVector COutputCollection::getDates() {
    int d = 0;
    output_collection_get_dates_size(&_ptr, &d);

    std::vector<void*> p(d);  // Remplace new[] / delete[]
    output_collection_get_dates(&_ptr, p.data(), &d);

    DatesVector v;
    v.reserve(d);

    for (void* ptr : p) {
        auto w = std::unique_ptr<CDatetime_f>(new CDatetime_f(false));  // Utilisation de unique_ptr si possible
        w->_ptr = ptr;
        v.push_back(w.release());  // Transfert de propriété
    }

    return v;
}

MetricsRiverflowVector COutputCollection::getMetricsRiverflow() {
    int d = 0;
    output_collection_get_metrics_riv_size(&_ptr, &d);

    std::vector<void*> p(d);  // Remplace new[] / delete[]
    output_collection_get_metrics_riv(&_ptr, p.data(), &d);

    MetricsRiverflowVector v;
    v.reserve(d);

    for (void* ptr : p) {
        auto w = std::unique_ptr<CMetricsRiverflow>(new CMetricsRiverflow(false));  // Utilisation de unique_ptr si possible
        w->_ptr = ptr;
        v.push_back(w.release());  // Transfert de propriété
    }

    return v;
}

MetricsRiverflowVector COutputCollection::getMetricsOptiRiverflow() {
    int d = 0;
    output_collection_get_metrics_opti_riv_size(&_ptr, &d);

    std::vector<void*> p(d);  // Remplace new[] / delete[]
    output_collection_get_metrics_opti_riv(&_ptr, p.data(), &d);

    MetricsRiverflowVector v;
    v.reserve(d);

    for (void* ptr : p) {
        auto w = std::unique_ptr<CMetricsRiverflow>(new CMetricsRiverflow(false));  // Utilisation de unique_ptr si possible
        w->_ptr = ptr;
        v.push_back(w.release());  // Transfert de propriété
    }

    return v;
}

MetricsWatertableVector COutputCollection::getMetricsWatertable() {
    int d = 0;
    output_collection_get_metrics_gw_size(&_ptr, &d);

    std::vector<void*> p(d);  // Remplace new[] / delete[]
    output_collection_get_metrics_gw(&_ptr, p.data(), &d);

    MetricsWatertableVector v;
    v.reserve(d);

    for (void* ptr : p) {
        auto w = std::unique_ptr<CMetricsWatertable>(new CMetricsWatertable(false));  // Utilisation de unique_ptr si possible
        w->_ptr = ptr;
        v.push_back(w.release());  // Transfert de propriété
    }

    return v;
}

MetricsWatertableVector COutputCollection::getMetricsOptiWatertable() {
    int d = 0;
    output_collection_get_metrics_opti_gw_size(&_ptr, &d);


    std::vector<void*> p(d);  // Remplace new[] / delete[]
    output_collection_get_metrics_opti_gw(&_ptr, p.data(), &d);

    MetricsWatertableVector v;
    v.reserve(d);

    for (void* ptr : p) {
        auto w = std::unique_ptr<CMetricsWatertable>(new CMetricsWatertable(false));  // Utilisation de unique_ptr si possible
        w->_ptr = ptr;
        v.push_back(w.release());  // Transfert de propriété
    }

    return v;
}

void init_output_collection(nb::module_ &m) {
    nb::class_<COutputCollection>(m, "COutputCollection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getFinalStates", &COutputCollection::getFinalStates)
        .def("getVariable", &COutputCollection::getVariable)
        .def("getMetricsWatertable", &COutputCollection::getMetricsWatertable)
        .def("getMetricsRiverflow", &COutputCollection::getMetricsRiverflow)
        .def("getMetricsOptiWatertable", &COutputCollection::getMetricsOptiWatertable)
        .def("getMetricsOptiRiverflow", &COutputCollection::getMetricsOptiRiverflow)
        .def("getDates", &COutputCollection::getDates);
}