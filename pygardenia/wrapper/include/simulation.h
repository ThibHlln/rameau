#include "output_collection.h"
#include "forecast_output_collection.h"
#include "tree.h"
#include "optimization_settings.h"
#include "simulation_settings.h"
#include "forecast_settings.h"

class CSimulation {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CSimulation();
        CSimulation(bool alloc);
        ~CSimulation();
        CTree getTree();
        COutputCollection getOutputs();
        CSimulationSettings getSimulationSettings();
};

class COptiSimulation : public CSimulation {
    private:
        bool _alloc;

    public:
        COptiSimulation();
        COptiSimulation(bool alloc);
        COptimizationSettings getOptimizationSettings();
};

class CForecastSimulation : public COptiSimulation {
    private:
        bool _alloc;

    public:
        CForecastSimulation(bool alloc);
        CForecastSettings getForecastSettings();
        CForecastOutputCollection getForecastOutputs();
};