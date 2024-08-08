#ifndef CINPUT
#define CINPUT
#include "custom_type.h"

using SetFloatNDArray = nb::ndarray<float, nb::ndim<2>>;

class CInput {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CInput(bool alloc);
        ~CInput();
        void setNodata(float &v);
        float getNodata();
        void setData(SetFloatNDArray &v);
        GetFloatNDArray2 getData();
        void setDates(DatesVector &v);
        DatesVector getDates();
};
#endif