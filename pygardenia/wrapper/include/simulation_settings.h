
#ifndef SIMULATIONSETTINGS
#define SIMULATIONSETTINGS
#include "spinup_settings.h"

class CSimulationSettings {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CSimulationSettings(bool alloc);
        ~CSimulationSettings();
        void setStartingDate(datetime &v);
        datetime getStartingDate();
        void setSpinupSettings(CSpinupSettings &s);
        CSpinupSettings getSpinupSettings();
        void setName(std::string &s);
        std::string getName();
};
#endif