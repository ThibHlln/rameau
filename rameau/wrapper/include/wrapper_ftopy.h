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
#ifndef ABSTRACTOBJECT
#define ABSTRACTOBJECT

#include <iostream>
#include <nanobind/nanobind.h>
#include <nanobind/stl/map.h>
#include <nanobind/stl/string.h>
#include <nanobind/stl/vector.h>
#include <nanobind/stl/chrono.h>
#include <nanobind/stl/tuple.h>
#include <nanobind/stl/unique_ptr.h>
#include <nanobind/ndarray.h>
#include "wrapper_sub_flopy.h"

using namespace std;
using namespace std::chrono;

namespace nb = nanobind;
using namespace nb::literals;

using datetime = map<std::string, int>;
using ndarray_2d_int = nb::ndarray<nb::numpy, int, nb::ndim<2>>;
using ndarray_2d_float = nb::ndarray<nb::numpy, float, nb::ndim<2>>;

extern "C" void main_run_main(char *file_toml);
extern "C" void wrapper_alloc(void *ptr, int *id_object);
extern "C" void wrapper_dealloc(void *ptr, int *id_object);
extern "C" void wrapper_set_float(void *ptr, int *id_object, float* val, int *val_id);
extern "C" void wrapper_get_float(void *ptr, int *id_object, float* val, int *val_id);
extern "C" void wrapper_set_int(void *ptr, int *id_object, int* val, int *val_id);
extern "C" void wrapper_get_int(void *ptr, int *id_object, int* val, int *val_id);
extern "C" void wrapper_set_bool(void *ptr, int *id_object, bool* val, int *val_id);
extern "C" void wrapper_get_bool(void *ptr, int *id_object, bool* val, int *val_id);
extern "C" void wrapper_set_derived_type(void *ptr, int *id_object, void* val, int *val_ptr_id, int *val_id);
extern "C" void wrapper_get_derived_type(void *ptr, int *id_object, void* val, int *val_ptr_id, int *val_id);
extern "C" void wrapper_set_string(void *ptr, int *id_object, int *val_len, void* val, int *val_id);
extern "C" void wrapper_get_string(void *ptr, int *id_object, int *val_len, void* val, int *val_id);
extern "C" void wrapper_get_string_size(void *ptr, int *id_object, int *val_len, int *val_id);
extern "C" void wrapper_set_vector_int(void *ptr, int *id_object, int *val_len, int* val, int *val_id);
extern "C" void wrapper_get_vector_int(void *ptr, int *id_object, int *val_len, int* val, int *val_id);
extern "C" void wrapper_set_vector_float(void *ptr, int *id_object, int *val_len, float* val, int *val_id);
extern "C" void wrapper_get_vector_float(void *ptr, int *id_object, int *val_len, float* val, int *val_id);
extern "C" void wrapper_set_vector_derived_type(void *ptr, int *id_object, int *val_len, void* val, int* val_ptr_id, int *val_id);
extern "C" void wrapper_get_vector_derived_type(void *ptr, int *id_object, int *val_len, void* val, int* val_ptr_id, int *val_id);
extern "C" void wrapper_get_vector_size_int(void *ptr, int *id_object, int *val_len, int *val_id);
extern "C" void wrapper_get_vector_size_float(void *ptr, int *id_object, int *val_len, int *val_id);
extern "C" void wrapper_get_vector_size_derived_type(void *ptr, int *id_object, int *val_len, int *val_ptr_id, int *val_id);
extern "C" void wrapper_set_array_float(void *ptr, int *id_object, int *val_len, float* val, int *val_id);
extern "C" void wrapper_get_array_float(void *ptr, int *id_object, int *val_len, float* val, int *val_id);
extern "C" void wrapper_get_array_size_float(void *ptr, int *id_object, int *val_len, int *val_id);

void _main(std::string s);

seconds int_to_duration(int total_seconds);
int duration_to_int(seconds dt);

class AbstractObject {
    private:
        bool _alloc;
    public:
        int _id_object;
        void *_ptr = nullptr;
        AbstractObject(int id_object, bool alloc);
        ~AbstractObject();
        template <typename T> void setScalar(T &val, int val_id);
        template <typename T> T getScalar(int val_id);
        template <typename T> void setDerivedType(T &val, int val_id);
        template <typename T> T getDerivedType(int val_id);
        template <typename T> void setVector(vector<T> &val, int val_id);
        template <typename T> vector<T> getVector(int val_id);
        template <typename T> void setVectorDerivedType(vector<T*> &val, int val_id);
        template <typename T> vector<T*> getVectorDerivedType(int val_id);
        void set2DArray(ndarray_2d_float &val, int val_id);
        ndarray_2d_float get2DArray(int val_id);
};


class CParameter : public AbstractObject {
    static const int id_object = 3;
    public:
        CParameter(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CCorrection : public AbstractObject {
    static const int id_object = 4;
    public:
        CCorrection(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CDegreeDay : public AbstractObject {
    static const int id_object = 5;
    public:
        CDegreeDay(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CFiles : public AbstractObject {
    static const int id_object = 6;
    public:
        CFiles(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CForecastParameter : public AbstractObject {
    static const int id_object = 7;
    public:
        CForecastParameter(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CForecastCorrection : public AbstractObject {
    static const int id_object = 8;
    public:
        CForecastCorrection(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class COutputSettings : public AbstractObject {
    static const int id_object = 9;
    public:
        COutputSettings(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class COverflow : public AbstractObject {
    static const int id_object = 10;
    public:
        COverflow(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CSnowCorrection : public AbstractObject {
    static const int id_object = 11;
    public:
        CSnowCorrection(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CStorage : public AbstractObject {
    static const int id_object = 12;
    public:
        CStorage(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CDatetime_f : public AbstractObject {
    static const int id_object = 13;
    public:
        CDatetime_f(bool alloc=true) : AbstractObject(id_object, alloc) {};
        datetime getDatetime();
        void setDatetime(datetime &tp);
};

class CGroundwaterReservoir : public AbstractObject {
    static const int id_object = 14;
    public:
        CGroundwaterReservoir(bool alloc=true) : AbstractObject(id_object, alloc) {};
        nb::dict transfer(float seepage, int deltat);
};

class CSpinupSettings : public AbstractObject {
    static const int id_object = 15;
    public:
        CSpinupSettings(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CMeteo : public AbstractObject {
    static const int id_object = 16;
    public:
        CMeteo(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CRiver : public AbstractObject {
    static const int id_object = 17;
    public:
        CRiver(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CSnowReservoir : public AbstractObject {
    static const int id_object = 18;
    public:
        CSnowReservoir(bool alloc=true) : AbstractObject(id_object, alloc) {};
        nb::dict production(float rain, float pet, float snow, float temp, int deltat);
};

class CForecastSettings : public AbstractObject {
    static const int id_object = 19;
    public:
        CForecastSettings(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CInputFormat : public AbstractObject {
    static const int id_object = 20;
    public:
        CInputFormat(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CSimulationSettings : public AbstractObject {
    static const int id_object = 21;
    public:
        CSimulationSettings(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class COptimizationSettings : public AbstractObject {
    static const int id_object = 22;
    public:
        COptimizationSettings(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CMetricsWatertable : public AbstractObject {
    static const int id_object = 23;
    public:
        CMetricsWatertable(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CMetricsRiverflow : public AbstractObject {
    static const int id_object = 24;
    public:
        CMetricsRiverflow(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CStates : public AbstractObject {
    static const int id_object = 25;
    public:
        CStates(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CPumpingReservoir : public AbstractObject {
    static const int id_object = 26;
    public:
        CPumpingReservoir(bool alloc=true) : AbstractObject(id_object, alloc) {};
        nb::dict budget(float flow_in);
};

class CPumping : public AbstractObject {
    static const int id_object = 27;
    public:
        CPumping(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CThornthwaiteReservoir : public AbstractObject{
    static const int id_object = 28;
    public:
        CThornthwaiteReservoir(bool alloc=true) : AbstractObject(id_object, alloc) {};
        nb::dict production(float rain, float pet);
};

class CProgressiveReservoir : public AbstractObject{
    static const int id_object = 29;
    public:
        CProgressiveReservoir(bool alloc=true) : AbstractObject(id_object, alloc) {};
        nb::dict production(float rain, float pet);
};

class CTransferReservoir : public AbstractObject{
    static const int id_object = 30;
    public:
        CTransferReservoir(bool alloc=true) : AbstractObject(id_object, alloc) {};
        nb::dict transfer(float effective_rainfall, int deltat);
};

class CGroundwater : public AbstractObject{
    static const int id_object = 31;
    public:
        CGroundwater(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CWatershed : public AbstractObject{
    static const int id_object = 32;
    public:
        CWatershed(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CTomlError : public AbstractObject{
    static const int id_object = 33;
    public:
        CTomlError(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CTree : public AbstractObject{
    static const int id_object = 34;
    public:
        CTree(bool alloc=true) : AbstractObject(id_object, alloc) {};
        void setConnection(ndarray_2d_int &v);
        ndarray_2d_int getConnection();
        ndarray_2d_float getStepsToUpdate(int ibas);
};

class CInput : public AbstractObject{
    static const int id_object = 35;
    public:
        CInput(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class COutput : public AbstractObject{
    static const int id_object = 36;
    public:
        COutput(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CStatesCollection : public AbstractObject{
    static const int id_object = 37;
    public:
        CStatesCollection(bool alloc=true) : AbstractObject(id_object, alloc) {};
        CTomlError from_file(std::string &v);
        void to_file(std::string &v, vector<int> &ids);
};

class CInputCollection : public AbstractObject{
    static const int id_object = 38;
    public:
        CInputCollection(bool alloc=true) : AbstractObject(id_object, alloc) {};
        CTomlError from_files();
};

class CForecastOutputCollection : public AbstractObject{
    static const int id_object = 39;
    public:
        CForecastOutputCollection(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class COutputCollection : public AbstractObject{
    static const int id_object = 40;
    public:
        COutputCollection(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CSimulation : public AbstractObject {
    static const int id_object = 0;
    public:
        CSimulation(bool alloc=true) : AbstractObject(id_object, alloc) {};
        CSimulation(int id_object2, bool alloc=true) : AbstractObject(id_object2, alloc) {};
        template <typename T> T getPointer(int d);
        void run(int istart, int iend, bool update_param);
        void watertable_simulation(int istep);
        std::unique_ptr<CStatesCollection> getStates(int istep);
        void setStates(CStatesCollection &v, int istep, bool only_levels);
        ndarray_2d_float getFlowLocal();
        CTomlError to_toml(std::string &v, COptimizationSettings &os, CForecastSettings &fs);
        CTomlError write_outputs(
            std::string &v,
            COptimizationSettings &os,
            CForecastSettings &fs,
            COutputSettings &ss
        );
};

class COptiSimulation : public CSimulation {
    static const int id_object = 1;
    public:
        COptiSimulation(bool alloc=true) : CSimulation(id_object, alloc) {};
        COptiSimulation(int id_object2, bool alloc=true) : CSimulation(id_object2, alloc) {};
};

class CForecastSimulation : public COptiSimulation {
    static const int id_object = 2;
    public:
        CForecastSimulation(bool alloc=true) : COptiSimulation(id_object, alloc) {};
};

class CModel : public AbstractObject{
    static const int id_object = 41;
    public:
        CModel(bool alloc=true) : AbstractObject(id_object, alloc) {};
        tuple<CSimulation*, CTomlError*> create_simulation(CSimulationSettings &v);
        tuple<CSimulation*, CTomlError*> run_simulation(CSimulationSettings &v);
        tuple<COptiSimulation*, CTomlError*> run_optimization(COptimizationSettings &v);
        tuple<CForecastSimulation*, CTomlError*> run_forecast(CForecastSettings &v);
        void setDefaultInitStates();
        CTomlError setInputs(CInputCollection &v);
        CInputCollection getInputs();
        CTomlError to_toml(std::string &v, CTree &t);
        CTomlError from_toml(std::string &v);
};

class CArrayString : public AbstractObject {
    static const int id_object = 42;
    public:
        CArrayString(bool alloc=true) : AbstractObject(id_object, alloc) {};
};

class CInfluence : public AbstractObject {
    static const int id_object = 43;
    public:
        CInfluence(bool alloc=true) : AbstractObject(id_object, alloc) {};
};
#endif