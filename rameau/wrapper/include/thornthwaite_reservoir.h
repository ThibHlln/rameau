#include "parameter.h"
#include <nanobind/nanobind.h>

namespace nb = nanobind;
using namespace nb::literals;

class CThornthwaiteReservoir {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CThornthwaiteReservoir(bool alloc);
        ~CThornthwaiteReservoir();
        void setCapacity(CParameter &v);
        CParameter getCapacity();
        void setSoilMoistureStorage(float v);
        float getSoilMoistureStorage();
        nb::dict production(float rain, float pet);
};