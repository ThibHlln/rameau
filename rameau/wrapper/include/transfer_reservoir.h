#include "overflow.h"
#include <nanobind/nanobind.h>

namespace nb = nanobind;
using namespace nb::literals;

class CTransferReservoir {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CTransferReservoir(bool alloc);
        ~CTransferReservoir();
        void setRunsee(CParameter &v);
        CParameter getRunsee();
        void setHalflife(CParameter &v);
        CParameter getHalflife();
        void setOverflow(COverflow &v);
        COverflow getOverflow();
        void setH(float v);
        float getH();
        nb::dict transfer(float effective_rainfall, int deltat);
};