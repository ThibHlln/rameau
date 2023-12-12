#include <nanobind/nanobind.h>
///#include <nanobind/intrusive/counter.inl>

namespace nb = nanobind;
using namespace nb::literals;

void init_correction(nb::module_ &);
void init_parameter(nb::module_ &);

NB_MODULE(cwrapper, m) {
    ///nb::intrusive_init(
    ///    [](PyObject *o) noexcept {
    ///        nb::gil_scoped_acquire guard;
    ///        Py_INCREF(o);
    ///    },
    ///    [](PyObject *o) noexcept {
    ///        nb::gil_scoped_acquire guard;
    ///        Py_DECREF(o);
    ///    });

    ///nb::class_<nb::intrusive_base>(
    ///    m, "intrusive_base",
    ///    nb::intrusive_ptr<nb::intrusive_base>(
    ///        [](nb::intrusive_base *o, PyObject *po) noexcept { o->set_self_py(po); }));

    init_parameter(m);
    init_correction(m);
}