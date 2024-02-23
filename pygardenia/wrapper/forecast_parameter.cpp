#include <nanobind/nanobind.h>
#include "forecast_parameter.h"
#include "datetime_f.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void forecast_parameter_alloc(void *ptr);
extern "C" void forecast_parameter_dealloc(void *ptr);
extern "C" void forecast_parameter_set_halflife(void *ptr, float *val);
extern "C" void forecast_parameter_get_halflife(void *ptr, float *val);
extern "C" void forecast_parameter_set_kalman_date(void *ptr, void *ptr1);
extern "C" void forecast_parameter_get_kalman_date(void *ptr, void *ptr1);

CForecastParameter::CForecastParameter(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        forecast_parameter_alloc(&_ptr);
    }
}

CForecastParameter::~CForecastParameter() {
    if (_alloc) {
        forecast_parameter_dealloc(&_ptr);
    }
}

void CForecastParameter::setHalflife(float v) {
    forecast_parameter_set_halflife(&_ptr, &v);
}

float CForecastParameter::getHalflife() {
    float v;
    forecast_parameter_get_halflife(&_ptr, &v);
    return v;
}

void CForecastParameter::setKalmanDate(datetime &v) {
    CDatetime_f date_f(true);
    date_f.setDatetime(v);
    forecast_parameter_set_kalman_date(&_ptr, &date_f._ptr);
}

datetime CForecastParameter::getKalmanDate() {
    CDatetime_f date_f(false);
    forecast_parameter_get_kalman_date(&_ptr, &date_f._ptr);
    datetime date = date_f.getDatetime();
    return date;
}

void init_forecast_parameter(nb::module_ &m) {
    nb::class_<CForecastParameter>(m, "CForecastParameter")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getHalflife", &CForecastParameter::getHalflife)
        .def("setHalflife", &CForecastParameter::setHalflife)
        .def("getKalmanDate", &CForecastParameter::getKalmanDate)
        .def("setKalmanDate", &CForecastParameter::setKalmanDate);
}
