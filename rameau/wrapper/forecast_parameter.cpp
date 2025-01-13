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
