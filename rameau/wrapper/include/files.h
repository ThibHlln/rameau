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
#ifndef CFILES
#define CFILES
#include <nanobind/stl/string.h>

class CFiles {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CFiles(bool alloc);
        ~CFiles();
        void setRainfall(std::string &s);
        std::string getRainfall();
        void setPet(std::string &s);
        std::string getPet();
        void setTemperature(std::string &s);
        std::string getTemperature();
        void setSnow(std::string &s);
        std::string getSnow();
        void setRiverobs(std::string &s);
        std::string getRiverobs();
        void setRiverpumping(std::string &s);
        std::string getRiverpumping();
        void setGroundwaterobs(std::string &s);
        std::string getGroundwaterobs();
        void setGroundwaterpumping(std::string &s);
        std::string getGroundwaterpumping();
        void setTree(std::string &s);
        std::string getTree();
        void setStates(std::string &s);
        std::string getStates();
};
#endif