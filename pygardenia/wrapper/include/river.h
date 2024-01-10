#include <nanobind/stl/array.h>
#include "parameter.h"

using FloatArray = std::array<float, 2>;

class CRiver {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CRiver(bool alloc);
        ~CRiver();
        void setArea(CParameter &v);
        CParameter getArea();
        void setMinimumRiverflow(CParameter &v);
        CParameter getMinimumRiverflow();
        void setConcentrationTime(CParameter &v);
        CParameter getConcentrationTime();
        void setPropagationTime(CParameter &v);
        CParameter getPropagationTime();
        void setWeight(float &v);
        float getWeight();
        void setObslim(FloatArray &v);
        FloatArray getObslim();
};