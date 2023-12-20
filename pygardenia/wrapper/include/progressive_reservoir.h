#include <nanobind/nanobind.h>
#include "parameter.h"

namespace nb = nanobind;

class CProgressiveReservoir {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CProgressiveReservoir(bool alloc);
        ~CProgressiveReservoir();
        void setCapacity(CParameter &v);
        CParameter getCapacity();
        void setPetDecrease(bool &v);
        bool getPetDecrease();
};