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
#ifndef OPTIMIZATIONSETTINGS
#define OPTIMIZATIONSETTINGS
#include "custom_type.h"

class COptimizationSettings {
    private:
        bool _alloc;

    public:
        void *_ptr;
        COptimizationSettings(bool alloc);
        ~COptimizationSettings();
        void setMaxit(int &v);
        int getMaxit();
        void setVerbose(bool &v);
        bool getVerbose();
        void setStartingDate(datetime &v);
        datetime getStartingDate();
        void setEndingDate(datetime &v);
        datetime getEndingDate();
        void setMethod(std::string &s);
        std::string getMethod();
        void setTransformation(std::string &s);
        std::string getTransformation();
        void setObjectiveFunction(std::string &s);
        std::string getObjectiveFunction();
        void setSelectedWatersheds(IntVector &v);
        IntVector getSelectedWatersheds();
};
#endif