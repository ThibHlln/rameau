# Fortran library
sources = files([
    'fortran/utils_strings.f90',
    'fortran/wrapper_criteria.f90',
    'fortran/wrapper_datetime.f90',
    'fortran/wrapper_forecast_control.f90',
    'fortran/wrapper_mod_main.f90',
    'fortran/wrapper_output.f90',
    'fortran/wrapper_outputs_control.f90',
    'fortran/wrapper_serde_error.f90',
])

libwrapper_static = static_library(
    'wrapper_gardenia',
    sources,
    link_with : libgardenia_static,
    dependencies : [tomlf_dep, datetimefortran_dep],
)

# Python extensions
components = {
  'serde_error':'serde_error.pyx',
  'mod_main':'mod_main.pyx',
  'criteria':'criteria.pyx',
  'output':'output.pyx',
  'outputs_control':'outputs_control.pyx',
  'datetime_f':'datetime_f.pyx'
}

incdir_numpy = run_command(py,
  [
    '-c',
    'import os; os.chdir(".."); import numpy; print(numpy.get_include())'
  ],
  check: true
).stdout().strip()

inc_np = include_directories(incdir_numpy)

foreach name, source : components
  py.extension_module(
    name,
    [source],
    include_directories : [inc_np],
    link_with : [libwrapper_static],
    dependencies : [dep_py],
    override_options : ['buildtype=release'],
    install : true,
    subdir : 'pygardenia/wrappers'
  )
endforeach

python_sources = [
  '__init__.py',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/wrappers'
)