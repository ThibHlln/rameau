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
#include <model.h>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void model_alloc(void *ptr);
extern "C" void model_dealloc(void *ptr);
extern "C" void model_set_inputs(void *ptr, void *ptr1);
extern "C" void model_get_inputs(void *ptr, void *ptr1);
extern "C" void model_get_init_states(void *ptr, void *ptr1);
extern "C" void model_set_init_states(void *ptr, void *ptr1);
extern "C" void model_set_tree(void *ptr, void *ptr1);
extern "C" void model_get_tree(void *ptr, void *ptr1);
extern "C" void model_set_optimization_settings(void *ptr, void *ptr1);
extern "C" void model_get_optimization_settings(void *ptr, void *ptr1);
extern "C" void model_set_forecast_settings(void *ptr, void *ptr1);
extern "C" void model_get_forecast_settings(void *ptr, void *ptr1);
extern "C" void model_set_simulation_settings(void *ptr, void *ptr1);
extern "C" void model_get_simulation_settings(void *ptr, void *ptr1);
extern "C" void model_create_simulation(void *ptr, void *ptr1);
extern "C" void model_run_simulation(void *ptr, void *ptr1);
extern "C" void model_run_optimization(void *ptr, void *ptr1, void *ptr2);
extern "C" void model_run_forecast(void *ptr, void *ptr1, void *ptr2);
extern "C" void model_dump_to_toml(void *ptr, char *file_toml, void *ptr1, int *len1);
extern "C" void model_load_from_toml(void *ptr, char *file_toml, int *len1);
extern "C" void model_set_default_init_states(void *ptr);
extern "C" void model_get_error(void *ptr, void *ptr1);

CModel::CModel(bool alloc) : _alloc { alloc} {
    if (_alloc) {
        model_alloc(&_ptr);
    }
}

CModel::~CModel() {
    if (_alloc) {
        model_dealloc(&_ptr);
    }
}

CErrorType CModel::setInputs(CInputCollection &v) {
    model_set_inputs(&_ptr, &v._ptr);
    CErrorType e(false);
    model_get_error(&_ptr, &e._ptr);
    return e;
}

CInputCollection CModel::getInputs() {
    CInputCollection v(false);
    model_get_inputs(&_ptr, &v._ptr);
    return v;
}

void CModel::setInitStates(CStatesCollection &v) {
    model_set_init_states(&_ptr, &v._ptr);
}

CStatesCollection CModel::getInitStates() {
    CStatesCollection v(false);
    model_get_init_states(&_ptr, &v._ptr);
    return v;
}

void CModel::setTree(CTree &v) {
    model_set_tree(&_ptr, &v._ptr);
}

CTree CModel::getTree() {
    CTree v(false);
    model_get_tree(&_ptr, &v._ptr);
    return v;
}

void CModel::setOptimizationSettings(COptimizationSettings &v) {
    model_set_optimization_settings(&_ptr, &v._ptr);
}

COptimizationSettings CModel::getOptimizationSettings() {
    COptimizationSettings v(false);
    model_get_optimization_settings(&_ptr, &v._ptr);
    return v;
}

void CModel::setSimulationSettings(CSimulationSettings &v) {
    model_set_simulation_settings(&_ptr, &v._ptr);
}

CSimulationSettings CModel::getSimulationSettings() {
    CSimulationSettings v(false);
    model_get_simulation_settings(&_ptr, &v._ptr);
    return v;
}

void CModel::setForecastSettings(CForecastSettings &v) {
    model_set_forecast_settings(&_ptr, &v._ptr);
}

CForecastSettings CModel::getForecastSettings() {
    CForecastSettings v(false);
    model_get_forecast_settings(&_ptr, &v._ptr);
    return v;
}

void CModel::setDefaultInitStates() {
    model_set_default_init_states(&_ptr);
}

SimulationTuple CModel::create_simulation() {
    CErrorType* e = new CErrorType(false);
    CSimulation* v = new CSimulation(true);
    model_create_simulation(&_ptr, &v->_ptr);
    model_get_error(&_ptr, &e->_ptr);
    return SimulationTuple(v, e);
}

SimulationTuple CModel::run_simulation() {
    CErrorType* e = new CErrorType(false);
    CSimulation* v = new CSimulation(true);
    model_run_simulation(&_ptr, &v->_ptr);
    model_get_error(&_ptr, &e->_ptr);
    return SimulationTuple(v, e);
}

OptiSimulationTuple CModel::run_optimization(COptimizationSettings &o) {
    CErrorType* e = new CErrorType(false);
    COptiSimulation* v = new COptiSimulation(true);
    model_run_optimization(&_ptr, &v->_ptr, &o._ptr);
    model_get_error(&_ptr, &e->_ptr);
    return OptiSimulationTuple(v, e);
}

ForecastSimulationTuple CModel::run_forecast(CForecastSettings &o) {
    CErrorType* e = new CErrorType(false);
    CForecastSimulation* v = new CForecastSimulation(true);
    model_run_forecast(&_ptr, &v->_ptr, &o._ptr);
    model_get_error(&_ptr, &e->_ptr);
    return ForecastSimulationTuple(v, e);
}

CErrorType CModel::to_toml(std::string &v, CTree &t) {
    int d = v.size();
    CErrorType e(false);
    model_dump_to_toml(&_ptr, v.data(), &t._ptr, &d);
    model_get_error(&_ptr, &e._ptr);
    return e;
}

CErrorType CModel::from_toml(std::string &v) {
    int d = v.size();
    CErrorType e(false);
    model_load_from_toml(&_ptr, v.data(), &d);
    model_get_error(&_ptr, &e._ptr);
    return e;
}

void init_model(nb::module_ &m) {
    nb::class_<CModel>(m, "CModel")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getInitStates", &CModel::getInitStates)
        .def("setInitStates", &CModel::setInitStates)
        .def("getInputs", &CModel::getInputs)
        .def("setInputs", &CModel::setInputs)
        .def("getSimulationSettings", &CModel::getSimulationSettings)
        .def("setSimulationSettings", &CModel::setSimulationSettings)
        .def("set_default_init_states", &CModel::setDefaultInitStates)
        .def("create_simulation", &CModel::create_simulation)
        .def("run_simulation", &CModel::run_simulation)
        .def("run_optimization", &CModel::run_optimization)
        .def("run_forecast", &CModel::run_forecast)
        .def("to_toml", &CModel::to_toml)
        .def("from_toml", &CModel::from_toml)
        .def("getTree", &CModel::getTree)
        .def("setTree", &CModel::setTree)
        .def("getOptimizationSettings", &CModel::getOptimizationSettings)
        .def("setOptimizationSettings", &CModel::setOptimizationSettings)
        .def("getForecastSettings", &CModel::getForecastSettings)
        .def("setForecastSettings", &CModel::setForecastSettings);
}
