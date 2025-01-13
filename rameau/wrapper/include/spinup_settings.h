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
#ifndef SPINUPSETTINGS
#define SPINUPSETTINGS
#include "custom_type.h"

class CSpinupSettings {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CSpinupSettings(bool alloc);
        ~CSpinupSettings();
        void setStartingDate(datetime &v);
        datetime getStartingDate();
        void setEndingDate(datetime &v);
        datetime getEndingDate();
        void setMethod(std::string &s);
        void setCycles(int &v);
        int getCycles();
};
#endif