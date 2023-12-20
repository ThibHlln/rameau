#include <nanobind/nanobind.h>
#include <nanobind/stl/vector.h>
#include <nanobind/stl/array.h>
#include "storage.h"
#include "groundwater_reservoir.h"

namespace nb = nanobind;

using FloatArray = std::array<float, 2>;
using GwResVector = std::vector<CGroundwaterReservoir>;

class CGroundwater {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CGroundwater(bool alloc);
        ~CGroundwater();
        void setReservoirs(GwResVector &v);
        GwResVector getReservoirs();
        void setWeight(float &v);
        float getWeight();
        void setBaseLevel(CParameter &v);
        CParameter getBaseLevel();
        void setObservedReservoir(int &v);
        int getObservedReservoir();
        void setStorage(CParameter &v);
        CParameter getStorage();
        void setObslim(FloatArray &v);
        FloatArray getObslim();
};