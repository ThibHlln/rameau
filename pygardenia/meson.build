nb_dir = run_command(py,
  [
    '-c',
    'import os; import nanobind; print(os.path.dirname(nanobind.__file__))'
  ],
  check: true
).stdout().strip()


src = [
    'wrapper/include/nb_defs.h', # needed for MINGW compatibility
    nb_dir + '/src/nb_internals.cpp',
    nb_dir + '/src/nb_func.cpp',
    nb_dir + '/src/nb_type.cpp',
    nb_dir + '/src/nb_enum.cpp',
    nb_dir + '/src/nb_ndarray.cpp',
    nb_dir + '/src/nb_static_property.cpp',
    nb_dir + '/src/common.cpp',
    nb_dir + '/src/error.cpp',
    nb_dir + '/src/trampoline.cpp',
    nb_dir + '/src/implicit.cpp',
]

nb_inc = include_directories(
    nb_dir + '/include',
    nb_dir + '/src',
    nb_dir + '/ext/robin_map/include'
)

nb_lib = static_library(
    'nanobind',
    src,
    include_directories : [nb_inc],
    dependencies : [dep_py]
)

nb_dep = declare_dependency(
    link_with : [nb_lib],
    include_directories : [nb_inc],
    dependencies : [dep_py]
)

subdir('wrapper')
subdir('utils')
subdir('core')

python_sources = [
  '__init__.py',
  '_typing.py',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia'
)