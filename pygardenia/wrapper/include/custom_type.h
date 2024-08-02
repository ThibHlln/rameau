#ifndef CCUSTOMTYPE
#define CCUSTOMTYPE
#include <nanobind/nanobind.h>
#include <nanobind/stl/vector.h>
#include <nanobind/stl/array.h>
#include <nanobind/ndarray.h>
#include "datetime_f.h"

namespace nb = nanobind;

using DatesVector = std::vector<CDatetime_f *>;
using IntVector = std::vector<int>;
using FloatVector = std::vector<float>;
using GetFloatNDArray2 = nb::ndarray<nb::numpy, float, nb::ndim<2>>;
using FloatArray2 = std::array<float, 2>;

#endif