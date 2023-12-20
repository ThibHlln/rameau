#include <nanobind/nanobind.h>
///#include <nanobind/intrusive/counter.inl>

namespace nb = nanobind;
using namespace nb::literals;

void init_correction(nb::module_ &);
void init_parameter(nb::module_ &);
void init_degree_day(nb::module_ &);
void init_snow_correction(nb::module_ &);
void init_snow_reservoir(nb::module_ &);
void init_pumping_reservoir(nb::module_ &);
void init_pumping(nb::module_ &);
void init_thornthwaite_reservoir(nb::module_ &);
void init_progressive_reservoir(nb::module_ &);
void init_storage(nb::module_ &);
void init_overflow(nb::module_ &);
void init_groundwater_reservoir(nb::module_ &);
void init_files(nb::module_ &);
void init_transfer_reservoir(nb::module_ &);
void init_halflife_parameter(nb::module_ &);
void init_halflife_correction(nb::module_ &);
void init_groundwater(nb::module_ &);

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
    init_degree_day(m);
    init_snow_correction(m);
    init_snow_reservoir(m);
    init_pumping_reservoir(m);
    init_pumping(m);
    init_thornthwaite_reservoir(m);
    init_progressive_reservoir(m);
    init_storage(m);
    init_overflow(m);
    init_groundwater_reservoir(m);
    init_files(m);
    init_transfer_reservoir(m);
    init_halflife_parameter(m);
    init_halflife_correction(m);
    init_groundwater(m);
}