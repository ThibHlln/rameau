link_args = []

if host_machine.system() == 'windows'
    if fc.get_id() == 'gcc'
        link_args += ['-static', '-static-libgcc', '-static-libstdc++', '-lquadmath']
    endif
endif

inc_wrap_dir = include_directories('include')

py.extension_module(
    'cwrapper',
    [
      'base.cpp',
      'base.f90',
      'watershed.cpp',
      'watershed_wrapper.f90',
      'cwrapper.cpp',
      'datetime_f.cpp',
      'datetime_f_wrapper.f90',
      'toml_error.cpp',
      'toml_error_wrapper.f90',
      'forecast_output_collection.cpp',
      'forecast_output_collection_wrapper.f90',
      'forecast_settings.cpp',
      'forecast_settings_wrapper.f90',
      'groundwater.cpp',
      'groundwater_reservoir.cpp',
      'groundwater_reservoir_wrapper.f90',
      'groundwater_wrapper.f90',
      'helpers_timedelta.cpp',
      'input.cpp',
      'input_collection.cpp',
      'input_collection_wrapper.f90',
      'input_format.cpp',
      'input_format_wrapper.f90',
      'input_wrapper.f90',
      'meteo.cpp',
      'meteo_wrapper.f90',
      'metrics.cpp',
      'metrics_wrapper.f90',
      'model.cpp',
      'model_wrapper.f90',
      'optimization_settings.cpp',
      'optimization_settings_wrapper.f90',
      'output.cpp',
      'output_collection.cpp',
      'output_collection_wrapper.f90',
      'output_wrapper.f90',
      'progressive_reservoir.cpp',
      'progressive_reservoir_wrapper.f90',
      'pumping.cpp',
      'pumping_reservoir.cpp',
      'pumping_reservoir_wrapper.f90',
      'pumping_wrapper.f90',
      'river.cpp',
      'river_wrapper.f90',
      'simulation.cpp',
      'simulation_settings.cpp',
      'simulation_settings_wrapper.f90',
      'simulation_wrapper.f90',
      'snow_reservoir.cpp',
      'snow_reservoir_wrapper.f90',
      'spinup_settings.cpp',
      'spinup_settings_wrapper.f90',
      'states.cpp',
      'states_collection.cpp',
      'states_collection_wrapper.f90',
      'states_wrapper.f90',
      'thornthwaite_reservoir.cpp',
      'thornthwaite_reservoir_wrapper.f90',
      'transfer_reservoir.cpp',
      'transfer_reservoir_wrapper.f90',
      'tree.cpp',
      'tree_wrapper.f90',
      'utils_strings.f90',
      'mod_main_wrapper.f90'
    ],
    dependencies : [dep_py, nb_dep, librameau_dep, datetimefortran_dep, tomlf_dep, stdlib_dep],
    include_directories : inc_wrap_dir,
    install : true,
    subdir : 'rameau/wrapper/',
    link_args : link_args
)
py.install_sources(
  '__init__.py',
  subdir: 'rameau/wrapper/'
)
