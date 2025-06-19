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
      'wrapper_ftopy.cpp',
      'wrapper_ftopy.f90',
      'wrapper_sub_ftopy.cpp',
      'wrapper_sub_ftopy.f90',
      'utils_strings.f90',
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
