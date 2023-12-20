#include <nanobind/nanobind.h>
#include "groundwater_reservoir.h"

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

CGroundwaterReservoir::CGroundwaterReservoir(bool alloc) {
    _alloc = alloc;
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
        //.def_prop_rw("__halflife_baseflow",
        //    [](CGroundwaterReservoir &t) { return t.getHalflifeBaseflow(); },
        //    [](CGroundwaterReservoir &t, CParameter &v) { t.setHalflifeBaseflow(v); }
        //)
        //.def_prop_rw("__halflife_drainage",
        //    [](CGroundwaterReservoir &t) { return t.getHalflifeDrainage(); },
        //    [](CGroundwaterReservoir &t, CParameter &v) { t.setHalflifeDrainage(v); }
        //)
        //.def_prop_rw("__exchanges",
        //    [](CGroundwaterReservoir &t) { return t.getExchanges(); },
        //    [](CGroundwaterReservoir &t, CParameter &v) { t.setExchanges(v); }
        //)
        .def("_getHalflifeBaseflow", &CGroundwaterReservoir::getHalflifeBaseflow)
        .def("_setHalflifeBaseflow", &CGroundwaterReservoir::setHalflifeBaseflow)
        .def("_getHalflifeDrainage", &CGroundwaterReservoir::getHalflifeDrainage)
        .def("_setHalflifeDrainage", &CGroundwaterReservoir::setHalflifeDrainage)
        .def("_getExchanges", &CGroundwaterReservoir::getExchanges)
        .def("_setExchanges", &CGroundwaterReservoir::setExchanges)
        .def("_getOverflow", &CGroundwaterReservoir::getOverflow)
        .def("_setOverflow", &CGroundwaterReservoir::setOverflow);
        //.def_prop_rw("__overflow",
        //    [](CGroundwaterReservoir &t) { return t.getOverflow(); },
        //    [](CGroundwaterReservoir &t, COverflow &v) { t.setOverflow(v); }
        //);
}