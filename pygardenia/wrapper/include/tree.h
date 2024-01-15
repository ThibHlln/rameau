#include <nanobind/ndarray.h>
#include <nanobind/stl/string.h>
#include <nanobind/stl/unordered_map.h>
#include "watershed.h"

namespace nb = nanobind;

using WatershedVector = std::vector<CWatershed *>;
using SetIntNDArray = nb::ndarray<int, nb::shape<3, nb::any>>;
using GetIntNDArray = nb::ndarray<nb::numpy, int, nb::shape<3, nb::any>>;

class CTree {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CTree(bool alloc);
        ~CTree();
        void setWatersheds(WatershedVector &v);
        WatershedVector getWatersheds();
        void setConnection(SetIntNDArray &v);
        GetIntNDArray getConnection();
};