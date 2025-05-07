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

extern "C" void wrapper_alloc(void *ptr, int *id_object);
extern "C" void wrapper_dealloc(void *ptr, int *id_object);
extern "C" void wrapper_set_float(void *ptr, int *id_object, float* val, int *id_val);
extern "C" void wrapper_get_float(void *ptr, int *id_object, float* val, int *id_val);
extern "C" void wrapper_set_int(void *ptr, int *id_object, int* val, int *id_val);
extern "C" void wrapper_get_int(void *ptr, int *id_object, int* val, int *id_val);
extern "C" void wrapper_set_bool(void *ptr, int *id_object, bool* val, int *id_val);
extern "C" void wrapper_get_bool(void *ptr, int *id_object, bool* val, int *id_val);
extern "C" void wrapper_set_derived_type(void *ptr, int *id_object, void* val, int *val_ptr_id, int *val_id);
extern "C" void wrapper_get_derived_type(void *ptr, int *id_object, void* val, int *val_ptr_id, int *val_id);

class AbstractObject {
    private:
        bool _alloc;
        int _id_object;
    public:
        void *_ptr = nullptr;
        AbstractObject(int id_object, bool alloc);
        ~AbstractObject();
        void setFloat(float &val, int id_val);
        float getFloat(int id_val);
        void setInt(int &val, int id_val);
        int getInt(int id_val);
        void setBool(bool &val, int id_val);
        bool getBool(int id_val);
        template <typename T> void setDerivedType(T &val, int val_id);
        template <typename T> T getDerivedType(int val_id);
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
#endif