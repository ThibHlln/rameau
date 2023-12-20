#include <nanobind/nanobind.h>
#include "parameter.h"

namespace nb = nanobind;

class CPumpingReservoir {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CPumpingReservoir(bool alloc);
        ~CPumpingReservoir();
        void setHalflifeRise(CParameter &v);
        CParameter getHalflifeRise();
        void setHalflifeFall(CParameter &v);
        CParameter getHalflifeFall();
        void setCoefficient(CParameter &v);
        CParameter getCoefficient();
};