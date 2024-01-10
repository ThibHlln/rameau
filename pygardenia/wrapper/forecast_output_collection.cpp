#include <nanobind/nanobind.h>
#include "forecast_output_collection.h"
#include <iostream>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void forecast_output_collection_alloc(void *ptr);
extern "C" void forecast_output_collection_dealloc(void *ptr);
extern "C" void forecast_output_collection_get_dates_size(void *ptr, int *val);
extern "C" void forecast_output_collection_get_dates(void *ptr, void *ptr1, int *val);
extern "C" void forecast_output_collection_get_riverflow_size(void *ptr, int *val);
extern "C" void forecast_output_collection_get_riverflow(void *ptr, void *ptr1, int *val);
extern "C" void forecast_output_collection_get_watertable_size(void *ptr, int *val);
extern "C" void forecast_output_collection_get_watertable(void *ptr, void *ptr1, int *val);

CForecastOutputCollection::CForecastOutputCollection(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        forecast_output_collection_alloc(&_ptr);
    }
}

CForecastOutputCollection::~CForecastOutputCollection() {
    if (_alloc) {
        forecast_output_collection_dealloc(&_ptr);
    }
}

OutputVector CForecastOutputCollection::getRiverflow() {
    int d;
    forecast_output_collection_get_riverflow_size(&_ptr, &d);
    void **p = new void* [d];
    forecast_output_collection_get_riverflow(&_ptr, p, &d);
    OutputVector v;
    for (int i = 0; i < d; i++) {
        COutput* w = new COutput(false);
        w->_ptr = p[i];
        v.push_back(w);
    }
    delete p;
    return v;
}

OutputVector CForecastOutputCollection::getWatertable() {
    int d;
    forecast_output_collection_get_watertable_size(&_ptr, &d);
    void **p = new void* [d];
    forecast_output_collection_get_watertable(&_ptr, p, &d);
    OutputVector v;
    for (int i = 0; i < d; i++) {
        COutput* w = new COutput(false);
        w->_ptr = p[i];
        v.push_back(w);
    }
    delete p;
    return v;
}

DatesVector CForecastOutputCollection::getDates() {
    int d;
    forecast_output_collection_get_dates_size(&_ptr, &d);
    void **p = new void* [d];
    forecast_output_collection_get_dates(&_ptr, p, &d);
    DatesVector v;
    for (int i = 0; i < d; i++) {
        CDatetime_f* w = new CDatetime_f(false);
        w->_ptr = p[i];
        v.push_back(w);
    }
    delete p;
    return v;
}

void init_forecast_output_collection(nb::module_ &m) {
    nb::class_<CForecastOutputCollection>(m, "CForecastOutputCollection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getWatertable", &CForecastOutputCollection::getWatertable)
        .def("getRiverflow", &CForecastOutputCollection::getRiverflow)
        .def("getDates", &CForecastOutputCollection::getDates);
}