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