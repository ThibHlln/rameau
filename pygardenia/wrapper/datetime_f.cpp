#include <nanobind/nanobind.h>
#include "datetime_f.h"
#include <ctime>
#include <iostream>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void datetime_alloc(void *ptr);
extern "C" void datetime_dealloc(void *ptr);
extern "C" void datetime_get_datetime(void *ptr, int *year,
        int *month, int *day, int *hour,
        int *minute, int *second, int *millisecond
    );
extern "C" void datetime_set_datetime(void *ptr, int *year,
        int *month, int *day, int *hour,
        int *minute, int *second, int *millisecond
    );

CDatetime_f::CDatetime_f(bool alloc) : _alloc {alloc} {
    if (_alloc) {
        datetime_alloc(&_ptr);
    }
}

CDatetime_f::~CDatetime_f() {
    if (_alloc) {
        datetime_dealloc(&_ptr);
    }
}

datetime CDatetime_f::getDatetime() {
    std::tm date;
    int year;
    int month;
    int ms;
    datetime_get_datetime(&_ptr,
        &year, &month, &date.tm_mday,
        &date.tm_hour, &date.tm_min, &date.tm_sec, &ms);
    date.tm_year = year - 1900;
    date.tm_mon = month - 1;
    date.tm_isdst = -1;
    datetime tp = datetime(seconds(std::mktime(&date)));
    return tp;
}

void CDatetime_f::setDatetime(datetime &tp) {
    std::time_t date_t = tp.time_since_epoch().count();
    std::tm *date = std::localtime(&date_t);
    int year = date->tm_year + 1900;
    int month = date->tm_mon + 1;
    datetime_set_datetime(&_ptr,
        &year, &month, &date->tm_mday,
        &date->tm_hour, &date->tm_min, &date->tm_sec, 0
    );
}

void init_datetime_f(nb::module_ &m) {
    nb::class_<CDatetime_f>(m, "CDatetime_f")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getDatetime", &CDatetime_f::getDatetime)
        .def("setDatetime", &CDatetime_f::setDatetime);
}