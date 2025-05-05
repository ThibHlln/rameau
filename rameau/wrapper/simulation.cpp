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
#include <nanobind/nanobind.h>
#include <nanobind/stl/unique_ptr.h>
#include "simulation.h"
#include <iostream>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void forecast_simulation_alloc(void *ptr);
extern "C" void opti_simulation_alloc(void *ptr);
extern "C" void simulation_alloc(void *ptr);
extern "C" void simulation_dealloc(void *ptr);
extern "C" void simulation_get_pointer(void *ptr, void *ptr1, int *d);
extern "C" void simulation_run(void *ptr, int* istart, int *iend, bool *update_param);
extern "C" void simulation_watertable_simulation(void *ptr, int* istep);
extern "C" void simulation_get_states(void *ptr, void *ptr1, int *istep);
extern "C" void simulation_set_states(void *ptr, void *ptr1, int *istep, bool *only_levels);
extern "C" void simulation_get_flow_local_size(void *ptr, int *d);
extern "C" void simulation_get_flow_local(void *ptr, int *d, float *val);
extern "C" void simulation_dump_to_toml(
    void *ptr, char *file_toml, int *len1,
    void *ptr_opt, void *ptr_for
);
extern "C" void simulation_write_outputs(
    void *ptr, char *dir, int *len1,
    void *ptr_opt, void *ptr_for, void *ptr_output
);
extern "C" void simulation_get_error(void *ptr, void *ptr1);

CSimulation::CSimulation() = default;
CSimulation::CSimulation(bool alloc) : _alloc {alloc} {
    if (_alloc) {
        simulation_alloc(&_ptr);
    }
}

CSimulation::~CSimulation() {
    if (_alloc) {
        simulation_dealloc(&_ptr);
    }
}

template <typename T> T CSimulation::getPointer(int d) {
    T v(false);
    simulation_get_pointer(&_ptr, &v._ptr, &d);
    return v;
}

std::unique_ptr<CStatesCollection> CSimulation::getStates(int istep) {
    auto v = std::make_unique<CStatesCollection>(true);
    simulation_get_states(&_ptr, &v->_ptr, &istep);
    return v;
}

void CSimulation::setStates(CStatesCollection &v, int istep, bool only_levels) {
    simulation_set_states(&_ptr, &v._ptr, &istep, &only_levels);
}

void CSimulation::run(int istart, int iend, bool update_param) {
    simulation_run(&_ptr, &istart, &iend, &update_param);
}

void CSimulation::watertable_simulation(int istep) {
    simulation_watertable_simulation(&_ptr, &istep);
}

GetFloatNDArray2 CSimulation::getFlowLocal() {
    int d[2];
    simulation_get_flow_local_size(&_ptr, d);
    float *arr = new float [d[0] * d[1]] {};
    simulation_get_flow_local(&_ptr, d, arr);
    size_t shape[2] = {size_t(d[0]), size_t(d[1])};
    int64_t strides[2] = {1, d[0]};
    nb::capsule owner(arr, [](void *p) noexcept {
        delete[] (float *) p;
    });
    GetFloatNDArray2 v(arr, 2, shape, owner, strides);
    return v;
}

CTomlError CSimulation::to_toml(
    std::string &v, COptimizationSettings &os, CForecastSettings &fs
) {
    int d = v.size();
    simulation_dump_to_toml(&_ptr, v.data(), &d, &os._ptr, &fs._ptr);
    CTomlError e(false);
    simulation_get_error(&_ptr, &e._ptr);
    return e;
}

CTomlError CSimulation::write_outputs(
    std::string &v,
    COptimizationSettings &os,
    CForecastSettings &fs,
    COutputSettings &ss
) {
    int d = v.size();
    simulation_write_outputs(
        &_ptr, v.data(), &d, &os._ptr, &fs._ptr, &ss._ptr
    );
    CTomlError e(false);
    simulation_get_error(&_ptr, &e._ptr);
    return e;
}

COptiSimulation::COptiSimulation() = default;
COptiSimulation::COptiSimulation(bool alloc) : _alloc {alloc} {
    if (_alloc) {
        opti_simulation_alloc(&_ptr);
    }
}

CForecastSimulation::CForecastSimulation(bool alloc) : _alloc {alloc} {
    if (_alloc) {
        forecast_simulation_alloc(&_ptr);
    }
}

void init_simulation(nb::module_ &m) {
    nb::class_<CSimulation>(m, "CSimulation")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getPointer0", &CSimulation::getPointer<CInputCollection>)
        .def("getPointer1", &CSimulation::getPointer<CSimulationSettings>)
        .def("getPointer2", &CSimulation::getPointer<COutputSettings>)
        .def("getInputs", &CSimulation::getPointer<CInputCollection>, "d"_a = 0)
        .def("getOutputs", &CSimulation::getPointer<COutputCollection>, "d"_a = 5)
        .def("getPointer7", &CSimulation::getPointer<CTree>)
        .def("getStates", &CSimulation::getStates)
        .def("setStates", &CSimulation::setStates)
        .def("run", &CSimulation::run)
        .def("watertable_simulation", &CSimulation::watertable_simulation)
        .def("getFlowLocal", &CSimulation::getFlowLocal)
        .def("to_toml", &CSimulation::to_toml)
        .def("write_outputs", &CSimulation::write_outputs);
    nb::class_<COptiSimulation, CSimulation>(m, "COptiSimulation")
        .def("getPointer4", &CSimulation::getPointer<COptimizationSettings>);
    nb::class_<CForecastSimulation, COptiSimulation>(m, "CForecastSimulation")
        .def("getPointer3", &CSimulation::getPointer<CForecastSettings>)
        .def("getForecastOutputs", &CSimulation::getPointer<CForecastOutputCollection>, "d"_a = 6);
}
