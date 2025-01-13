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
#include "metrics.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void metrics_groundwater_alloc(void *ptr);
extern "C" void metrics_groundwater_dealloc(void *ptr);
extern "C" void metrics_groundwater_get_nse(void *ptr, float *val);
extern "C" void metrics_groundwater_set_nse(void *ptr, float *val);
extern "C" void metrics_riverflow_alloc(void *ptr);
extern "C" void metrics_riverflow_dealloc(void *ptr);
extern "C" void metrics_riverflow_get_nse(void *ptr, float *val);
extern "C" void metrics_riverflow_set_nse(void *ptr, float *val);
extern "C" void metrics_riverflow_get_kge(void *ptr, float *val);
extern "C" void metrics_riverflow_set_kge(void *ptr, float *val);
extern "C" void metrics_riverflow_get_kge_2012(void *ptr, float *val);
extern "C" void metrics_riverflow_set_kge_2012(void *ptr, float *val);
extern "C" void metrics_riverflow_get_nse_sqrt(void *ptr, float *val);
extern "C" void metrics_riverflow_set_nse_sqrt(void *ptr, float *val);
extern "C" void metrics_riverflow_get_kge_sqrt(void *ptr, float *val);
extern "C" void metrics_riverflow_set_kge_sqrt(void *ptr, float *val);
extern "C" void metrics_riverflow_get_kge_2012_sqrt(void *ptr, float *val);
extern "C" void metrics_riverflow_set_kge_2012_sqrt(void *ptr, float *val);
extern "C" void metrics_riverflow_get_nse_log(void *ptr, float *val);
extern "C" void metrics_riverflow_set_nse_log(void *ptr, float *val);
extern "C" void metrics_riverflow_get_kge_log(void *ptr, float *val);
extern "C" void metrics_riverflow_set_kge_log(void *ptr, float *val);
extern "C" void metrics_riverflow_get_kge_2012_log(void *ptr, float *val);
extern "C" void metrics_riverflow_set_kge_2012_log(void *ptr, float *val);
extern "C" void metrics_riverflow_get_ratio(void *ptr, float *val);
extern "C" void metrics_riverflow_set_ratio(void *ptr, float *val);

CMetricsWatertable::CMetricsWatertable(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        metrics_groundwater_alloc(&_ptr);
    }
}

CMetricsWatertable::~CMetricsWatertable() {
    if (_alloc) {
        metrics_groundwater_dealloc(&_ptr);
    }
}

void CMetricsWatertable::setNSE(float &v) {
    metrics_groundwater_set_nse(&_ptr, &v);
}

float CMetricsWatertable::getNSE() {
    float v;
    metrics_groundwater_get_nse(&_ptr, &v);
    return v;
}

CMetricsRiverflow::CMetricsRiverflow(bool alloc) : _alloc {alloc} {
    if (_alloc) {
        metrics_riverflow_alloc(&_ptr);
    }
}

CMetricsRiverflow::~CMetricsRiverflow() {
    if (_alloc) {
        metrics_riverflow_dealloc(&_ptr);
    }
}

float CMetricsRiverflow::getNSE() {
    float v;
    metrics_riverflow_get_nse(&_ptr, &v);
    return v;
}

float CMetricsRiverflow::getKGE() {
    float v;
    metrics_riverflow_get_kge(&_ptr, &v);
    return v;
}

float CMetricsRiverflow::getKGE_2012() {
    float v;
    metrics_riverflow_get_kge_2012(&_ptr, &v);
    return v;
}

float CMetricsRiverflow::getNSESqrt() {
    float v;
    metrics_riverflow_get_nse_sqrt(&_ptr, &v);
    return v;
}

float CMetricsRiverflow::getKGESqrt() {
    float v;
    metrics_riverflow_get_kge_sqrt(&_ptr, &v);
    return v;
}

float CMetricsRiverflow::getKGE_2012Sqrt() {
    float v;
    metrics_riverflow_get_kge_2012_sqrt(&_ptr, &v);
    return v;
}

float CMetricsRiverflow::getNSELog() {
    float v;
    metrics_riverflow_get_nse_log(&_ptr, &v);
    return v;
}

float CMetricsRiverflow::getKGELog() {
    float v;
    metrics_riverflow_get_kge_log(&_ptr, &v);
    return v;
}

float CMetricsRiverflow::getKGE_2012Log() {
    float v;
    metrics_riverflow_get_kge_2012_log(&_ptr, &v);
    return v;
}

float CMetricsRiverflow::getRatio() {
    float v;
    metrics_riverflow_get_ratio(&_ptr, &v);
    return v;
}

void init_metrics(nb::module_ &m) {
    nb::class_<CMetricsWatertable>(m, "CMetricsWatertable")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getNSE", &CMetricsWatertable::getNSE);
    nb::class_<CMetricsRiverflow>(m, "CMetricsRiverflow")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getNSE", &CMetricsRiverflow::getNSE)
        .def("getKGE", &CMetricsRiverflow::getKGE)
        .def("getKGE_2012", &CMetricsRiverflow::getKGE_2012)
        .def("getNSESqrt", &CMetricsRiverflow::getNSESqrt)
        .def("getKGESqrt", &CMetricsRiverflow::getKGESqrt)
        .def("getKGE_2012Sqrt", &CMetricsRiverflow::getKGE_2012Sqrt)
        .def("getNSELog", &CMetricsRiverflow::getNSELog)
        .def("getKGELog", &CMetricsRiverflow::getKGELog)
        .def("getKGE_2012Log", &CMetricsRiverflow::getKGE_2012Log)
        .def("getRatio", &CMetricsRiverflow::getRatio);
}