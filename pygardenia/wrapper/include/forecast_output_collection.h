#include <nanobind/stl/vector.h>
#include "custom_type.h"
#include "output.h"

using OutputVector = std::vector<COutput *>;

class CForecastOutputCollection {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CForecastOutputCollection(bool alloc);
        ~CForecastOutputCollection();
        OutputVector getRiverflow();
        OutputVector getWatertable();
        DatesVector getDates();
};