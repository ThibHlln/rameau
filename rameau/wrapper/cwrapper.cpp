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
#include <nanobind/stl/string.h>

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void main_run_main(char *file_toml);
extern "C" void main_print_help();

void _main(std::string s) {
    char *v = s.data();
    main_run_main(v);
}

void init_correction(nb::module_ &);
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
void init_forecast_parameter(nb::module_ &);
void init_forecast_correction(nb::module_ &);
void init_groundwater(nb::module_ &);
void init_forecast_settings(nb::module_ &);
void init_optimization_settings(nb::module_ &);
void init_spinup_settings(nb::module_ &);
void init_simulation_settings(nb::module_ &);
void init_meteo(nb::module_ &);
void init_river(nb::module_ &);
void init_input(nb::module_ &);
void init_datetime_f(nb::module_ &);
void init_input_format(nb::module_ &);
void init_toml_error(nb::module_ &);
void init_metrics(nb::module_ &);
void init_output(nb::module_ &);
void init_watershed(nb::module_ &);
void init_tree(nb::module_ &);
void init_input_collection(nb::module_ &);
void init_output_collection(nb::module_ &);
void init_states(nb::module_ &);
void init_states_collection(nb::module_ &);
void init_model(nb::module_ &);
void init_forecast_output_collection(nb::module_ &);
void init_simulation(nb::module_ &);
void init_output_settings(nb::module_ &);
void init_abstract_object(nb::module_ &);

NB_MODULE(cwrapper, m) {
    nb::set_leak_warnings(false);
    m.def("_main", &_main, "s"_a = "");
    init_abstract_object(m);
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
    init_forecast_parameter(m);
    init_forecast_correction(m);
    init_groundwater(m);
    init_forecast_settings(m);
    init_optimization_settings(m);
    init_spinup_settings(m);
    init_simulation_settings(m);
    init_meteo(m);
    init_river(m);
    init_input(m);
    init_datetime_f(m);
    init_input_format(m);
    init_toml_error(m);
    init_metrics(m);
    init_output(m);
    init_watershed(m);
    init_tree(m);
    init_input_collection(m);
    init_output_collection(m);
    init_states(m);
    init_states_collection(m);
    init_model(m);
    init_forecast_output_collection(m);
    init_simulation(m);
    init_output_settings(m);
}