#include "degree_day.h"
#include "snow_correction.h"
#include <nanobind/nanobind.h>

namespace nb = nanobind;
using namespace nb::literals;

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
        void setSnowDepth(float v);
        float getSnowDepth();
        void setWaterRetention(float v);
        float getWaterRetention();
        nb::dict production(float rain, float pet, float snow,
            float temp, int deltat);
};