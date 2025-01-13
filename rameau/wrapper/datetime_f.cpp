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
    datetime date;
    int year;
    int month;
    int day;
    int hour;
    int minute;
    int second;
    int ms;
    datetime_get_datetime(&_ptr,
        &year, &month, &day,
        &hour, &minute, &second, &ms);
    date.insert({"year", year});
    date.insert({"month", month});
    date.insert({"day", day});
    date.insert({"hour", hour});
    date.insert({"minute", minute});
    date.insert({"second", second});
    return date;
}

void CDatetime_f::setDatetime(datetime &tp) {
    datetime_set_datetime(&_ptr,
        &tp["year"], &tp["month"], &tp["day"],
        &tp["hour"], &tp["minute"], &tp["second"], 0
    );
}

void init_datetime_f(nb::module_ &m) {
    nb::class_<CDatetime_f>(m, "CDatetime_f")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getDatetime", &CDatetime_f::getDatetime)
        .def("setDatetime", &CDatetime_f::setDatetime);
}