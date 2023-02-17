add_library(libavengers STATIC ""
    mod_basin.f90
    mod_basin_tree.f90
    parameters/mod_parameter.f90
    parameters/mod_delay.f90
    mod_input.f90
    mod_multiple_inputs.f90
    mod_inputs_control.f90
    mod_io.f90
    mod_output.f90
    mod_outputs_control.f90
    mod_simulation.f90
    mod_tomlconfig.f90
    production/edijatno_reservoir.f90
    production/thornthwaite_reservoir.f90
)