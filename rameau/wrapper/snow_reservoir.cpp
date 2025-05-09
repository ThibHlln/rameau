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

extern "C" void snow_reservoir_production(
    void *ptr, float *rain, float *pet,
    float* snow, float* temp, int* deltat, float* soilmelt,
    float* snowmelt, float* runoff, float *aet, float *upet
);

nb::dict CSnowReservoir::production(float rain, float pet, float snow,
    float temp, int deltat) {
    float soilmelt;
    float snowmelt;
    float runoff;
    float aet;
    float upet;
    nb::dict res;
    snow_reservoir_production(&_ptr, &rain, &pet, &snow, &temp, &deltat,
        &soilmelt, &snowmelt, &runoff, &aet, &upet);
    res["snow_melt_to_soil"] = soilmelt;
    res["snow_melt"] = snowmelt;
    res["runoff"] = runoff;
    res["aet"] = aet;
    res["upet"] = upet;
    return res;
}