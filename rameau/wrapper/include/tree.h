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
#include <nanobind/ndarray.h>
#include <nanobind/stl/string.h>
#include <nanobind/stl/unordered_map.h>
#include "watershed.h"

namespace nb = nanobind;

using WatershedVector = std::vector<CWatershed *>;
using SetIntNDArray = nb::ndarray<int, nb::shape<3, nb::any>>;
using GetIntNDArray = nb::ndarray<nb::numpy, int, nb::shape<3, nb::any>>;
using GetIntNDArray2 = nb::ndarray<nb::numpy, int, nb::ndim<2>>;

class CTree {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CTree(bool alloc);
        ~CTree();
        void setWatersheds(WatershedVector &v);
        WatershedVector getWatersheds();
        void setConnection(SetIntNDArray &v);
        GetIntNDArray getConnection();
        GetIntNDArray2 getStepsToUpdate(int ibas);
};