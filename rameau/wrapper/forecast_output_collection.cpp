#include <nanobind/nanobind.h>
#include "forecast_output_collection.h"
#include <iostream>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void forecast_output_collection_alloc(void *ptr);
extern "C" void forecast_output_collection_dealloc(void *ptr);
extern "C" void forecast_output_collection_get_dates_size(void *ptr, int *val);
extern "C" void forecast_output_collection_get_dates(void *ptr, void *ptr1, int *val);
extern "C" void forecast_output_collection_get_variable_size(void *ptr, int *i, int *val);
extern "C" void forecast_output_collection_get_variable(void *ptr, void *ptr1, int *i, int *val);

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

OutputVector CForecastOutputCollection::getVariable(int &i) {
    int d;
    forecast_output_collection_get_variable_size(&_ptr, &i, &d);
    void **p = new void* [d];
    forecast_output_collection_get_variable(&_ptr, p, &i, &d);
    OutputVector v;
    for (int i = 0; i < d; i++) {
        COutput* w = new COutput(false);
        w->_ptr = p[i];
        v.push_back(w);
    }
    delete [] p;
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
    delete [] p;
    return v;
}

void init_forecast_output_collection(nb::module_ &m) {
    nb::class_<CForecastOutputCollection>(m, "CForecastOutputCollection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getVariable", &CForecastOutputCollection::getVariable)
        .def("getDates", &CForecastOutputCollection::getDates);
}