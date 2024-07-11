#include <nanobind/nanobind.h>
#include "thornthwaite_reservoir.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void thornthwaite_reservoir_alloc(void *ptr);
extern "C" void thornthwaite_reservoir_dealloc(void *ptr);
extern "C" void thornthwaite_reservoir_get_capacity(void *ptr, void *ptr1);
extern "C" void thornthwaite_reservoir_set_capacity(void *ptr, void *ptr1);
extern "C" void thornthwaite_reservoir_get_sw(void *ptr, float *v);
extern "C" void thornthwaite_reservoir_set_sw(void *ptr, float *v);
extern "C" void thornthwaite_reservoir_production(void *ptr, float *rain, float *pet, float *runoff, float *aet, float *upet);

CThornthwaiteReservoir::CThornthwaiteReservoir(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        thornthwaite_reservoir_alloc(&_ptr);
    }
}

CThornthwaiteReservoir::~CThornthwaiteReservoir() {
    if (_alloc) {
        thornthwaite_reservoir_dealloc(&_ptr);
    }
}

void CThornthwaiteReservoir::setSoilMoistureStorage(float v) {
    thornthwaite_reservoir_set_sw(&_ptr, &v);
}

float CThornthwaiteReservoir::getSoilMoistureStorage() {
    float v;
    thornthwaite_reservoir_get_sw(&_ptr, &v);
    return v;
}

void CThornthwaiteReservoir::setCapacity(CParameter &v) {
    thornthwaite_reservoir_set_capacity(&_ptr, &v._ptr);
}

CParameter CThornthwaiteReservoir::getCapacity() {
    CParameter v(false);
    thornthwaite_reservoir_get_capacity(&_ptr, &v._ptr);
    return v;
}


nb::dict CThornthwaiteReservoir::production(float rain, float pet) {
    float runoff;
    float aet;
    float upet;
    nb::dict res;
    thornthwaite_reservoir_production(&_ptr, &rain, &pet, &runoff, &aet, &upet);
    res["effective_rainfall"] = runoff;
    res["aet"] = aet;
    res["unsatisfied_pet"] = upet;
    return res;
}


void init_thornthwaite_reservoir(nb::module_ &m) {
    nb::class_<CThornthwaiteReservoir>(m, "CThornthwaiteReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getCapacity", &CThornthwaiteReservoir::getCapacity)
        .def("setCapacity", &CThornthwaiteReservoir::setCapacity)
        .def("production", &CThornthwaiteReservoir::production)
        .def("getSoilMoistureStorage", &CThornthwaiteReservoir::getSoilMoistureStorage)
        .def("setSoilMoistureStorage", &CThornthwaiteReservoir::setSoilMoistureStorage);
}