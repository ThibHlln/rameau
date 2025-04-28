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
#include "input_collection.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void input_collection_alloc(void *ptr);
extern "C" void input_collection_dealloc(void *ptr);
extern "C" void input_collection_get_input(void *ptr, void *ptr1, int *id);
extern "C" void input_collection_set_input(void *ptr, void *ptr1, int *id);
extern "C" void input_collection_get_input_format(void *ptr, void *ptr1);
extern "C" void input_collection_set_input_format(void *ptr, void *ptr1);
extern "C" void input_collection_set_filenames(void *ptr, void *ptr1);
extern "C" void input_collection_get_filenames(void *ptr, void *ptr1);
extern "C" void input_collection_read_data_from_files(void *ptr);
extern "C" void input_collection_get_error(void *ptr, void *ptr1);

CInputCollection::CInputCollection(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        input_collection_alloc(&_ptr);
    }
}

CInputCollection::~CInputCollection() {
    if (_alloc) {
        input_collection_dealloc(&_ptr);
    }
}

void CInputCollection::setInput(CInput &v, int id) {
    input_collection_set_input(&_ptr, &v._ptr, &id);
}

CInput CInputCollection::getInput(int id) {
    CInput v(false);
    input_collection_get_input(&_ptr, &v._ptr, &id);
    return v;
}

void CInputCollection::setInputFormat(CInputFormat &v) {
    input_collection_set_input_format(&_ptr, &v._ptr);
}

CInputFormat CInputCollection::getInputFormat() {
    CInputFormat v(false);
    input_collection_get_input_format(&_ptr, &v._ptr);
    return v;
}

void CInputCollection::setFiles(CFiles &v) {
    input_collection_set_filenames(&_ptr, &v._ptr);
}

CFiles CInputCollection::getFiles() {
    CFiles v(false);
    input_collection_get_filenames(&_ptr, &v._ptr);
    return v;
}

CTomlError CInputCollection::read_data_from_files() {
    input_collection_read_data_from_files(&_ptr);
    CTomlError e(false);
    input_collection_get_error(&_ptr, &e._ptr);
    return e;
}

void init_input_collection(nb::module_ &m) {
    nb::class_<CInputCollection>(m, "CInputCollection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("from_files", &CInputCollection::read_data_from_files)
        .def("getInput", &CInputCollection::getInput)
        .def("setInput", &CInputCollection::setInput)
        .def("getInputFormat", &CInputCollection::getInputFormat)
        .def("setInputFormat", &CInputCollection::setInputFormat)
        .def("getFiles", &CInputCollection::getFiles)
        .def("setFiles", &CInputCollection::setFiles);
}