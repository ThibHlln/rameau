#include "parameter.h"
#include <nanobind/nanobind.h>

namespace nb = nanobind;
using namespace nb::literals;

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
        void setSoilMoistureStorage(float v);
        float getSoilMoistureStorage();
        nb::dict production(float rain, float pet);
};