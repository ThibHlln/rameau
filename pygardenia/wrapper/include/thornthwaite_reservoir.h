#include <nanobind/nanobind.h>
#include "parameter.h"

namespace nb = nanobind;

class CThornthwaiteReservoir {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CThornthwaiteReservoir(bool alloc);
        ~CThornthwaiteReservoir();
        void setCapacity(CParameter &v);
        CParameter getCapacity();
};