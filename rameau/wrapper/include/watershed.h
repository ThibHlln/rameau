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
#include "forecast_correction.h"
#include "river.h"
#include "correction.h"
#include "thornthwaite_reservoir.h"
#include "progressive_reservoir.h"
#include "transfer_reservoir.h"
#include "snow_reservoir.h"
#include "pumping.h"
#include "groundwater.h"
#include "meteo.h"
#include <nanobind/stl/string.h>

class CWatershed {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CWatershed(bool alloc);
        ~CWatershed();
        void setForecastCorrection(CForecastCorrection &v);
        CForecastCorrection getForecastCorrection();
        void setRiver(CRiver &v);
        CRiver getRiver();
        void setCorrection(CCorrection &v);
        CCorrection getCorrection();
        void setThornthwaiteReservoir(CThornthwaiteReservoir &v);
        CThornthwaiteReservoir getThornthwaiteReservoir();
        void setProgressiveReservoir(CProgressiveReservoir &v);
        CProgressiveReservoir getProgressiveReservoir();
        void setTransferReservoir(CTransferReservoir &v);
        CTransferReservoir getTransferReservoir();
        void setSnowReservoir(CSnowReservoir &v);
        CSnowReservoir getSnowReservoir();
        void setPumping(CPumping &v);
        CPumping getPumping();
        void setGroundwater(CGroundwater &v);
        CGroundwater getGroundwater();
        void setMeteo(CMeteo &v);
        CMeteo getMeteo();
        void setName(std::string &s);
        std::string getName();
        void setIsConfluence(bool &v);
        bool getIsConfluence();
        int getInt(int &id);
};