#ifndef CMODEL
#define CMODEL
#include "states_collection.h"
#include "simulation.h"
#include "error_type.h"
#include <nanobind/stl/tuple.h>
#include <nanobind/stl/string.h>

using SimulationTuple = std::tuple<CSimulation*, CErrorType*>;
using OptiSimulationTuple = std::tuple<COptiSimulation *, CErrorType *>;
using ForecastSimulationTuple = std::tuple<CForecastSimulation *, CErrorType *>;

class CModel {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CModel(bool alloc);
        ~CModel();
        void setTree(CTree &v);
        CTree getTree();
        CErrorType setInputs(CInputCollection &v);
        CInputCollection getInputs();
        void setInitStates(CStatesCollection &v);
        CStatesCollection getInitStates();
        void setSimulationSettings(CSimulationSettings &v);
        CSimulationSettings getSimulationSettings();
        void setOptimizationSettings(COptimizationSettings &v);
        COptimizationSettings getOptimizationSettings();
        void setForecastSettings(CForecastSettings &v);
        CForecastSettings getForecastSettings();
        void setDefaultInitStates();
        SimulationTuple create_simulation();
        SimulationTuple run_simulation();
        OptiSimulationTuple run_optimization(COptimizationSettings &v);
        ForecastSimulationTuple run_forecast(CForecastSettings &v);
        CErrorType to_toml(std::string &v, CTree &t);
        CErrorType from_toml(std::string &v);
};
#endif