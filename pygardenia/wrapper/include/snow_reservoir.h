#include <nanobind/nanobind.h>
#include "degree_day.h"
#include "snow_correction.h"

namespace nb = nanobind;

class CSnowReservoir {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CSnowReservoir(bool alloc);
        ~CSnowReservoir();
        void setRetention(CParameter &v);
        CParameter getRetention();
        void setMelting(CParameter &v);
        CParameter getMelting();
        void setDegreeDay(CDegreeDay &v);
        CDegreeDay getDegreeDay();
        void setSnowCorrection(CSnowCorrection &v);
        CSnowCorrection getSnowCorrection();
};