#include <nanobind/nanobind.h>
#include "my_chrono.h"
#include <nanobind/stl/vector.h>
#include <nanobind/ndarray.h>
#include "datetime_f.h"

namespace nb = nanobind;

using SetFloatNDArray = nb::ndarray<float, nb::ndim<2>>;
using GetFloatNDArray = nb::ndarray<nb::numpy, float, nb::ndim<2>>;
using DatesVector = std::vector<CDatetime_f *>;

class CInput {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CInput(bool alloc);
        ~CInput();
        void setNodata(int &v);
        int getNodata();
        void setData(SetFloatNDArray &v);
        GetFloatNDArray getData();
        void setDates(DatesVector &v);
        DatesVector getDates();
};