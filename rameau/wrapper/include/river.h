#include "custom_type.h"
#include "parameter.h"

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
        void setObslim(FloatArray2 &v);
        FloatArray2 getObslim();
        float getFloat(int &id);
        void setFloat(float &v, int &id);
};