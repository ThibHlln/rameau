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
extern "C" void states_get_array_size(void *ptr, int *id, int *d);
extern "C" void states_get_array(void *ptr, float *val, int *id, int *d);
extern "C" void states_set_array(void *ptr, float *val, int *id, int *d);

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

void CStates::setArray(FloatVector &v, int &id) {
    int d = v.size();
    states_set_array(&_ptr, v.data(), &id, &d);
}

FloatVector CStates::getArray(int &id) {
    int d;
    states_get_array_size(&_ptr, &id, &d);
    FloatVector v(d);
    states_get_array(&_ptr, v.data(), &id, &d);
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
        .def("getArray", &CStates::getArray)
        .def("setArray", &CStates::setArray);
}