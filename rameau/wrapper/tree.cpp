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

extern "C" void tree_get_connection(void *ptr, void *ptr1, int* d);
extern "C" void tree_set_connection(void *ptr, void *ptr1, int *d);
extern "C" void tree_get_steps_to_update(void *ptr, int *ibas, int *d, float *val);
extern "C" void tree_get_steps_to_update_size(void *ptr, int *ibas, int *d);
extern "C" void tree_get_int(void *ptr, int *val, int *id);


void CTree::setConnection(SetIntNDArray &v) {
    int d[2] = {int(v.shape(0)), int(v.shape(1))};
    tree_set_connection(&_ptr, d, v.data());
}

GetIntNDArray CTree::getConnection() {
    int d = 0;
    int val_id = 0;
    wrapper_get_vector_size_derived_type(&_ptr, &_id_object, &d, &val_id);

    int *arr = new int [5 * d] {};
    int d2[2] = {5, d};
    tree_get_connection(&_ptr, d2, arr);
    size_t shape[2] = {size_t(d2[0]), size_t(d2[1])};
    int64_t strides[2] = {1, d2[0]};
    nb::capsule owner(arr, [](void *p) noexcept {
        delete[] (int *) p;
    });
    GetIntNDArray v(arr, 2, shape, owner, strides);
    return v;
}

GetFloatNDArray2 CTree::getStepsToUpdate(int ibas) {
    int d[2];
    tree_get_steps_to_update_size(&_ptr, &ibas, d);
    
    float *arr = new float [d[0] * d[1]] {};
    tree_get_steps_to_update(&_ptr, &ibas, d, arr);

    size_t shape[2] = {size_t(d[0]), size_t(d[1])};
    int64_t strides[2] = {1, d[0]};

    nb::capsule owner(arr, [](void *p) noexcept {
        delete[] (int *) p;
    });
    GetFloatNDArray2 v(arr, 2, shape, owner, strides);
    return v;
}