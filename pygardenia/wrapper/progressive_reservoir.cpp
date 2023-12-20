#include <nanobind/nanobind.h>
#include "progressive_reservoir.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void edijatno_reservoir_alloc(void *ptr);
extern "C" void edijatno_reservoir_dealloc(void *ptr);
extern "C" void edijatno_reservoir_get_capacity(void *ptr, void *ptr1);
extern "C" void edijatno_reservoir_set_capacity(void *ptr, void *ptr1);
extern "C" void edijatno_reservoir_get_pet_decrease(void *ptr, bool *v);
extern "C" void edijatno_reservoir_set_pet_decrease(void *ptr, bool *v);

CProgressiveReservoir::CProgressiveReservoir(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        edijatno_reservoir_alloc(&_ptr);
    }
}

CProgressiveReservoir::~CProgressiveReservoir() {
    if (_alloc) {
        edijatno_reservoir_dealloc(&_ptr);
    }
}

void CProgressiveReservoir::setCapacity(CParameter &v) {
    edijatno_reservoir_set_capacity(&_ptr, &v._ptr);
}

CParameter CProgressiveReservoir::getCapacity() {
    CParameter v(false);
    edijatno_reservoir_get_capacity(&_ptr, &v._ptr);
    return v;
}

void CProgressiveReservoir::setPetDecrease(bool &v) {
    edijatno_reservoir_set_pet_decrease(&_ptr, &v);
}

bool CProgressiveReservoir::getPetDecrease() {
    bool v;
    edijatno_reservoir_get_pet_decrease(&_ptr, &v);
    return v;
}


void init_progressive_reservoir(nb::module_ &m) {
    nb::class_<CProgressiveReservoir>(m, "CProgressiveReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def_prop_rw("__capacity",
            [](CProgressiveReservoir &t) { return t.getCapacity(); },
            [](CProgressiveReservoir &t, CParameter &v) { t.setCapacity(v); }
        )
        .def_prop_rw("pet_decrease",
            [](CProgressiveReservoir &t) { return t.getPetDecrease(); },
            [](CProgressiveReservoir &t, bool &v) { t.setPetDecrease(v); }
        );
}