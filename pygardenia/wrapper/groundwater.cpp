#include <nanobind/nanobind.h>
#include "groundwater.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void groundwater_alloc(void *ptr);
extern "C" void groundwater_dealloc(void *ptr);
extern "C" void groundwater_get_baselevel(void *ptr, void *ptr1);
extern "C" void groundwater_set_baselevel(void *ptr, void *ptr1);
extern "C" void groundwater_get_observed_reservoir(void *ptr, int *val);
extern "C" void groundwater_set_observed_reservoir(void *ptr, int *val);
extern "C" void groundwater_get_weight(void *ptr, float *val);
extern "C" void groundwater_set_weight(void *ptr, float *val);
extern "C" void groundwater_get_reservoirs(void *ptr, void *ptr1, int *d);
extern "C" void groundwater_set_reservoirs(void *ptr, void *ptr1, int *d);
extern "C" void groundwater_get_reservoirs_size(void *ptr, int *d);
extern "C" void groundwater_get_storage(void *ptr, void *ptr1);
extern "C" void groundwater_set_storage(void *ptr, void *ptr1);
extern "C" void groundwater_get_obslim(void *ptr, float *val);
extern "C" void groundwater_set_obslim(void *ptr, float *val);

CGroundwater::CGroundwater(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        groundwater_alloc(&_ptr);
    }
}

CGroundwater::~CGroundwater() {
    if (_alloc) {
        groundwater_dealloc(&_ptr);
    }
}

void CGroundwater::setStorage(CParameter &v) {
    groundwater_set_storage(&_ptr, &v._ptr);
}

CParameter CGroundwater::getStorage() {
    CParameter v(false);
    groundwater_get_storage(&_ptr, &v._ptr);
    return v;
}

void CGroundwater::setBaseLevel(CParameter &v) {
    groundwater_set_baselevel(&_ptr, &v._ptr);
}

CParameter CGroundwater::getBaseLevel() {
    CParameter v(false);
    groundwater_get_baselevel(&_ptr, &v._ptr);
    return v;
}

void CGroundwater::setWeight(float &v) {
    groundwater_set_weight(&_ptr, &v);
}

float CGroundwater::getWeight() {
    float v;
    groundwater_get_weight(&_ptr, &v);
    return v;
}

void CGroundwater::setObslim(FloatArray &v) {
    groundwater_set_obslim(&_ptr, v.data());
}

FloatArray CGroundwater::getObslim() {
    FloatArray v;
    groundwater_get_obslim(&_ptr, v.data());
    return v;
}

void CGroundwater::setObservedReservoir(int &v) {
    groundwater_set_observed_reservoir(&_ptr, &v);
}

int CGroundwater::getObservedReservoir() {
    int v;
    groundwater_get_observed_reservoir(&_ptr, &v);
    return v;
}

void CGroundwater::setReservoirs(GwResVector &v) {
    int d = v.size();
    groundwater_set_reservoirs(&_ptr, v.data(), &d);
}

GwResVector CGroundwater::getReservoirs() {
    int d;
    GwResVector v;
    groundwater_get_reservoirs_size(&_ptr, &d);
    void **p = new void* [d];
    groundwater_get_reservoirs(&_ptr, p, &d);
    for (int i = 0; i < d; i++) {
        CGroundwaterReservoir w(false);
        w._ptr = p[i];
        v.push_back(w);
    }
    return v;
}

void init_groundwater(nb::module_ &m) {
    nb::class_<CGroundwater>(m, "CGroundwater")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("_getStorage", &CGroundwater::getStorage)
        .def("_setStorage", &CGroundwater::setStorage)
        .def("_getBaseLevel", &CGroundwater::getBaseLevel)
        .def("_setBaseLevel", &CGroundwater::setBaseLevel)
        .def("_getReservoirs", &CGroundwater::getReservoirs)
        .def("_setReservoirs", &CGroundwater::setReservoirs)
        //.def_prop_rw("__storage",
        //    [](CGroundwater &t) { return t.getStorage(); },
        //    [](CGroundwater &t, CParameter &v) { t.setStorage(v); }
        //)
        //.def_prop_rw("__base_level",
        //    [](CGroundwater &t) { return t.getBaseLevel(); },
        //    [](CGroundwater &t, CParameter &v) { t.setBaseLevel(v); }
        //)
        //.def_prop_rw("__reservoirs",
        //    [](CGroundwater &t) { return t.getReservoirs(); },
        //    [](CGroundwater &t, GwResVector &v) { t.setReservoirs(v); }
        //)
        .def_prop_rw("weight",
            [](CGroundwater &t) { return t.getWeight(); },
            [](CGroundwater &t, float &v) { t.setWeight(v); }
        )
        .def_prop_rw("obslim",
            [](CGroundwater &t) { return t.getObslim(); },
            [](CGroundwater &t, FloatArray &v) { t.setObslim(v); }
        )
        .def_prop_rw("observed_reservoir",
            [](CGroundwater &t) { return t.getObservedReservoir(); },
            [](CGroundwater &t, int &v) { t.setObservedReservoir(v); }
        );
}