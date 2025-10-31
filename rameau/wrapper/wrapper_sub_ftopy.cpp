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
#include "wrapper_ftopy.h"

// Tree

void CTree::setConnection(ndarray_2d_int &v) {
    int d[2] = {int(v.shape(0)), int(v.shape(1))};
    tree_set_connection(&_ptr, d, v.data());
}

ndarray_2d_int CTree::getConnection() {
    int d = 0;
    int val_id = 0;
    CWatershed tmp(false);
    wrapper_get_vector_size_derived_type(&_ptr, &_id_object, &d, &tmp._id_object, &val_id);

    int *arr = new int [3 * d] {};
    int d2[2] = {3, d};
    tree_get_connection(&_ptr, d2, arr);

    size_t shape[2] = {size_t(d2[0]), size_t(d2[1])};
    int64_t strides[2] = {1, d2[0]};

    nb::capsule owner(arr, [](void *p) noexcept {
        delete[] (int *) p;
    });
    ndarray_2d_int v(arr, 2, shape, owner, strides);
    return v;
}

ndarray_2d_float CTree::getStepsToUpdate(int ibas) {
    int d[2];
    tree_get_steps_to_update_size(&_ptr, &ibas, d);
    
    float *arr = new float [d[0] * d[1]] {};
    tree_get_steps_to_update(&_ptr, &ibas, d, arr);

    size_t shape[2] = {size_t(d[0]), size_t(d[1])};
    int64_t strides[2] = {1, d[0]};

    nb::capsule owner(arr, [](void *p) noexcept {
        delete[] (int *) p;
    });
    ndarray_2d_float v(arr, 2, shape, owner, strides);
    return v;
}

// Transfer reservoir

nb::dict CTransferReservoir::transfer(float total_runoff, int deltat) {
    float runoff;
    float seepage;
    float overflow;
    nb::dict res;
    transfer_reservoir_transfer(&_ptr, &total_runoff, &deltat, &runoff, &seepage, &overflow);
    res["runoff"] = runoff;
    res["seepage"] = seepage;
    res["overflow"] = overflow;
    return res;
}

// Thornthwaite reservoir

nb::dict CThornthwaiteReservoir::production(float rain, float pet) {
    float runoff;
    float aet;
    float upet;
    nb::dict res;
    thornthwaite_reservoir_production(&_ptr, &rain, &pet, &runoff, &aet, &upet);
    res["effective_rainfall"] = runoff;
    res["aet"] = aet;
    res["unsatisfied_pet"] = upet;
    return res;
}

// States collection

CTomlError CStatesCollection::from_file(std::string &v) {
    int d = v.size();
    CTomlError e(false);
    states_collection_from_file(&_ptr, v.data(), &d);
    states_collection_get_error(&_ptr, &e._ptr);
    return e;
}

void CStatesCollection::to_file(std::string &v, vector<int> &ids) {
    int d = v.size();
    int d2 = ids.size();
    states_collection_to_file(&_ptr, v.data(), &d, ids.data(), &d2);
}

// Snow reservoir

nb::dict CSnowReservoir::production(float rain, float pet, float snow,
    float temp, int deltat) {
    float soilmelt;
    float snowmelt;
    float runoff;
    float aet;
    float upet;
    nb::dict res;
    snow_reservoir_production(&_ptr, &rain, &pet, &snow, &temp, &deltat,
        &soilmelt, &snowmelt, &runoff, &aet, &upet);
    res["snow_melt_to_soil"] = soilmelt;
    res["snow_melt"] = snowmelt;
    res["runoff"] = runoff;
    res["aet"] = aet;
    res["upet"] = upet;
    return res;
}

// Simulation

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

ndarray_2d_float CSimulation::getFlowLocal() {
    int d[2];
    simulation_get_flow_local_size(&_ptr, d);
    float *arr = new float [d[0] * d[1]] {};
    simulation_get_flow_local(&_ptr, d, arr);
    size_t shape[2] = {size_t(d[0]), size_t(d[1])};
    int64_t strides[2] = {1, d[0]};
    nb::capsule owner(arr, [](void *p) noexcept {
        delete[] (float *) p;
    });
    ndarray_2d_float v(arr, 2, shape, owner, strides);
    return v;
}

CTomlError CSimulation::to_toml(
    std::string &v,
    COptimizationSettings &os,
    CForecastSettings &fs
) {
    int d = v.size();
    simulation_dump_to_toml(&_ptr, v.data(), &d, &os._ptr, &fs._ptr);
    CTomlError e(false);
    int val_id = 0;
    wrapper_get_derived_type(&_ptr, &_id_object, &e._ptr, &e._id_object, &val_id);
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
    int val_id = 0;
    wrapper_get_derived_type(&_ptr, &_id_object, &e._ptr, &e._id_object, &val_id);
    return e;
}

// Progressive reservoir

nb::dict CProgressiveReservoir::production(float rain, float pet) {
    float runoff;
    float aet;
    float upet;
    nb::dict res;
    edijatno_reservoir_production(&_ptr, &rain, &pet, &runoff, &aet, &upet);
    res["effective_rainfall"] = runoff;
    res["aet"] = aet;
    res["unsatisfied_pet"] = upet;
    return res;
}

// Pumping reservoir

nb::dict CPumpingReservoir::budget(float flow_in) {
    float flow_out;
    nb::dict res;
    pumping_reservoir_budget(&_ptr, &flow_in, &flow_out);
    res["flow_out"] = flow_out;
    return res;
}

// Model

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

// Input collection

CTomlError CInputCollection::from_files() {
    input_collection_read_data_from_files(&_ptr);
    CTomlError e(false);
    int val_id = 0;
    wrapper_get_derived_type(&_ptr, &_id_object, &e._ptr, &e._id_object, &val_id);
    return e;
}

// Groundwater reservoir

extern "C" void groundwater_reservoir_transfer(void *ptr, float *seepage,
    int *deltat, float *baseflow, float *drainage,
    float *gw_overflow, float *exchanges, float *unmet_pump
);

nb::dict CGroundwaterReservoir::transfer(float seepage, int deltat) {
    float baseflow;
    float drainage;
    float gw_overflow;
    float exchanges;
    float unmet_pump;
    nb::dict res;
    groundwater_reservoir_transfer(&_ptr, &seepage, &deltat,
        &baseflow, &drainage, &gw_overflow, &exchanges, &unmet_pump);
    res["baseflow"] = baseflow;
    res["drainage"] = drainage;
    res["overflow"] = gw_overflow;
    res["exchanges"] = exchanges;
    res["unmet_pump"] = unmet_pump;
    return res;
}

// Datetime
datetime CDatetime_f::getDatetime() {
    datetime date;
    int year;
    int month;
    int day;
    int hour;
    int minute;
    int second;
    int ms;
    datetime_get_datetime(&_ptr,
        &year, &month, &day,
        &hour, &minute, &second, &ms);
    date.insert({"year", year});
    date.insert({"month", month});
    date.insert({"day", day});
    date.insert({"hour", hour});
    date.insert({"minute", minute});
    date.insert({"second", second});
    return date;
}

void CDatetime_f::setDatetime(datetime &tp) {
    datetime_set_datetime(&_ptr,
        &tp["year"], &tp["month"], &tp["day"],
        &tp["hour"], &tp["minute"], &tp["second"], 0
    );
}