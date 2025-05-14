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
#include "base.h"

extern "C" void input_collection_read_data_from_files(void *ptr);

CTomlError CInputCollection::from_files() {
    input_collection_read_data_from_files(&_ptr);
    CTomlError e(false);
    int val_id = 0;
    wrapper_get_derived_type(&_ptr, &_id_object, &e._ptr, &e._id_object, &val_id);
    return e;
}

void init_input_collection(nb::module_ &m) {
    nb::class_<CInputCollection>(m, "CInputCollection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("from_files", &CInputCollection::from_files);
}