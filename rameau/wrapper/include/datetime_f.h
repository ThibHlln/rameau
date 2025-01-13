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
#ifndef CDATETIME_F
#define CDATETIME_F
#include <nanobind/stl/map.h>
#include <nanobind/stl/string.h>

using datetime = std::map<std::string, int>;

class CDatetime_f {
    public:
        void *_ptr;
        bool _alloc;
        CDatetime_f(bool alloc);
        ~CDatetime_f();
        datetime getDatetime();
        void setDatetime(datetime &tp);
};

#endif