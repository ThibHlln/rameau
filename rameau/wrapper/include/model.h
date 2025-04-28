/*
Copyright 2025, BRGM

This file is part of Rameau.

Rameau is free software: you can redistribute it and/or modify it under the
terms of the GNU General Public License as published by the Free Software
Foundation, either version 3 of the License, or (at your option) any later
version.

Rameau is distributed in the hope that it will be useful, but WITHOUT ANY
WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
PARTICULAR PURPOSE. See the GNU General Public License for more details.

You should have received a copy of the GNU General Public License along with
Rameau. If not, see <https://www.gnu.org/licenses/>.
*/
#ifndef CMODEL
#define CMODEL
#include "states_collection.h"
#include "simulation.h"
#include "toml_error.h"
#include <nanobind/stl/tuple.h>
#include <nanobind/stl/string.h>

using SimulationTuple = std::tuple<CSimulation*, CTomlError*>;
using OptiSimulationTuple = std::tuple<COptiSimulation *, CTomlError *>;
using ForecastSimulationTuple = std::tuple<CForecastSimulation *, CTomlError *>;

class CModel {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CModel(bool alloc);
        ~CModel();
        void setTree(CTree &v);
        CTree getTree();
        CTomlError setInputs(CInputCollection &v);
        CInputCollection getInputs();
        void setInitStates(CStatesCollection &v);
        CStatesCollection getInitStates();
        void setOutputSettings(COutputSettings &v);
        COutputSettings getOutputSettings();
        void setSimulationSettings(CSimulationSettings &v);
        CSimulationSettings getSimulationSettings();
        void setOptimizationSettings(COptimizationSettings &v);
        COptimizationSettings getOptimizationSettings();
        void setForecastSettings(CForecastSettings &v);
        CForecastSettings getForecastSettings();
        void setDefaultInitStates();
        SimulationTuple create_simulation(CSimulationSettings &v);
        SimulationTuple run_simulation(CSimulationSettings &v);
        OptiSimulationTuple run_optimization(COptimizationSettings &v);
        ForecastSimulationTuple run_forecast(CForecastSettings &v);
        CTomlError to_toml(std::string &v, CTree &t);
        CTomlError from_toml(std::string &v);
};
#endif