#include <nanobind/stl/vector.h>

using FloatVector = std::vector<float>;
using IntVector = std::vector<int>;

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