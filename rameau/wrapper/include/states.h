#include "custom_type.h"

class CStates {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CStates(bool alloc);
        ~CStates();
        void setFloat(float &v, int &id);
        float getFloat(int &id);
        void setArray(FloatVector &v, int &id);
        FloatVector getArray(int &id);
};