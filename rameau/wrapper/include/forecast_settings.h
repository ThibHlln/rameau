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
#ifndef CFORECASTSETTINGS
#define CFORECASTSETTINGS
#include "custom_type.h"
#include <nanobind/stl/chrono.h>

using namespace std::chrono;

class CForecastSettings {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CForecastSettings(bool alloc);
        ~CForecastSettings();
        void setQuantilesOutput(bool &v);
        bool getQuantilesOutput();
        void setEmissionDate(datetime &v);
        datetime getEmissionDate();
        void setPumpingDate(datetime &v);
        datetime getPumpingDate();
        void setScope(duration<int> &v);
        duration<int> getScope();
        void setNoRain(bool &v);
        bool getNoRain();
        void setYearMembers(IntVector &v);
        IntVector getYearMembers();
        void setQuantiles(IntVector &v);
        IntVector getQuantiles();
        void setCorrection(std::string &s);
        std::string getCorrection();
};

#endif