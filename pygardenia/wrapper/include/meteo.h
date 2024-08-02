#include "custom_type.h"

class CMeteo {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CMeteo(bool alloc);
        ~CMeteo();
        void setColumns(IntVector &v);
        IntVector getColumns();
        void setWeights(FloatVector &v);
        FloatVector getWeights();
};