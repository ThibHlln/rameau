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