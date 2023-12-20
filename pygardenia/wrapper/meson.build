incdir_numpy = run_command(py,
  [
    '-c',
    'import os; os.chdir(".."); import numpy; print(numpy.get_include())'
  ],
  check: true
).stdout().strip()

inc_np = include_directories(incdir_numpy)

link_args = []

if host_machine.system() == 'windows'
    if fc.get_id() == 'gcc'
        link_args += ['-static', '-static-libgcc', '-lquadmath']
    endif
endif

# Fortran library
sources = files([
    'datetime_f_wrapper.f90',
    'forecast/forecast_output_control_wrapper.f90',
    'io/input_control_wrapper.f90',
    'io/input_wrapper.f90',
    'io/output_control_wrapper.f90',
    'io/output_wrapper.f90',
    'mod_main_wrapper.f90',
    'model_wrapper.f90',
    'parameters//surface/thornthwaite_reservoir_wrapper.f90',
    'parameters/basin_wrapper.f90',
    'parameters/correction_wrapper.f90',
    'parameters/files_wrapper.f90',
    'parameters/forecast/halflife_parameter_wrapper.f90',
    'parameters/forecast/halflife_correction_wrapper.f90',
    'parameters/forecast_options_wrapper.f90',
    'parameters/groundwater/groundwater_reservoir_wrapper.f90',
    'parameters/groundwater/groundwater_wrapper.f90',
    'parameters/groundwater/storage_wrapper.f90',
    'parameters/input_format_wrapper.f90',
    'parameters/meteo_wrapper.f90',
    'parameters/optimization_options_wrapper.f90',
    'parameters/overflow_wrapper.f90',
    'parameters/parameter_wrapper.f90',
    'parameters/pumping/pumping_reservoir_wrapper.f90',
    'parameters/pumping/pumping_wrapper.f90',
    'parameters/river_wrapper.f90',
    'parameters/snow/degree_day_wrapper.f90',
    'parameters/snow/snow_correction_wrapper.f90',
    'parameters/snow/snow_reservoir_wrapper.f90',
    'parameters/spinup_options_wrapper.f90',
    'parameters/simulation_options_wrapper.f90',
    'parameters/surface/progressive_reservoir_wrapper.f90',
    'parameters/transfer_reservoir_wrapper.f90',
    'parameters/tree_wrapper.f90',
    'records/_keywords_wrapper.f90',
    'records/serde_error_wrapper.f90',
    'simulation/simulation_wrapper.f90',
    'states/states_wrapper.f90',
    'states/states_control_wrapper.f90',
    'utils/criteria_wrapper.f90',
    'utils_strings.f90',
])

libwrapper_static = static_library(
    'wrapper_gardenia',
    sources,
    dependencies : [libgardenia_dep, datetimefortran_dep, tomlf_dep],
)
libwrapper_dep = declare_dependency(
    link_with:libwrapper_static,
)

inc_wrap_dir = include_directories('include')

py.extension_module(
    'cwrapper',
    [
      'correction.cpp',
      'cwrapper.cpp',
      'degree_day.cpp',
      'parameter.cpp',
      'pumping.cpp',
      'pumping_reservoir.cpp',
      'snow_correction.cpp',
      'snow_reservoir.cpp',
      'storage.cpp',
      'progressive_reservoir.cpp',
      'thornthwaite_reservoir.cpp',
      'overflow.cpp',
      'groundwater_reservoir.cpp',
      'files.cpp',
      'transfer_reservoir.cpp',
      'halflife_parameter.cpp',
      'halflife_correction.cpp',
      'groundwater.cpp',
    ],
    dependencies : [dep_py, libwrapper_dep, nb_dep],
    include_directories : inc_wrap_dir,
    install : true,
    subdir : 'pygardenia/wrapper/',
)
py.install_sources(
  '__init__.py',
  subdir: 'pygardenia/wrapper/'
)

#python_sources = [
#  '__init__.py',
  #'basin.pyi',
  #'correction.pyi',
  #'files.pyi',
  #'forecast_options.pyi',
  #'input_format.pyi',
  #'meteo.pyi',
  #'optimization_options.pyi',
  #'overflow.pyi',
#  'parameter.py',
  #'river.pyi',
  #'simulation_options.pyi',
  #'spinup_options.pyi',
  #'transfer_reservoir.pyi',
  #'tree.pyi',
#]

#py.install_sources(
#  python_sources,
#  subdir: 'pygardenia/core/'
#)
#subdir('forecast')
#subdir('io')
#subdir('parameters')
#subdir('records')
#subdir('simulation')
#subdir('utils')
#subdir('states')

# Python extensions
#components = {
#  '_base_wrapper_class':'_base_wrapper_class.pyx',
#  'datetime_f':'datetime_f.pyx',
#  'mod_main':'mod_main.pyx',
#  'model':'model.pyx',
#}
#
#foreach name, source : components
#  py.extension_module(
#    name,
#    [source],
#    include_directories : [inc_np],
#    dependencies : [dep_py, libwrapper_dep],
#    install : true,
#    subdir : 'pygardenia/wrappers',
#    link_args : link_args
#  )
#endforeach
#
#python_sources = [
#  '__init__.py',
##  '_base_wrapper_class.pyi',
##  '_utils.py',
##  'datetime_f.pyi',
##  'model.pyi',
#]
#
#py.install_sources(
#  python_sources,
#  subdir: 'pygardenia/wrappers'
#)