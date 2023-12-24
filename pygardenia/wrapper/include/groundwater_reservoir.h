#include <nanobind/nanobind.h>
#include "overflow.h"

namespace nb = nanobind;

class CGroundwaterReservoir {
    private:

    public:
        bool _alloc;
        void *_ptr;
        CGroundwaterReservoir(bool alloc);
        CGroundwaterReservoir(const CGroundwaterReservoir& rhs);
        ~CGroundwaterReservoir();
        void setHalflifeBaseflow(CParameter &v);
        CParameter getHalflifeBaseflow();
        void setHalflifeDrainage(CParameter &v);
        CParameter getHalflifeDrainage();
        void setExchanges(CParameter &v);
        CParameter getExchanges();
        void setOverflow(COverflow &v);
        COverflow getOverflow();
};