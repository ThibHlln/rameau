#include "custom_type.h"
#include "output.h"
#include "states_collection.h"
#include "metrics.h"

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
        CStatesCollection getFinalStates();
        MetricsWatertableVector getMetricsWatertable();
        MetricsRiverflowVector getMetricsRiverflow();
        MetricsWatertableVector getMetricsOptiWatertable();
        MetricsRiverflowVector getMetricsOptiRiverflow();
        DatesVector getDates();
};