#include <nanobind/nanobind.h>
#include <ISO_Fortran_binding.h>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void parameter_alloc(void *ptr);
extern "C" void parameter_dealloc(void *ptr);
extern "C" void parameter_set_value(void *ptr, float *val);
extern "C" void parameter_get_value(void *ptr, float *val);
extern "C" void parameter_set_lower(void *ptr, float *val);
extern "C" void parameter_get_lower(void *ptr, float *val);
extern "C" void parameter_set_upper(void *ptr, float *val);
extern "C" void parameter_get_upper(void *ptr, float *val);
extern "C" void parameter_set_opti(void *ptr, bool *val);
extern "C" void parameter_get_opti(void *ptr, bool *val);
extern "C" void parameter_set_sameas(void *ptr, int *val);
extern "C" void parameter_get_sameas(void *ptr, int *val);

class Parameter {
    private:
        bool _alloc;

    public:
        void *_ptr;
        Parameter(bool alloc) {
            _alloc = alloc;
            if (_alloc) {
                parameter_alloc(&_ptr);
            }
        }

        ~Parameter() {
            if (_alloc) {
                parameter_dealloc(&_ptr);
            }
        }

        void setValue(float v) {
            parameter_set_value(&_ptr, &v);
        }

        float getValue() {
            float v;
            parameter_get_value(&_ptr, &v);
            return v;
        }

        void setLower(float v) {
            parameter_set_lower(&_ptr, &v);
        }

        float getLower() {
            float v;
            parameter_get_lower(&_ptr, &v);
            return v;
        }

        void setUpper(float v) {
            parameter_set_upper(&_ptr, &v);
        }

        float getUpper() {
            float v;
            parameter_get_upper(&_ptr, &v);
            return v;
        }

        void setSameas(int v) {
            parameter_set_sameas(&_ptr, &v);
        }

        float getSameas() {
            int v;
            parameter_get_sameas(&_ptr, &v);
            return v;
        }

        void setOpti(bool v) {
            parameter_set_opti(&_ptr, &v);
        }

        bool getOpti() {
            bool v;
            parameter_get_opti(&_ptr, &v);
            return v;
        }
};

NB_MODULE(parameter, m) {
    nb::class_<Parameter>(m, "Parameter", "Docstring")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def_prop_rw("value",
            [](Parameter &t) { return t.getValue(); },
            [](Parameter &t, float v) { t.setValue(v); }
        )
        .def_prop_rw("lower",
            [](Parameter &t) { return t.getLower(); },
            [](Parameter &t, float v) { t.setLower(v); }
        )
        .def_prop_rw("upper",
            [](Parameter &t) { return t.getUpper(); },
            [](Parameter &t, float v) { t.setUpper(v); }
        )
        .def_prop_rw("opti",
            [](Parameter &t) { return t.getOpti(); },
            [](Parameter &t, bool v) { t.setOpti(v); }
        )
        .def_prop_rw("sameas",
            [](Parameter &t) { return t.getSameas(); },
            [](Parameter &t, int v) { t.setSameas(v); }
        );
}