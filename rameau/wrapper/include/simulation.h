#ifndef CSIMULATION
#define CSIMULATION
#include "output_collection.h"
#include "input_collection.h"
#include "states_collection.h"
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
        CInputCollection getInputs();
        COutputCollection getOutputs();
        CSimulationSettings getSimulationSettings();
        void run(int istart, int iend, bool update_param);
        void watertable_simulation(int istep);
        CStatesCollection getStates(int istep);
        void setStates(CStatesCollection &v, int istep, bool only_levels);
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
#endif