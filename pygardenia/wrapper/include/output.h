#ifndef COUTPUT
#define COUTPUT
#include <nanobind/nanobind.h>
#include <nanobind/ndarray.h>

namespace nb = nanobind;

using OSetFloatNDArray = nb::ndarray<float, nb::ndim<2>, nb::f_contig>;
using GetFloatNDArray = nb::ndarray<nb::numpy, float, nb::ndim<2>>;

class COutput {
    private:
        bool _alloc;

    public:
        void *_ptr;
        COutput(bool alloc);
        ~COutput();
        GetFloatNDArray getData();
};
#endif