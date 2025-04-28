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
#include "output_settings.h"
#include "toml_error.h"
#include <nanobind/stl/unique_ptr.h>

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
        COutputSettings getOutputSettings();
        void run(int istart, int iend, bool update_param);
        void watertable_simulation(int istep);
        std::unique_ptr<CStatesCollection> getStates(int istep);
        void setStates(CStatesCollection &v, int istep, bool only_levels);
        GetFloatNDArray2 getFlowLocal();
        CTomlError to_toml(std::string &v, COptimizationSettings &os, CForecastSettings &fs);
        CTomlError write_outputs(
            std::string &v,
            COptimizationSettings &os,
            CForecastSettings &fs,
            COutputSettings &ss
        );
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