# Fortran library
sources = files([
    'utils_strings.f90',
    'criteria_wrapper.f90',
    'mod_main_wrapper.f90',
    'opti_control_wrapper.f90',
    'serde_error_wrapper.f90',
])

libwrapper_static = static_library(
    'wrapper_avenger',
    sources,
    link_with : libavengers_static,
    dependencies : [tomlf_dep, datetimefortran_dep],
)

# Python extensions
components = {
  'serde_error':'serde_error.pyx',
  'mod_main':'mod_main.pyx',
  'criteria':'criteria.pyx',
  'opti_control':'opti_control.pyx',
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
    subdir : 'pyavengers/wrappers'
  )
endforeach

python_sources = [
  '__init__.py',
]

py.install_sources(
  python_sources,
  subdir: 'pyavengers/wrappers'
)