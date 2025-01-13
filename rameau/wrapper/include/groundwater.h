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
#include <nanobind/stl/vector.h>
#include <nanobind/stl/array.h>
#include "storage.h"
#include "groundwater_reservoir.h"

using FloatArray2 = std::array<float, 2>;
using GwResVector = std::vector<CGroundwaterReservoir *>;

class CGroundwater {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CGroundwater(bool alloc);
        ~CGroundwater();
        void setReservoirs(GwResVector &v);
        GwResVector getReservoirs();
        void setWeight(float &v);
        float getWeight();
        void setBaseLevel(CParameter &v);
        CParameter getBaseLevel();
        void setObservedReservoir(int &v);
        int getObservedReservoir();
        void setStorage(CStorage &v);
        CStorage getStorage();
        void setObslim(FloatArray2 &v);
        FloatArray2 getObslim();
};