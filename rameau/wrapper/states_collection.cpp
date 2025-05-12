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

extern "C" void states_collection_get_error(void *ptr, void *ptr1);
extern "C" void states_collection_from_file(void * ptr, char *var, int *len1);
extern "C" void states_collection_to_file(void * ptr, char *var, int *len1, int *ids, int *d);

CTomlError CStatesCollection::from_file(std::string &v) {
    int d = v.size();
    CTomlError e(false);
    states_collection_from_file(&_ptr, v.data(), &d);
    states_collection_get_error(&_ptr, &e._ptr);
    return e;
}

void CStatesCollection::to_file(std::string &v, vector<int> &ids) {
    int d = v.size();
    int d2 = ids.size();
    states_collection_to_file(&_ptr, v.data(), &d, ids.data(), &d2);
}