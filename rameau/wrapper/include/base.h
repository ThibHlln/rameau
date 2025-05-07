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

#include <nanobind/stl/string.h>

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

class AbstractObject {
    private:
        bool _alloc;
        int _id_object;
    public:
        void *_ptr = nullptr;
        AbstractObject(int id_object, bool alloc);
        ~AbstractObject();
        void setFloat(float &val, int val_id);
        float getFloat(int val_id);
        void setInt(int &val, int val_id);
        int getInt(int val_id);
        void setBool(bool &val, int val_id);
        bool getBool(int val_id);
        template <typename T> void setDerivedType(T &val, int val_id);
        template <typename T> T getDerivedType(int val_id);
        void setString(std::string &val, int val_id);
        std::string getString(int val_id);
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
#endif