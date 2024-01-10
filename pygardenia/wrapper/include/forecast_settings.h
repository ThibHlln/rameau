#pragma once
#include <nanobind/stl/vector.h>
#include <nanobind/stl/string.h>
#include <nanobind/stl/chrono.h>
#include "datetime_f.h"

using namespace std::chrono;
using IntVector = std::vector<int>;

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