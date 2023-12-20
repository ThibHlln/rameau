#include <nanobind/nanobind.h>
#include "transfer_reservoir.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void transfer_reservoir_alloc(void *ptr);
extern "C" void transfer_reservoir_dealloc(void *ptr);
extern "C" void transfer_reservoir_get_halflife(void *ptr, void *ptr1);
extern "C" void transfer_reservoir_set_halflife(void *ptr, void *ptr1);
extern "C" void transfer_reservoir_get_runsee(void *ptr, void *ptr1);
extern "C" void transfer_reservoir_set_runsee(void *ptr, void *ptr1);
extern "C" void transfer_reservoir_get_overflow(void *ptr, void *ptr1);
extern "C" void transfer_reservoir_set_overflow(void *ptr, void *ptr1);

CTransferReservoir::CTransferReservoir(bool alloc) {
    _alloc = alloc;
    if (_alloc) {
        transfer_reservoir_alloc(&_ptr);
    }
}

CTransferReservoir::~CTransferReservoir() {
    if (_alloc) {
        transfer_reservoir_dealloc(&_ptr);
    }
}

void CTransferReservoir::setHalflife(CParameter &v) {
    transfer_reservoir_set_halflife(&_ptr, &v._ptr);
}

CParameter CTransferReservoir::getHalflife() {
    CParameter v(false);
    transfer_reservoir_get_halflife(&_ptr, &v._ptr);
    return v;
}

void CTransferReservoir::setRunsee(CParameter &v) {
    transfer_reservoir_set_runsee(&_ptr, &v._ptr);
}

CParameter CTransferReservoir::getRunsee() {
    CParameter v(false);
    transfer_reservoir_get_runsee(&_ptr, &v._ptr);
    return v;
}

void CTransferReservoir::setOverflow(COverflow &v) {
    transfer_reservoir_set_overflow(&_ptr, &v._ptr);
}

COverflow CTransferReservoir::getOverflow() {
    COverflow v(false);
    transfer_reservoir_get_overflow(&_ptr, &v._ptr);
    return v;
}

void init_transfer_reservoir(nb::module_ &m) {
    nb::class_<CTransferReservoir>(m, "CTransferReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def_prop_rw("__halflife",
            [](CTransferReservoir &t) { return t.getHalflife(); },
            [](CTransferReservoir &t, CParameter &v) { t.setHalflife(v); }
        )
        .def_prop_rw("__runsee",
            [](CTransferReservoir &t) { return t.getRunsee(); },
            [](CTransferReservoir &t, CParameter &v) { t.setRunsee(v); }
        )
        .def_prop_rw("__overflow",
            [](CTransferReservoir &t) { return t.getOverflow(); },
            [](CTransferReservoir &t, COverflow &v) { t.setOverflow(v); }
        );
}