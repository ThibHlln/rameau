#include <nanobind/stl/vector.h>
#include <nanobind/stl/array.h>
#include "storage.h"
#include "groundwater_reservoir.h"

using FloatArray2 = std::array<float, 2>;
using GwResVector = std::vector<CGroundwaterReservoir *>;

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
        void setStorage(CStorage &v);
        CStorage getStorage();
        void setObslim(FloatArray2 &v);
        FloatArray2 getObslim();
};