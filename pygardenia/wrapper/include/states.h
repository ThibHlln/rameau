#include <nanobind/stl/vector.h>

using FloatVector = std::vector<float>;

class CStates {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CStates(bool alloc);
        ~CStates();
        void setHThornthwaite(float &v);
        float getHThornthwaite();
        void setHProgressive(float &v);
        float getHProgressive();
        void setHTransfer(float &v);
        float getHTransfer();
        void setHSnow(float &v);
        float getHSnow();
        void setRSnow(float &v);
        float getRSnow();
        void setArray(FloatVector &v, int &id);
        FloatVector getArray(int &id);
};