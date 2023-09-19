# Fortran library
sources = files([
    'fortran/utils_strings.f90',
    'fortran/wrapper_datetime.f90',
    'fortran/wrapper_parameter.f90',
    'fortran/wrapper_mod_main.f90',
    'fortran/wrapper_output_control.f90',
    'fortran/wrapper_serde_error.f90',
    'fortran/wrapper_input_format.f90',
    'fortran/wrapper_input.f90',
    'fortran/wrapper_output.f90',
    'fortran/wrapper_input_control.f90',
    'fortran/wrapper_river.f90',
    'fortran/wrapper_thornthwaite_reservoir.f90',
    'fortran/wrapper_edijatno_reservoir.f90',
    'fortran/wrapper_transfer_reservoir.f90',
    'fortran/wrapper_groundwater_reservoir.f90',
    'fortran/wrapper_correction.f90',
    'fortran/wrapper_overflow.f90',
    'fortran/wrapper_groundwater.f90',
    'fortran/wrapper_storage.f90',
    'fortran/wrapper_degree_day.f90',
    'fortran/wrapper_snow_correction.f90',
    'fortran/wrapper_snow_reservoir.f90',
    'fortran/wrapper_pumping_reservoir.f90',
    'fortran/wrapper_pumping.f90',
    'fortran/wrapper_meteo.f90',
    'fortran/wrapper_basin.f90',
    'fortran/wrapper_tree.f90',
    'fortran/wrapper_simulation.f90',
    'fortran/wrapper_criteria.f90',
    'fortran/wrapper_output_control.f90',
    'fortran/wrapper_model.f90',
    'fortran/wrapper_optimization.f90',
    'fortran/wrapper_forecast.f90',
    'fortran/wrapper_keywords.f90',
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
  'thorn_res':'thorn_res.pyx',
  'prog_res':'prog_res.pyx',
  'transfer_res':'transfer_res.pyx',
  'gw_res':'gw_res.pyx',
  'snow_res':'snow_res.pyx',
  'serde_error':'serde_error.pyx',
  'mod_main':'mod_main.pyx',
  'parameter':'parameter.pyx',
  'river':'river.pyx',
  'correction':'correction.pyx',
  'output_control':'output_control.pyx',
  'datetime_f':'datetime_f.pyx',
  'input_format':'input_format.pyx',
  'input':'input.pyx',
  'output':'output.pyx',
  'input_control':'input_control.pyx',
  'overflow':'overflow.pyx',
  'groundwater':'groundwater.pyx',
  'storage':'storage.pyx',
  'degree_day':'degree_day.pyx',
  'snow_correction':'snow_correction.pyx',
  'pumping_res':'pumping_res.pyx',
  'pumping':'pumping.pyx',
  'meteo':'meteo.pyx',
  'basin':'basin.pyx',
  'tree':'tree.pyx',
  'simulation':'simulation.pyx',
  'criteria':'criteria.pyx',
  'model':'model.pyx',
  'optimization':'optimization.pyx',
  'forecast':'forecast.pyx',
  '_keywords':'_keywords.pyx',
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
  '_utils.py',
  'parameter.pyi',
  'correction.pyi',
  'degree_day.pyi',
  'datetime_f.pyi',
  'forecast.pyi',
  'groundwater.pyi',
  'gw_res.pyi',
  'overflow.pyi',
  'storage.pyi',
  'prog_res.pyi',
  'thorn_res.pyi',
  'transfer_res.pyi',
  'snow_correction.pyi',
  'snow_res.pyi',
  'river.pyi',
  'pumping_res.pyi',
  'pumping.pyi',
  'meteo.pyi',
  'basin.pyi',
  'input_control.pyi',
  'input.pyi',
  'model.pyi',
  'optimization.pyi',
  'tree.pyi',
  'output_control.pyi',
  'output.pyi',
  'criteria.pyi',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/wrappers'
)