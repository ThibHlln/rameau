#include <nanobind/stl/vector.h>
#include "datetime_f.h"
#include "output.h"

using DatesVector = std::vector<CDatetime_f *>;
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