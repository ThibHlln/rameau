#include <nanobind/nanobind.h>
#include "forecast_correction.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void forecast_correction_alloc(void *ptr);
extern "C" void forecast_correction_dealloc(void *ptr);
extern "C" void forecast_correction_get_da_priority(void *ptr, char *v);
extern "C" void forecast_correction_set_da_priority(void *ptr, char *v);
extern "C" void forecast_correction_set_river(void *ptr, void *ptr1);
extern "C" void forecast_correction_get_river(void *ptr, void *ptr1);
extern "C" void forecast_correction_set_groundwater(void *ptr, void *ptr1);
extern "C" void forecast_correction_get_groundwater(void *ptr, void *ptr1);

CForecastCorrection::CForecastCorrection(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        forecast_correction_alloc(&_ptr);
    }
}

CForecastCorrection::~CForecastCorrection() {
    if (_alloc) {
        forecast_correction_dealloc(&_ptr);
    }
}

void CForecastCorrection::setDAPriority(std::string &s) {
    char* v = s.data();
    forecast_correction_set_da_priority(&_ptr, v);
}

std::string CForecastCorrection::getDAPriority() {
    char v[21]; // Array of character
    std::string s; // C++ nanobind string
    forecast_correction_get_da_priority(&_ptr, v);
    s = v; // Conversion 
    return s;
}

void CForecastCorrection::setRiver(CForecastParameter &v) {
    forecast_correction_set_river(&_ptr, &v._ptr);
}

CForecastParameter CForecastCorrection::getRiver() {
    CForecastParameter v(false);
    forecast_correction_get_river(&_ptr, &v._ptr);
    return v;
}

void CForecastCorrection::setGroundwater(CForecastParameter &v) {
    forecast_correction_set_groundwater(&_ptr, &v._ptr);
}

CForecastParameter CForecastCorrection::getGroundwater() {
    CForecastParameter v(false);
    forecast_correction_get_groundwater(&_ptr, &v._ptr);
    return v;
}


void init_forecast_correction(nb::module_ &m) {
    nb::class_<CForecastCorrection>(m, "CForecastCorrection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getDAPriority", &CForecastCorrection::getDAPriority)
        .def("setDAPriority", &CForecastCorrection::setDAPriority)
        .def("getRiver", &CForecastCorrection::getRiver)
        .def("setRiver", &CForecastCorrection::setRiver)
        .def("getGroundwater", &CForecastCorrection::getGroundwater)
        .def("setGroundwater", &CForecastCorrection::setGroundwater);
}
