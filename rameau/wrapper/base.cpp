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
#include <iostream>

#include "base.h"

namespace nb = nanobind;
using namespace nb::literals;
using namespace std;

AbstractObject::AbstractObject(int id_object, bool alloc = true) {
    _alloc = alloc;
    _id_object = id_object;
    if (_alloc) {
        wrapper_alloc(&_ptr, &id_object);
    }
}
AbstractObject::~AbstractObject() {
    if (_alloc) {
        wrapper_dealloc(&_ptr, &_id_object);
        _ptr = nullptr;
    }
}

float AbstractObject::getFloat(int id_val) {
    float val;
    wrapper_get_float(&_ptr, &_id_object, &val, &id_val);
    return val;
}

void AbstractObject::setFloat(float &val, int id_val) {
    wrapper_set_float(&_ptr, &_id_object, &val, &id_val);
}

int AbstractObject::getInt(int id_val) {
    int val;
    wrapper_get_int(&_ptr, &_id_object, &val, &id_val);
    return val;
}

void AbstractObject::setInt(int &val, int id_val) {
    wrapper_set_int(&_ptr, &_id_object, &val, &id_val);
}

bool AbstractObject::getBool(int id_val) {
    bool val;
    wrapper_get_bool(&_ptr, &_id_object, &val, &id_val);
    return val;
}

void AbstractObject::setBool(bool &val, int id_val) {
    wrapper_set_bool(&_ptr, &_id_object, &val, &id_val);
}

template <typename T> T AbstractObject::getDerivedType(int val_id) {
    T val(false);
    wrapper_get_derived_type(&_ptr, &_id_object, &val._ptr, &val._id_object, &val_id);
    return val;
}

template <typename T> void AbstractObject::setDerivedType(T &val, int val_id) {
    wrapper_set_derived_type(&_ptr, &_id_object, &val._ptr, &val._id_object, &val_id);
}

void AbstractObject::setString(std::string &val, int val_id) {
    int d = val.length();
    wrapper_set_string(&_ptr, &_id_object, &d, val.data(), &val_id);
}

std::string AbstractObject::getString(int val_id) {
    int val_len;
    wrapper_get_string_size(&_ptr, &_id_object, &val_len, &val_id);
    char* val = (char *)malloc((val_len + 1) * sizeof(char));
    wrapper_get_string(&_ptr, &_id_object, &val_len, val, &val_id);
    std::string s = val;
    free(val);
    return s;
}

void init_abstract_object(nb::module_ &m) {
    nb::class_<AbstractObject>(m, "AbstractObject")
        .def("getFloat", &AbstractObject::getFloat)
        .def("setFloat", &AbstractObject::setFloat)
        .def("getInt", &AbstractObject::getInt)
        .def("setInt", &AbstractObject::setInt)
        .def("getBool", &AbstractObject::getBool)
        .def("setBool", &AbstractObject::setBool)
        .def("getParameter", &AbstractObject::getDerivedType<CParameter>)
        .def("setParameter", &AbstractObject::setDerivedType<CParameter>)
        .def("getForecastParameter", &AbstractObject::getDerivedType<CForecastParameter>)
        .def("setForecastParameter", &AbstractObject::setDerivedType<CForecastParameter>)
        .def("getString", &AbstractObject::getString)
        .def("setString", &AbstractObject::setString);
    nb::class_<CParameter, AbstractObject>(m, "CParameter")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CCorrection, AbstractObject>(m, "CCorrection")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CDegreeDay, AbstractObject>(m, "CDegreeDay")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CFiles, AbstractObject>(m, "CFiles")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CForecastParameter, AbstractObject>(m, "CForecastParameter")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CForecastCorrection, AbstractObject>(m, "CForecastCorrection")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<COutputSettings, AbstractObject>(m, "COutputSettings")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<COverflow, AbstractObject>(m, "COverflow")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CSnowCorrection, AbstractObject>(m, "CSnowCorrection")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CStorage, AbstractObject>(m, "CStorage")
        .def(nb::init<bool>(), "alloc"_a = true);
}
