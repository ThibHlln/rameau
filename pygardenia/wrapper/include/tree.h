#include <nanobind/ndarray.h>
#include <nanobind/stl/string.h>
#include <nanobind/stl/unordered_map.h>
#include "basin.h"

namespace nb = nanobind;

using BasinVector = std::vector<CBasin *>;
using SetIntNDArray = nb::ndarray<int, nb::shape<3, nb::any>>;
using GetIntNDArray = nb::ndarray<nb::numpy, int, nb::shape<3, nb::any>>;

class CTree {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CTree(bool alloc);
        ~CTree();
        void setBasins(BasinVector &v);
        BasinVector getBasins();
        void setConnection(SetIntNDArray &v);
        GetIntNDArray getConnection();
};