#include <nanobind/nanobind.h>
#include "output_collection.h"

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
    int d;
    output_collection_get_dates_size(&_ptr, &d);
    void **p = new void* [d];
    output_collection_get_dates(&_ptr, p, &d);
    DatesVector v;
    for (int i = 0; i < d; i++) {
        CDatetime_f* w = new CDatetime_f(false);
        w->_ptr = p[i];
        v.push_back(w);
    }
    return v;
}

MetricsRiverflowVector COutputCollection::getMetricsRiverflow() {
    int d;
    output_collection_get_metrics_riv_size(&_ptr, &d);
    void **p = new void* [d];
    output_collection_get_metrics_riv(&_ptr, p, &d);
    MetricsRiverflowVector v;
    for (int i = 0; i < d; i++) {
        CMetricsRiverflow* w = new CMetricsRiverflow(false);
        w->_ptr = p[i];
        v.push_back(w);
    }
    return v;

}

MetricsRiverflowVector COutputCollection::getMetricsOptiRiverflow() {
    int d;
    output_collection_get_metrics_opti_riv_size(&_ptr, &d);
    void **p = new void* [d];
    output_collection_get_metrics_opti_riv(&_ptr, p, &d);
    MetricsRiverflowVector v;
    for (int i = 0; i < d; i++) {
        CMetricsRiverflow* w = new CMetricsRiverflow(false);
        w->_ptr = p[i];
        v.push_back(w);
    }
    return v;
}

MetricsWatertableVector COutputCollection::getMetricsWatertable() {
    int d;
    output_collection_get_metrics_gw_size(&_ptr, &d);
    void **p = new void* [d];
    output_collection_get_metrics_gw(&_ptr, p, &d);
    MetricsWatertableVector v;
    for (int i = 0; i < d; i++) {
        CMetricsWatertable* w = new CMetricsWatertable(false);
        w->_ptr = p[i];
        v.push_back(w);
    }
    return v;

}

MetricsWatertableVector COutputCollection::getMetricsOptiWatertable() {
    int d;
    output_collection_get_metrics_opti_gw_size(&_ptr, &d);
    void **p = new void* [d];
    output_collection_get_metrics_opti_gw(&_ptr, p, &d);
    MetricsWatertableVector v;
    for (int i = 0; i < d; i++) {
        CMetricsWatertable* w = new CMetricsWatertable(false);
        w->_ptr = p[i];
        v.push_back(w);
    }
    return v;
}

void init_output_collection(nb::module_ &m) {
    nb::class_<COutputCollection>(m, "COutputCollection")
        .def(nb::init<bool>(), "alloc"_a = true)
<<<<<<< HEAD
        .def("getWatertable", &COutputCollection::getWatertable)
        .def("getRiverflow", &COutputCollection::getRiverflow)
        .def("getFinalStates", &COutputCollection::getFinalStates)
=======
        .def("getVariable", &COutputCollection::getVariable)
>>>>>>> 8a7051dd2cfd5bfc62389d14583c9474aeb33acf
        .def("getMetricsWatertable", &COutputCollection::getMetricsWatertable)
        .def("getMetricsRiverflow", &COutputCollection::getMetricsRiverflow)
        .def("getMetricsOptiWatertable", &COutputCollection::getMetricsOptiWatertable)
        .def("getMetricsOptiRiverflow", &COutputCollection::getMetricsOptiRiverflow)
        .def("getDates", &COutputCollection::getDates);
}