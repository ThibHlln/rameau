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
extern "C" void transfer_reservoir_get_h(void *ptr, float *v);
extern "C" void transfer_reservoir_set_h(void *ptr, float *v);
extern "C" void transfer_reservoir_transfer(void *ptr, float *total_runoff, int *deltat,
    float *runoff, float *seepage, float *overflow);

CTransferReservoir::CTransferReservoir(bool alloc) : _alloc { alloc} {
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

void CTransferReservoir::setH(float v) {
    transfer_reservoir_set_h(&_ptr, &v);
}

float CTransferReservoir::getH() {
    float v;
    transfer_reservoir_get_h(&_ptr, &v);
    return v;
}

nb::dict CTransferReservoir::transfer(float total_runoff, int deltat) {
    float runoff;
    float seepage;
    float overflow;
    nb::dict res;
    transfer_reservoir_transfer(&_ptr, &total_runoff, &deltat, &runoff, &seepage, &overflow);
    res["runoff"] = runoff;
    res["seepage"] = seepage;
    res["overflow"] = overflow;
    return res;
}

void init_transfer_reservoir(nb::module_ &m) {
    nb::class_<CTransferReservoir>(m, "CTransferReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getHalflife", &CTransferReservoir::getHalflife)
        .def("setHalflife", &CTransferReservoir::setHalflife)
        .def("getRunsee", &CTransferReservoir::getRunsee)
        .def("setRunsee", &CTransferReservoir::setRunsee)
        .def("getOverflow", &CTransferReservoir::getOverflow)
        .def("setOverflow", &CTransferReservoir::setOverflow)
        .def("getH", &CTransferReservoir::getH)
        .def("setH", &CTransferReservoir::setH)
        .def("transfer", &CTransferReservoir::transfer);
}