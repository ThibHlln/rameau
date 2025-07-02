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
extern "C" void tree_get_connection(void *ptr, void *ptr1, int* d);
extern "C" void tree_set_connection(void *ptr, void *ptr1, int *d);
extern "C" void tree_get_steps_to_update(void *ptr, int *ibas, int *d, float *val);
extern "C" void tree_get_steps_to_update_size(void *ptr, int *ibas, int *d);

extern "C" void transfer_reservoir_transfer(void *ptr, float *total_runoff, int *deltat,
    float *runoff, float *seepage, float *overflow);

extern "C" void thornthwaite_reservoir_production(void *ptr, float *rain,
    float *pet, float *runoff, float *aet, float *upet);

extern "C" void states_collection_get_error(void *ptr, void *ptr1);
extern "C" void states_collection_from_file(void * ptr, char *var, int *len1);
extern "C" void states_collection_to_file(void * ptr, char *var, int *len1, int *ids, int *d);

extern "C" void snow_reservoir_production(
    void *ptr, float *rain, float *pet,
    float* snow, float* temp, int* deltat, float* soilmelt,
    float* snowmelt, float* runoff, float *aet, float *upet
);

extern "C" void simulation_run(void *ptr, int* istart, int *iend, bool *update_param);
extern "C" void simulation_watertable_simulation(void *ptr, int* istep);
extern "C" void simulation_get_states(void *ptr, void *ptr1, int *istep);
extern "C" void simulation_set_states(void *ptr, void *ptr1, int *istep, bool *only_levels);
extern "C" void simulation_get_flow_local_size(void *ptr, int *d);
extern "C" void simulation_get_flow_local(void *ptr, int *d, float *val);
extern "C" void simulation_dump_to_toml(
    void *ptr, char *file_toml, int *len1,
    void *ptr_opt, void *ptr_for
);
extern "C" void simulation_write_outputs(
    void *ptr, char *dir, int *len1,
    void *ptr_opt, void *ptr_for, void *ptr_output
);

extern "C" void edijatno_reservoir_production(void *ptr, float *rain, float *pet, float *runoff, float *aet, float *upet);

extern "C" void pumping_reservoir_budget(void *ptr, float *flow_in, float *flow_out);

extern "C" void model_create_simulation(void *ptr, void *ptr1, void *ptr2);
extern "C" void model_run_simulation(void *ptr, void *ptr1, void *ptr2);
extern "C" void model_run_optimization(void *ptr, void *ptr1, void *ptr2);
extern "C" void model_run_forecast(void *ptr, void *ptr1, void *ptr2);
extern "C" void model_dump_to_toml(void *ptr, char *file_toml, void *ptr1, int *len1);
extern "C" void model_load_from_toml(void *ptr, char *file_toml, int *len1);
extern "C" void model_set_default_init_states(void *ptr);

extern "C" void input_collection_read_data_from_files(void *ptr);

extern "C" void groundwater_reservoir_transfer(void *ptr, float *seepage,
    int *deltat, float *baseflow, float *drainage,
    float *gw_overflow, float *exchanges, float *unmet_pump
);

extern "C" void datetime_get_datetime(void *ptr, int *year,
        int *month, int *day, int *hour,
        int *minute, int *second, int *millisecond
    );
extern "C" void datetime_set_datetime(void *ptr, int *year,
        int *month, int *day, int *hour,
        int *minute, int *second, int *millisecond
    );

