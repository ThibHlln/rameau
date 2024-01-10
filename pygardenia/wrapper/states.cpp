#include <nanobind/nanobind.h>
#include "states.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void states_alloc(void *ptr);
extern "C" void states_dealloc(void *ptr);
extern "C" void states_get_h_thornthwaite(void *ptr, float *val);
extern "C" void states_set_h_thornthwaite(void *ptr, float *val);
extern "C" void states_get_h_progressive(void *ptr, float *val);
extern "C" void states_set_h_progressive(void *ptr, float *val);
extern "C" void states_get_h_transfer(void *ptr, float *val);
extern "C" void states_set_h_transfer(void *ptr, float *val);
extern "C" void states_get_h_snow(void *ptr, float *val);
extern "C" void states_set_h_snow(void *ptr, float *val);
extern "C" void states_get_r_snow(void *ptr, float *val);
extern "C" void states_set_r_snow(void *ptr, float *val);
extern "C" void states_get_h_groundwater_size(void *ptr, int *d);
extern "C" void states_get_h_groundwater(void *ptr, float *val, int *d);
extern "C" void states_set_h_groundwater(void *ptr, float *val, int *d);

CStates::CStates(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        states_alloc(&_ptr);
    }
}

CStates::~CStates() {
    if (_alloc) {
        states_dealloc(&_ptr);
    }
}

void CStates::setHThornthwaite(float &v) {
    states_set_h_thornthwaite(&_ptr, &v);
}

float CStates::getHThornthwaite() {
    float v;
    states_get_h_thornthwaite(&_ptr, &v);
    return v;
}

void CStates::setHProgressive(float &v) {
    states_set_h_progressive(&_ptr, &v);
}

float CStates::getHProgressive() {
    float v;
    states_get_h_progressive(&_ptr, &v);
    return v;
}

void CStates::setHTransfer(float &v) {
    states_set_h_transfer(&_ptr, &v);
}

float CStates::getHTransfer() {
    float v;
    states_get_h_transfer(&_ptr, &v);
    return v;
}

void CStates::setHSnow(float &v) {
    states_set_h_snow(&_ptr, &v);
}

float CStates::getHSnow() {
    float v;
    states_get_h_snow(&_ptr, &v);
    return v;
}

void CStates::setRSnow(float &v) {
    states_set_r_snow(&_ptr, &v);
}

float CStates::getRSnow() {
    float v;
    states_get_r_snow(&_ptr, &v);
    return v;
}

void CStates::setHGroundwater(FloatVector &v) {
    int d = v.size();
    states_set_h_groundwater(&_ptr, v.data(), &d);
}

FloatVector CStates::getHGroundwater() {
    int d;
    states_get_h_groundwater_size(&_ptr, &d);
    FloatVector v(d);
    states_get_h_groundwater(&_ptr, v.data(), &d);
    return v;
}

void init_states(nb::module_ &m) {
    nb::class_<CStates>(m, "CStates")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getHThornthwaite", &CStates::getHThornthwaite)
        .def("setHThornthwaite", &CStates::setHThornthwaite)
        .def("getHProgressive", &CStates::getHProgressive)
        .def("setHProgressive", &CStates::setHProgressive)
        .def("getHTransfer", &CStates::getHTransfer)
        .def("setHTransfer", &CStates::setHTransfer)
        .def("getHSnow", &CStates::getHSnow)
        .def("setHSnow", &CStates::setHSnow)
        .def("getRSnow", &CStates::getRSnow)
        .def("setRSnow", &CStates::setRSnow)
        .def("getHGroundwater", &CStates::getHGroundwater)
        .def("setHGroundwater", &CStates::setHGroundwater);
}