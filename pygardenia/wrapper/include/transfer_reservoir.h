#include <nanobind/nanobind.h>
#include "overflow.h"

namespace nb = nanobind;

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
};