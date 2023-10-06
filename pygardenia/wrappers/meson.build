# Fortran library
sources = files([
    'fortran/utils_strings.f90',
    'fortran/wrapper_basin.f90',
    'fortran/wrapper_correction.f90',
    'fortran/wrapper_criteria.f90',
    'fortran/wrapper_datetime.f90',
    'fortran/wrapper_degree_day.f90',
    'fortran/wrapper_edijatno_reservoir.f90',
    'fortran/wrapper_files.f90',
    'fortran/wrapper_forecast.f90',
    'fortran/wrapper_forecast_output_control.f90',
    'fortran/wrapper_groundwater.f90',
    'fortran/wrapper_groundwater_reservoir.f90',
    'fortran/wrapper_input.f90',
    'fortran/wrapper_input_control.f90',
    'fortran/wrapper_input_format.f90',
    'fortran/wrapper_keywords.f90',
    'fortran/wrapper_meteo.f90',
    'fortran/wrapper_mod_main.f90',
    'fortran/wrapper_model.f90',
    'fortran/wrapper_optimization.f90',
    'fortran/wrapper_output.f90',
    'fortran/wrapper_output_control.f90',
    'fortran/wrapper_output_control.f90',
    'fortran/wrapper_overflow.f90',
    'fortran/wrapper_parameter.f90',
    'fortran/wrapper_pumping.f90',
    'fortran/wrapper_pumping_reservoir.f90',
    'fortran/wrapper_river.f90',
    'fortran/wrapper_serde_error.f90',
    'fortran/wrapper_simulation.f90',
    'fortran/wrapper_snow_correction.f90',
    'fortran/wrapper_snow_reservoir.f90',
    'fortran/wrapper_storage.f90',
    'fortran/wrapper_thornthwaite_reservoir.f90',
    'fortran/wrapper_transfer_reservoir.f90',
    'fortran/wrapper_tree.f90',
])

libwrapper_static = static_library(
    'wrapper_gardenia',
    sources,
    dependencies : [libgardenia_dep, datetimefortran_dep, tomlf_dep],
)
libwrapper_dep = declare_dependency(
    link_with:libwrapper_static,
)

# Python extensions
components = {
  '_keywords':'_keywords.pyx',
  '_base_wrapper_class':'_base_wrapper_class.pyx',
  'basin':'basin.pyx',
  'correction':'correction.pyx',
  'criteria':'criteria.pyx',
  'datetime_f':'datetime_f.pyx',
  'degree_day':'degree_day.pyx',
  'files':'files.pyx',
  'forecast':'forecast.pyx',
  'forecast_output_control':'forecast_output_control.pyx',
  'groundwater':'groundwater.pyx',
  'gw_res':'gw_res.pyx',
  'input':'input.pyx',
  'input_control':'input_control.pyx',
  'input_format':'input_format.pyx',
  'meteo':'meteo.pyx',
  'mod_main':'mod_main.pyx',
  'model':'model.pyx',
  'optimization':'optimization.pyx',
  'output':'output.pyx',
  'output_control':'output_control.pyx',
  'overflow':'overflow.pyx',
  'parameter':'parameter.pyx',
  'prog_res':'prog_res.pyx',
  'pumping':'pumping.pyx',
  'pumping_res':'pumping_res.pyx',
  'river':'river.pyx',
  'serde_error':'serde_error.pyx',
  'simulation':'simulation.pyx',
  'snow_correction':'snow_correction.pyx',
  'snow_res':'snow_res.pyx',
  'storage':'storage.pyx',
  'thorn_res':'thorn_res.pyx',
  'transfer_res':'transfer_res.pyx',
  'tree':'tree.pyx',
}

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

foreach name, source : components
  py.extension_module(
    name,
    [source],
    include_directories : [inc_np],
    dependencies : [dep_py, libwrapper_dep],
    install : true,
    subdir : 'pygardenia/wrappers',
    link_args : link_args
  )
endforeach

python_sources = [
  '__init__.py',
  '_base_wrapper_class.pyi',
  '_keywords.pyi',
  '_utils.py',
  'basin.pyi',
  'correction.pyi',
  'criteria.pyi',
  'datetime_f.pyi',
  'degree_day.pyi',
  'files.pyi',
  'forecast.pyi',
  'forecast_output_control.pyi',
  'groundwater.pyi',
  'gw_res.pyi',
  'input.pyi',
  'input_control.pyi',
  'input_format.pyi',
  'meteo.pyi',
  'model.pyi',
  'optimization.pyi',
  'output.pyi',
  'output_control.pyi',
  'overflow.pyi',
  'parameter.pyi',
  'prog_res.pyi',
  'pumping.pyi',
  'pumping_res.pyi',
  'river.pyi',
  'snow_correction.pyi',
  'snow_res.pyi',
  'storage.pyi',
  'thorn_res.pyi',
  'transfer_res.pyi',
  'tree.pyi',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/wrappers'
)