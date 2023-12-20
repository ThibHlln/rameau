#include <nanobind/nanobind.h>
#include "thornthwaite_reservoir.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void thornthwaite_reservoir_alloc(void *ptr);
extern "C" void thornthwaite_reservoir_dealloc(void *ptr);
extern "C" void thornthwaite_reservoir_get_capacity(void *ptr, void *ptr1);
extern "C" void thornthwaite_reservoir_set_capacity(void *ptr, void *ptr1);

CThornthwaiteReservoir::CThornthwaiteReservoir(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        thornthwaite_reservoir_alloc(&_ptr);
    }
}

CThornthwaiteReservoir::~CThornthwaiteReservoir() {
    if (_alloc) {
        thornthwaite_reservoir_dealloc(&_ptr);
    }
}

void CThornthwaiteReservoir::setCapacity(CParameter &v) {
    thornthwaite_reservoir_set_capacity(&_ptr, &v._ptr);
}

CParameter CThornthwaiteReservoir::getCapacity() {
    CParameter v(false);
    thornthwaite_reservoir_get_capacity(&_ptr, &v._ptr);
    return v;
}


void init_thornthwaite_reservoir(nb::module_ &m) {
    nb::class_<CThornthwaiteReservoir>(m, "CThornthwaiteReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def_prop_rw("__capacity",
            [](CThornthwaiteReservoir &t) { return t.getCapacity(); },
            [](CThornthwaiteReservoir &t, CParameter &v) { t.setCapacity(v); }
        );
}