#include <nanobind/nanobind.h>
#include "spinup_settings.h"
#include "datetime_f.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void spinup_settings_alloc(void *ptr);
extern "C" void spinup_settings_dealloc(void *ptr);
extern "C" void spinup_settings_get_starting_date(void *ptr, void *ptr1);
extern "C" void spinup_settings_set_starting_date(void *ptr, void *ptr1);
extern "C" void spinup_settings_get_ending_date(void *ptr, void *ptr1);
extern "C" void spinup_settings_set_ending_date(void *ptr, void *ptr1);
extern "C" void spinup_settings_get_cycles(void *ptr, int *val);
extern "C" void spinup_settings_set_cycles(void *ptr, int *val);

CSpinupSettings::CSpinupSettings(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        spinup_settings_alloc(&_ptr);
    }
}

CSpinupSettings::~CSpinupSettings() {
    if (_alloc) {
        spinup_settings_dealloc(&_ptr);
    }
}

void CSpinupSettings::setStartingDate(datetime &v) {
    CDatetime_f date_f(true);
    date_f.setDatetime(v);
    spinup_settings_set_starting_date(&_ptr, &date_f._ptr);
}

datetime CSpinupSettings::getStartingDate() {
    CDatetime_f date_f(false);
    spinup_settings_get_starting_date(&_ptr, &date_f._ptr);
    datetime date = date_f.getDatetime();
    return date;
}

void CSpinupSettings::setEndingDate(datetime &v) {
    CDatetime_f date_f(true);
    date_f.setDatetime(v);
    spinup_settings_set_ending_date(&_ptr, &date_f._ptr);
}

datetime CSpinupSettings::getEndingDate() {
    CDatetime_f date_f(false);
    spinup_settings_get_ending_date(&_ptr, &date_f._ptr);
    datetime date = date_f.getDatetime();
    return date;
}

void CSpinupSettings::setCycles(int &v) {
    spinup_settings_set_cycles(&_ptr, &v);
}

int CSpinupSettings::getCycles() {
    int d;
    spinup_settings_get_cycles(&_ptr, &d);
    return d;
}

void init_spinup_settings(nb::module_ &m) {
    nb::class_<CSpinupSettings>(m, "CSpinupSettings")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getStartingDate", &CSpinupSettings::getStartingDate)
        .def("setStartingDate", &CSpinupSettings::setStartingDate)
        .def("getEndingDate", &CSpinupSettings::getEndingDate)
        .def("setEndingDate", &CSpinupSettings::setEndingDate)
        .def("getCycles", &CSpinupSettings::getCycles)
        .def("setCycles", &CSpinupSettings::setCycles);
}