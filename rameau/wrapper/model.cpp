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
#include <base.h>

extern "C" void model_create_simulation(void *ptr, void *ptr1, void *ptr2);
extern "C" void model_run_simulation(void *ptr, void *ptr1, void *ptr2);
extern "C" void model_run_optimization(void *ptr, void *ptr1, void *ptr2);
extern "C" void model_run_forecast(void *ptr, void *ptr1, void *ptr2);
extern "C" void model_dump_to_toml(void *ptr, char *file_toml, void *ptr1, int *len1);
extern "C" void model_load_from_toml(void *ptr, char *file_toml, int *len1);
extern "C" void model_set_default_init_states(void *ptr);

CTomlError CModel::setInputs(CInputCollection &v) {
    int val_id = 0;
    wrapper_set_derived_type(&_ptr, &_id_object, &v._ptr, &v._id_object, &val_id);
    CTomlError e(false);
    wrapper_get_derived_type(&_ptr, &_id_object, &e._ptr, &e._id_object, &val_id);
    return e;
}

CInputCollection CModel::getInputs() {
    int val_id = 0;
    CInputCollection v(false);
    wrapper_get_derived_type(&_ptr, &_id_object, &v._ptr, &v._id_object, &val_id);
    return v;
}

void CModel::setDefaultInitStates() {
    model_set_default_init_states(&_ptr);
}

tuple<CSimulation*, CTomlError*> CModel::create_simulation(CSimulationSettings &o) {
    auto e = std::unique_ptr<CTomlError>(new CTomlError(false));
    auto v = std::unique_ptr<CSimulation>(new CSimulation(true));
    model_create_simulation(&_ptr, &v->_ptr, &o._ptr);
    int val_id = 0;
    wrapper_get_derived_type(&_ptr, &_id_object, &e->_ptr, &e->_id_object, &val_id);
    return tuple<CSimulation*, CTomlError*>(v.release(), e.release());
}

tuple<CSimulation*, CTomlError*> CModel::run_simulation(CSimulationSettings &o) {
    auto e = std::unique_ptr<CTomlError>(new CTomlError(false));
    auto v = std::unique_ptr<CSimulation>(new CSimulation(true));
    model_run_simulation(&_ptr, &v->_ptr, &o._ptr);
    int val_id = 0;
    wrapper_get_derived_type(&_ptr, &_id_object, &e->_ptr, &e->_id_object, &val_id);
    return tuple<CSimulation*, CTomlError*>(v.release(), e.release());
}

tuple<COptiSimulation*, CTomlError*> CModel::run_optimization(COptimizationSettings &o) {
    auto e = std::unique_ptr<CTomlError>(new CTomlError(false));
    auto v = std::unique_ptr<COptiSimulation>(new COptiSimulation(true));
    model_run_optimization(&_ptr, &v->_ptr, &o._ptr);
    int val_id = 0;
    wrapper_get_derived_type(&_ptr, &_id_object, &e->_ptr, &e->_id_object, &val_id);
    return tuple<COptiSimulation*, CTomlError*>(v.release(), e.release());
}

 tuple<CForecastSimulation*, CTomlError*> CModel::run_forecast(CForecastSettings &o) {
    auto e = std::unique_ptr<CTomlError>(new CTomlError(false));
    auto v = std::unique_ptr<CForecastSimulation>(new CForecastSimulation(true));
    model_run_forecast(&_ptr, &v->_ptr, &o._ptr);
    int val_id = 0;
    wrapper_get_derived_type(&_ptr, &_id_object, &e->_ptr, &e->_id_object, &val_id);
    return tuple<CForecastSimulation*, CTomlError*>(v.release(), e.release());
}

 CTomlError CModel::to_toml(std::string &v, CTree &t) {
    int d = v.size();
    model_dump_to_toml(&_ptr, v.data(), &t._ptr, &d);
    int val_id = 0;
    CTomlError e(false);
    wrapper_get_derived_type(&_ptr, &_id_object, &e._ptr, &e._id_object, &val_id);
    return e;
}

CTomlError CModel::from_toml(std::string &v) {
    int d = v.size();
    model_load_from_toml(&_ptr, v.data(), &d);
    int val_id = 0;
    CTomlError e(false);
    wrapper_get_derived_type(&_ptr, &_id_object, &e._ptr, &e._id_object, &val_id);
    return e;
}