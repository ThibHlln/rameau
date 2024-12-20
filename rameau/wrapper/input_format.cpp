#include <nanobind/nanobind.h>
#include <nanobind/stl/chrono.h>
#include "input_format.h"
#include "datetime_f.h"
#include "helpers_timedelta.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void input_format_alloc(void *ptr);
extern "C" void input_format_dealloc(void *ptr);
extern "C" void input_format_get_meteo_files(void *ptr, bool *val);
extern "C" void input_format_set_meteo_files(void *ptr, bool *val);
extern "C" void input_format_get_starting_date(void *ptr, void *ptr2);
extern "C" void input_format_set_starting_date(void *ptr, void *ptr2);
extern "C" void input_format_get_tstep(void *ptr, int *val);
extern "C" void input_format_set_tstep(void *ptr, int *val);

CInputFormat::CInputFormat(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        input_format_alloc(&_ptr);
    }
}

CInputFormat::~CInputFormat() {
    if (_alloc) {
        input_format_dealloc(&_ptr);
    }
}

void CInputFormat::setMeteoFiles(bool &v) {
    input_format_set_meteo_files(&_ptr, &v);
}

bool CInputFormat::getMeteoFiles() {
    bool v;
    input_format_get_meteo_files(&_ptr, &v);
    return v;
}

void CInputFormat::setStartingDate(datetime &v) {
    CDatetime_f date_f(true);
    date_f.setDatetime(v);
    input_format_set_starting_date(&_ptr, &date_f._ptr);
}

datetime CInputFormat::getStartingDate() {
    CDatetime_f date_f(false);
    input_format_get_starting_date(&_ptr, &date_f._ptr);
    datetime date = date_f.getDatetime();
    return date;
}

void CInputFormat::setTstep(duration<int> &dt) {
    int v = duration_to_int(dt);
    input_format_set_tstep(&_ptr, &v);
}

duration<int> CInputFormat::getTstep() {
    int v;
    input_format_get_tstep(&_ptr, &v);
    duration dt = int_to_duration(v);
    return dt;
}

void init_input_format(nb::module_ &m) {
    nb::class_<CInputFormat>(m, "CInputFormat")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getMeteoFiles", &CInputFormat::getMeteoFiles)
        .def("setMeteoFiles", &CInputFormat::setMeteoFiles)
        .def("getStartingDate", &CInputFormat::getStartingDate)
        .def("setStartingDate", &CInputFormat::setStartingDate)
        .def("getTimeStep", &CInputFormat::getTstep)
        .def("setTimeStep", &CInputFormat::setTstep);
}