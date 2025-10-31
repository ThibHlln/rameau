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
#include <type_traits>
#include <memory>

seconds int_to_duration(int total_seconds) {
    seconds dt(total_seconds);
    return dt;
}

int duration_to_int(seconds dt) {
    return dt.count();
}

AbstractObject::AbstractObject(int id_object, bool alloc = true) {
    _alloc = alloc;
    _id_object = id_object;
    if (_alloc) {
        wrapper_alloc(&_ptr, &id_object);
    }
}
AbstractObject::~AbstractObject() {
    if (_alloc) {
        wrapper_dealloc(&_ptr, &_id_object);
        _ptr = nullptr;
    }
}

template <typename T> T AbstractObject::getScalar(int val_id) {
    T val;
    if constexpr (std::is_same<T, float>::value) {
        wrapper_get_float(&_ptr, &_id_object, &val, &val_id);
    } else if constexpr (std::is_same<T, int>::value) {
        wrapper_get_int(&_ptr, &_id_object, &val, &val_id);
    } else if constexpr (std::is_same<T, bool>::value) {
        wrapper_get_bool(&_ptr, &_id_object, &val, &val_id);
    } else if constexpr (std::is_same<T, string>::value) {
        int val_len;
        wrapper_get_string_size(&_ptr, &_id_object, &val_len, &val_id);
        char* s = (char *)malloc((val_len + 1) * sizeof(char));
        wrapper_get_string(&_ptr, &_id_object, &val_len, s, &val_id);
        val = s;
        free(s);
    } else if constexpr (std::is_same<T, datetime>::value) {
        CDatetime_f date_f(false);
        wrapper_get_derived_type(&_ptr, &_id_object, &date_f._ptr, &date_f._id_object, &val_id);
        val = date_f.getDatetime();
    } else if constexpr (std::is_same<T, seconds>::value) {
        int v;
        wrapper_get_int(&_ptr, &_id_object, &v, &val_id);
        val = int_to_duration(v);
    }
    return val;
}

template <typename T> void AbstractObject::setScalar(T &val, int val_id) {
    if constexpr (std::is_same<T, float>::value) {
        wrapper_set_float(&_ptr, &_id_object, &val, &val_id);
    } else if constexpr (std::is_same<T, int>::value) {
        wrapper_set_int(&_ptr, &_id_object, &val, &val_id);
    } else if constexpr (std::is_same<T, bool>::value) {
        wrapper_set_bool(&_ptr, &_id_object, &val, &val_id);
    } else if constexpr (std::is_same<T, string>::value) {
        int d = val.length();
        wrapper_set_string(&_ptr, &_id_object, &d, val.data(), &val_id);
    } else if constexpr (std::is_same<T, datetime>::value) {
        CDatetime_f date_f(true);
        date_f.setDatetime(val);
        wrapper_set_derived_type(&_ptr, &_id_object, &date_f._ptr, &date_f._id_object, &val_id);
    } else if constexpr (std::is_same<T, seconds>::value) {
        int v = duration_to_int(val);
        wrapper_set_int(&_ptr, &_id_object, &v, &val_id);
    }
}

template <typename T> T AbstractObject::getDerivedType(int val_id) {
    T val(false);
    wrapper_get_derived_type(&_ptr, &_id_object, &val._ptr, &val._id_object, &val_id);
    return val;
}

template <typename T> void AbstractObject::setDerivedType(T &val, int val_id) {
    wrapper_set_derived_type(&_ptr, &_id_object, &val._ptr, &val._id_object, &val_id);
}

void AbstractObject::set2DArray(ndarray_2d_float &val, int val_id) {
    int val_len[2] = {int(val.shape(0)), int(val.shape(1))};
    wrapper_set_array_float(&_ptr, &_id_object, val_len, val.data(), &val_id);
}

ndarray_2d_float AbstractObject::get2DArray(int val_id) {
    int val_len[2];
    wrapper_get_array_size_float(&_ptr, &_id_object, val_len, &val_id);

    float *arr = new float [val_len[0] * val_len[1]] {};
    wrapper_get_array_float(&_ptr, &_id_object, val_len, arr, &val_id);
    size_t shape[2] = {size_t(val_len[0]), size_t(val_len[1])};
    int64_t strides[2] = {1, val_len[0]};
    nb::capsule owner(arr, [](void *p) noexcept {
        delete[] (float *) p;
    });
    ndarray_2d_float v(arr, 2, shape, owner, strides);
    return v;
}

template <typename T> void AbstractObject::setVector(vector<T> &val, int val_id) {
    int val_len = val.size();
    if constexpr (std::is_same<T, int>::value) {
        wrapper_set_vector_int(&_ptr, &_id_object, &val_len, val.data(), &val_id);
    } else if constexpr (std::is_same<T, float>::value) {
        wrapper_set_vector_float(&_ptr, &_id_object, &val_len, val.data(), &val_id);
    }
}

template <typename T> vector<T> AbstractObject::getVector(int val_id) {
    int val_len;
    if constexpr (std::is_same<T, int>::value) {
        wrapper_get_vector_size_int(&_ptr, &_id_object, &val_len, &val_id);
    } else if constexpr (std::is_same<T, float>::value) {
        wrapper_get_vector_size_float(&_ptr, &_id_object, &val_len, &val_id);
    }
    vector<T> val(val_len);
    if constexpr (std::is_same<T, int>::value) {
        wrapper_get_vector_int(&_ptr, &_id_object, &val_len, val.data(), &val_id);
    } else if constexpr (std::is_same<T, float>::value) {
        wrapper_get_vector_float(&_ptr, &_id_object, &val_len, val.data(), &val_id);
    }
    return val;
}

template <typename T> void AbstractObject::setVectorDerivedType(vector<T*> &val, int val_id) {
    vector<void*> p;
    p.reserve(val.size());

    for (auto &res : val) {
        p.push_back(res->_ptr);
    }

    int val_len = p.size();
    T tmp(false);
    wrapper_set_vector_derived_type(&_ptr, &_id_object, &val_len, p.data(),
        &tmp._id_object, &val_id);
}

template <typename T> vector<T*> AbstractObject::getVectorDerivedType(int val_id) {
    int val_len = 0;
    T tmp(false); // Just to get _id_object of T - no need to allocate
    wrapper_get_vector_size_derived_type(&_ptr, &_id_object, &val_len, &tmp._id_object, &val_id);

    std::vector<void*> p(val_len);  // Remplace new[] / delete[]
    wrapper_get_vector_derived_type(&_ptr, &_id_object, &val_len,
        p.data(), &tmp._id_object, &val_id);

    vector<T*> val;
    val.reserve(val_len); // Optimisation pour éviter les allocations multiples

    for (void *ptr : p) {
        auto w = make_unique<T>(false);
        w->_ptr = ptr;
        val.push_back(w.release()); // Transfert de propriété
    }

    return val;
}

void _main(std::string s) {
    char *v = s.data();
    main_run_main(v);
}

NB_MODULE(cwrapper, m) {
    nb::set_leak_warnings(false);
    m.def("_main", &_main, "s"_a = "");
    nb::class_<AbstractObject>(m, "AbstractObject")
        .def("getFloat", &AbstractObject::getScalar<float>)
        .def("setFloat", &AbstractObject::setScalar<float>)
        .def("getInt", &AbstractObject::getScalar<int>)
        .def("setInt", &AbstractObject::setScalar<int>)
        .def("getBool", &AbstractObject::getScalar<bool>)
        .def("setBool", &AbstractObject::setScalar<bool>)
        .def("getParameter", &AbstractObject::getDerivedType<CParameter>)
        .def("setParameter", &AbstractObject::setDerivedType<CParameter>)
        .def("getForecastParameter", &AbstractObject::getDerivedType<CForecastParameter>)
        .def("setForecastParameter", &AbstractObject::setDerivedType<CForecastParameter>)
        .def("getOverflowParameters", &AbstractObject::getDerivedType<COverflow>)
        .def("setOverflowParameters", &AbstractObject::setDerivedType<COverflow>)
        .def("getSpinupSettings", &AbstractObject::getDerivedType<CSpinupSettings>)
        .def("setSpinupSettings", &AbstractObject::setDerivedType<CSpinupSettings>)
        .def("getSimulationSettings", &AbstractObject::getDerivedType<CSimulationSettings>)
        .def("setSimulationSettings", &AbstractObject::setDerivedType<CSimulationSettings>)
        .def("getOptimizationSettings", &AbstractObject::getDerivedType<COptimizationSettings>)
        .def("setOptimizationSettings", &AbstractObject::setDerivedType<COptimizationSettings>)
        .def("getForecastSettings", &AbstractObject::getDerivedType<CForecastSettings>)
        .def("setForecastSettings", &AbstractObject::setDerivedType<CForecastSettings>)
        .def("getOutputSettings", &AbstractObject::getDerivedType<COutputSettings>)
        .def("setOutputSettings", &AbstractObject::setDerivedType<COutputSettings>)
        .def("setStatesCollection", &AbstractObject::setDerivedType<CStatesCollection>)
        .def("getStatesCollection", &AbstractObject::getDerivedType<CStatesCollection>)
        .def("setTree", &AbstractObject::setDerivedType<CTree>)
        .def("getTree", &AbstractObject::getDerivedType<CTree>)
        .def("getPumpingReservoir", &AbstractObject::getDerivedType<CPumpingReservoir>)
        .def("setPumpingReservoir", &AbstractObject::setDerivedType<CPumpingReservoir>)
        .def("getRiverParameters", &AbstractObject::getDerivedType<CRiver>)
        .def("setRiverParameters", &AbstractObject::setDerivedType<CRiver>)
        .def("getForecastCorrection", &AbstractObject::getDerivedType<CForecastCorrection>)
        .def("setForecastCorrection", &AbstractObject::setDerivedType<CForecastCorrection>)
        .def("getStorageParameters", &AbstractObject::getDerivedType<CStorage>)
        .def("setStorageParameters", &AbstractObject::setDerivedType<CStorage>)
        .def("getInput", &AbstractObject::getDerivedType<CInput>)
        .def("setInput", &AbstractObject::setDerivedType<CInput>)
        .def("getInputFormat", &AbstractObject::getDerivedType<CInputFormat>)
        .def("setInputFormat", &AbstractObject::setDerivedType<CInputFormat>)
        .def("getFilePaths", &AbstractObject::getDerivedType<CFiles>)
        .def("setFilePaths", &AbstractObject::setDerivedType<CFiles>)
        .def("getMeteo", &AbstractObject::getDerivedType<CMeteo>)
        .def("setMeteo", &AbstractObject::setDerivedType<CMeteo>)
        .def("getTimedelta", &AbstractObject::getScalar<seconds>)
        .def("setTimedelta", &AbstractObject::setScalar<seconds>)
        .def("getDatetime", &AbstractObject::getScalar<datetime>)
        .def("setDatetime", &AbstractObject::setScalar<datetime>)
        .def("getVectorInt", &AbstractObject::getVector<int>)
        .def("setVectorInt", &AbstractObject::setVector<int>)
        .def("getVectorDates", &AbstractObject::getVectorDerivedType<CDatetime_f>)
        .def("setVectorDates", &AbstractObject::setVectorDerivedType<CDatetime_f>)
        .def("getVectorFloat", &AbstractObject::getVector<float>)
        .def("setVectorFloat", &AbstractObject::setVector<float>)
        .def("getVectorStates", &AbstractObject::getVectorDerivedType<CStates>)
        .def("setVectorStates", &AbstractObject::setVectorDerivedType<CStates>)
        .def("getVectorOutput", &AbstractObject::getVectorDerivedType<COutput>)
        .def("setVectorOutput", &AbstractObject::setVectorDerivedType<COutput>)
        .def("getString", &AbstractObject::getScalar<string>)
        .def("setString", &AbstractObject::setScalar<string>)
        .def("getData", &AbstractObject::get2DArray, "val_id"_a = 0)
        .def("setData", &AbstractObject::set2DArray, "val"_a, "val_id"_a = 0);
    nb::class_<CParameter, AbstractObject>(m, "CParameter")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CCorrection, AbstractObject>(m, "CCorrection")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CDegreeDay, AbstractObject>(m, "CDegreeDay")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CFiles, AbstractObject>(m, "CFiles")
        .def("getVectorArrayString", &AbstractObject::getVectorDerivedType<CArrayString>)
        .def("setVectorArrayString", &AbstractObject::setVectorDerivedType<CArrayString>)
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CForecastParameter, AbstractObject>(m, "CForecastParameter")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CForecastCorrection, AbstractObject>(m, "CForecastCorrection")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<COutputSettings, AbstractObject>(m, "COutputSettings")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<COverflow, AbstractObject>(m, "COverflow")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CSnowCorrection, AbstractObject>(m, "CSnowCorrection")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CStorage, AbstractObject>(m, "CStorage")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CDatetime_f, AbstractObject>(m, "CDatetime_f")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getDatetime", &CDatetime_f::getDatetime)
        .def("setDatetime", &CDatetime_f::setDatetime);
    nb::class_<CGroundwaterReservoir, AbstractObject>(m, "CGroundwaterReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("transfer", &CGroundwaterReservoir::transfer);
    nb::class_<CSpinupSettings, AbstractObject>(m, "CSpinupSettings")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CMeteo, AbstractObject>(m, "CMeteo")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CRiver, AbstractObject>(m, "CRiver")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CSnowReservoir, AbstractObject>(m, "CSnowReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getDegreeDayParameters", &AbstractObject::getDerivedType<CDegreeDay>)
        .def("setDegreeDayParameters", &AbstractObject::setDerivedType<CDegreeDay>)
        .def("getSnowCorrectionParameters", &AbstractObject::getDerivedType<CSnowCorrection>)
        .def("setSnowCorrectionParameters", &AbstractObject::setDerivedType<CSnowCorrection>)
        .def("production", &CSnowReservoir::production);
    nb::class_<CForecastSettings, AbstractObject>(m, "CForecastSettings")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CInputFormat, AbstractObject>(m, "CInputFormat")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CSimulationSettings, AbstractObject>(m, "CSimulationSettings")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<COptimizationSettings, AbstractObject>(m, "COptimizationSettings")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CMetricsWatertable, AbstractObject>(m, "CMetricsWatertable")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CMetricsRiverflow, AbstractObject>(m, "CMetricsRiverflow")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CStates, AbstractObject>(m, "CStates")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CPumpingReservoir, AbstractObject>(m, "CPumpingReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("budget", &CPumpingReservoir::budget);
    nb::class_<CPumping, AbstractObject>(m, "CPumping")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CThornthwaiteReservoir, AbstractObject>(m, "CThornthwaiteReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("production", &CThornthwaiteReservoir::production);
    nb::class_<CProgressiveReservoir, AbstractObject>(m, "CProgressiveReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("production", &CProgressiveReservoir::production);
    nb::class_<CTransferReservoir, AbstractObject>(m, "CTransferReservoir")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("transfer", &CTransferReservoir::transfer);
    nb::class_<CGroundwater, AbstractObject>(m, "CGroundwater")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getVectorGroundwaterReservoir", &AbstractObject::getVectorDerivedType<CGroundwaterReservoir>)
        .def("setVectorGroundwaterReservoir", &AbstractObject::setVectorDerivedType<CGroundwaterReservoir>);
    nb::class_<CWatershed, AbstractObject>(m, "CWatershed")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getCorrectionParameters", &AbstractObject::getDerivedType<CCorrection>)
        .def("setCorrectionParameters", &AbstractObject::setDerivedType<CCorrection>)
        .def("getThornthwaiteReservoir", &AbstractObject::getDerivedType<CThornthwaiteReservoir>)
        .def("setThornthwaiteReservoir", &AbstractObject::setDerivedType<CThornthwaiteReservoir>)
        .def("getProgressiveReservoir", &AbstractObject::getDerivedType<CProgressiveReservoir>)
        .def("setProgressiveReservoir", &AbstractObject::setDerivedType<CProgressiveReservoir>)
        .def("getTransferReservoir", &AbstractObject::getDerivedType<CTransferReservoir>)
        .def("setTransferReservoir", &AbstractObject::setDerivedType<CTransferReservoir>)
        .def("getSnowReservoir", &AbstractObject::getDerivedType<CSnowReservoir>)
        .def("setSnowReservoir", &AbstractObject::setDerivedType<CSnowReservoir>)
        .def("getInfluence", &AbstractObject::getDerivedType<CInfluence>)
        .def("setInfluence", &AbstractObject::setDerivedType<CInfluence>)
        .def("getGroundwaterParameters", &AbstractObject::getDerivedType<CGroundwater>)
        .def("setGroundwaterParameters", &AbstractObject::setDerivedType<CGroundwater>)
        .def("getPumping", &AbstractObject::getDerivedType<CPumping>)
        .def("setPumping", &AbstractObject::setDerivedType<CPumping>);
    nb::class_<CTomlError, AbstractObject>(m, "CTomlError")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CTree, AbstractObject>(m, "CTree")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getVectorWatershed", &AbstractObject::getVectorDerivedType<CWatershed>)
        .def("setVectorWatershed", &AbstractObject::setVectorDerivedType<CWatershed>)
        .def("getConnection", &CTree::getConnection)
        .def("setConnection", &CTree::setConnection)
        .def("getStepsToUpdate", &CTree::getStepsToUpdate);
    nb::class_<CInput, AbstractObject>(m, "CInput")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<COutput, AbstractObject>(m, "COutput")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CStatesCollection, AbstractObject>(m, "CStatesCollection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("from_file", &CStatesCollection::from_file)
        .def("to_file", &CStatesCollection::to_file);
    nb::class_<CInputCollection, AbstractObject>(m, "CInputCollection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getVectorInput", &AbstractObject::getVectorDerivedType<CInput>)
        .def("setVectorInput", &AbstractObject::setVectorDerivedType<CInput>)
        .def("from_files", &CInputCollection::from_files);
    nb::class_<CForecastOutputCollection, AbstractObject>(m, "CForecastOutputCollection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getVariable", &CForecastOutputCollection::getVectorDerivedType<COutput>)
        .def("getDates", &CForecastOutputCollection::getVectorDerivedType<CDatetime_f>, "val_id"_a = 0);
    nb::class_<COutputCollection, AbstractObject>(m, "COutputCollection")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getFinalStates", &COutputCollection::getDerivedType<CStatesCollection>, "val_id"_a = 0)
        .def("getVectorVariable", &COutputCollection::getVectorDerivedType<COutput>)
        .def("getVariable", &COutputCollection::getDerivedType<COutput>)
        .def("getDates", &COutputCollection::getVectorDerivedType<CDatetime_f>, "val_id"_a = 0)
        .def("getMetricsRiverflow", &COutputCollection::getVectorDerivedType<CMetricsRiverflow>, "val_id"_a=0)
        .def("getMetricsWatertable", &COutputCollection::getVectorDerivedType<CMetricsWatertable>, "val_id"_a=0)
        .def("getMetricsOptiRiverflow", &COutputCollection::getVectorDerivedType<CMetricsRiverflow>, "val_id"_a=1)
        .def("getMetricsOptiWatertable", &COutputCollection::getVectorDerivedType<CMetricsWatertable>, "val_id"_a=1)
        .def("getDates", &COutputCollection::getVectorDerivedType<CDatetime_f>, "val_id"_a = 0);
    nb::class_<CModel, AbstractObject>(m, "CModel")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getInputs", &CModel::getInputs)
        .def("setInputs", &CModel::setInputs)
        .def("set_default_init_states", &CModel::setDefaultInitStates)
        .def("create_simulation", &CModel::create_simulation)
        .def("run_simulation", &CModel::run_simulation)
        .def("run_optimization", &CModel::run_optimization)
        .def("run_forecast", &CModel::run_forecast)
        .def("to_toml", &CModel::to_toml)
        .def("from_toml", &CModel::from_toml);
    nb::class_<CSimulation, AbstractObject>(m, "CSimulation")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getInputCollection", &AbstractObject::getDerivedType<CInputCollection>)
        .def("setInputCollection", &AbstractObject::setDerivedType<CInputCollection>)
        .def("getInputs", &CSimulation::getDerivedType<CInputCollection>, "val_id"_a = 0)
        .def("getOutputs", &CSimulation::getDerivedType<COutputCollection>, "val_id"_a = 0)
        .def("getStates", &CSimulation::getStates)
        .def("setStates", &CSimulation::setStates)
        .def("run", &CSimulation::run)
        .def("watertable_simulation", &CSimulation::watertable_simulation)
        .def("getFlowLocal", &CSimulation::getFlowLocal)
        .def("to_toml", &CSimulation::to_toml)
        .def("write_outputs", &CSimulation::write_outputs);
    nb::class_<COptiSimulation, CSimulation>(m, "COptiSimulation");
    nb::class_<CForecastSimulation, COptiSimulation>(m, "CForecastSimulation")
        .def("getForecastOutputs", &CSimulation::getDerivedType<CForecastOutputCollection>, "d"_a = 0);
    nb::class_<CArrayString, AbstractObject>(m, "CArrayString")
        .def(nb::init<bool>(), "alloc"_a = true);
    nb::class_<CInfluence, AbstractObject>(m, "CInfluence")
        .def("getVectorPumpingReservoir", &AbstractObject::getVectorDerivedType<CPumpingReservoir>)
        .def("setVectorPumpingReservoir", &AbstractObject::setVectorDerivedType<CPumpingReservoir>)
        .def(nb::init<bool>(), "alloc"_a = true);
}
