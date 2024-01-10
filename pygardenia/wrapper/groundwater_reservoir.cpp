#include <nanobind/nanobind.h>
#include "groundwater_reservoir.h"
#include <iostream>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void groundwater_reservoir_alloc(void *ptr);
extern "C" void groundwater_reservoir_dealloc(void *ptr);
extern "C" void groundwater_reservoir_get_halflife_baseflow(void *ptr, void *ptr1);
extern "C" void groundwater_reservoir_set_halflife_baseflow(void *ptr, void *ptr1);
extern "C" void groundwater_reservoir_get_halflife_drainage(void *ptr, void *ptr1);
extern "C" void groundwater_reservoir_set_halflife_drainage(void *ptr, void *ptr1);
extern "C" void groundwater_reservoir_get_exchanges(void *ptr, void *ptr1);
extern "C" void groundwater_reservoir_set_exchanges(void *ptr, void *ptr1);
extern "C" void groundwater_reservoir_get_overflow(void *ptr, void *ptr1);
extern "C" void groundwater_reservoir_set_overflow(void *ptr, void *ptr1);

CGroundwaterReservoir::CGroundwaterReservoir(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        groundwater_reservoir_alloc(&_ptr);
    }
}

CGroundwaterReservoir::~CGroundwaterReservoir() {
    if (_alloc) {
        groundwater_reservoir_dealloc(&_ptr);
    }
}

void CGroundwaterReservoir::setHalflifeBaseflow(CParameter &v) {
    groundwater_reservoir_set_halflife_baseflow(&_ptr, &v._ptr);
}

CParameter CGroundwaterReservoir::getHalflifeBaseflow() {
    CParameter v(false);
    groundwater_reservoir_get_halflife_baseflow(&_ptr, &v._ptr);
    return v;
}

void CGroundwaterReservoir::setHalflifeDrainage(CParameter &v) {
    groundwater_reservoir_set_halflife_drainage(&_ptr, &v._ptr);
}

CParameter CGroundwaterReservoir::getHalflifeDrainage() {
    CParameter v(false);
    groundwater_reservoir_get_halflife_drainage(&_ptr, &v._ptr);
    return v;
}

void CGroundwaterReservoir::setExchanges(CParameter &v) {
    groundwater_reservoir_set_exchanges(&_ptr, &v._ptr);
}

CParameter CGroundwaterReservoir::getExchanges() {
    CParameter v(false);
    groundwater_reservoir_get_exchanges(&_ptr, &v._ptr);
    return v;
}

void CGroundwaterReservoir::setOverflow(COverflow &v) {
    groundwater_reservoir_set_overflow(&_ptr, &v._ptr);
}

COverflow CGroundwaterReservoir::getOverflow() {
    COverflow v(false);
    groundwater_reservoir_get_overflow(&_ptr, &v._ptr);
    return v;
}

void init_groundwater_reservoir(nb::module_ &m) {
    nb::class_<CGroundwaterReservoir>(m, "CGroundwaterReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getHalflifeBaseflow", &CGroundwaterReservoir::getHalflifeBaseflow)
        .def("setHalflifeBaseflow", &CGroundwaterReservoir::setHalflifeBaseflow)
        .def("getHalflifeDrainage", &CGroundwaterReservoir::getHalflifeDrainage)
        .def("setHalflifeDrainage", &CGroundwaterReservoir::setHalflifeDrainage)
        .def("getExchanges", &CGroundwaterReservoir::getExchanges)
        .def("setExchanges", &CGroundwaterReservoir::setExchanges)
        .def("getOverflow", &CGroundwaterReservoir::getOverflow)
        .def("setOverflow", &CGroundwaterReservoir::setOverflow);
}