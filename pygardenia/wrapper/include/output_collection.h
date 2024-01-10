#include <nanobind/stl/vector.h>
#include "datetime_f.h"
#include "output.h"
#include "metrics.h"

using DatesVector = std::vector<CDatetime_f *>;
using MetricsWatertableVector = std::vector<CMetricsWatertable *>;
using MetricsRiverflowVector = std::vector<CMetricsRiverflow *>;

class COutputCollection {
    private:
        bool _alloc;

    public:
        void *_ptr;
        COutputCollection(bool alloc);
        ~COutputCollection();
        COutput getRiverflow();
        COutput getWatertable();
        MetricsWatertableVector getMetricsWatertable();
        MetricsRiverflowVector getMetricsRiverflow();
        MetricsWatertableVector getMetricsOptiWatertable();
        MetricsRiverflowVector getMetricsOptiRiverflow();
        DatesVector getDates();
};