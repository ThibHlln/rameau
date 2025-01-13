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
#include "degree_day.h"
#include "snow_correction.h"
#include <nanobind/nanobind.h>

namespace nb = nanobind;
using namespace nb::literals;

class CSnowReservoir {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CSnowReservoir(bool alloc);
        ~CSnowReservoir();
        void setRetention(CParameter &v);
        CParameter getRetention();
        void setMelting(CParameter &v);
        CParameter getMelting();
        void setDegreeDay(CDegreeDay &v);
        CDegreeDay getDegreeDay();
        void setSnowCorrection(CSnowCorrection &v);
        CSnowCorrection getSnowCorrection();
        void setSnowDepth(float v);
        float getSnowDepth();
        void setWaterRetention(float v);
        float getWaterRetention();
        nb::dict production(float rain, float pet, float snow,
            float temp, int deltat);
};