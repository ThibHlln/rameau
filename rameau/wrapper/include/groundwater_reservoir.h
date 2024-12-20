#include "overflow.h"
#include <nanobind/nanobind.h>

namespace nb = nanobind;
using namespace nb::literals;

class CGroundwaterReservoir {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CGroundwaterReservoir(bool alloc);
        ~CGroundwaterReservoir();
        void setHalflifeBaseflow(CParameter &v);
        CParameter getHalflifeBaseflow();
        void setHalflifeDrainage(CParameter &v);
        CParameter getHalflifeDrainage();
        void setExchanges(CParameter &v);
        CParameter getExchanges();
        void setOverflow(COverflow &v);
        COverflow getOverflow();
        void setH(float v);
        float getH();
        nb::dict transfer(float seepage, int deltat);
};