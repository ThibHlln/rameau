# gardenia 9
project(
    'gardenia',
    ['fortran', 'c', 'cpp'],
    default_options : [
        'buildtype=release',
        'b_vscrt=static_from_buildtype',
    ],
)

fc = meson.get_compiler('fortran')
if fc.get_id() == 'gcc'
    add_global_arguments('-cpp', language: 'fortran')
    if host_machine.system() == 'windows'
        add_global_arguments('-w', language: 'fortran')
    endif
    add_global_arguments('-std=c++17', language: 'cpp')
elif fc.get_id() in ['intel-llvm', 'intel', 'intel-llvm-cl', 'intel-cl']
    add_global_arguments('-fpp', language: 'fortran')
endif

#add_project_link_arguments(['-static', '-lgfortran', '-static-libgfortran', '-static-libgcc', '-static-libstdc++'], language : ['fortran', 'c', 'cpp'])
#add_project_link_arguments(['-static', '-static-libgfortran', '-static-libgcc', '-static-libstdc++'], language : ['fortran', 'c', 'cpp'])

py = import('python').find_installation(pure: false)
dep_py = py.dependency()

nb_dep = dependency(
    'nanobind',
    fallback: ['nanobind', 'nb_dep']
)

datetimefortran_dep = dependency(
    'datetime-fortran',
    fallback: ['datetime-fortran', 'datetimefortran_dep']
)

stdlib_dep = dependency(
    'stdlib',
    fallback: ['stdlib', 'stdlib_dep']
)

tomlf_dep = dependency(
    'toml-f',
    version: '>=0.2.0',
    fallback: ['toml-f', 'tomlf_dep'],
    default_options: ['default_library=static'],
)

# subdir
subdir('src')
subdir('pygardenia')
subdir('tests')

largs = []
if fc.get_id() == 'gcc' and host_machine.system() == 'windows'
    largs = ['-static', '-lquadmath']
endif

# executable
e = executable('gardenia', 'src/main.f90',
    link_with: libgardenia_static,
    link_args : largs,
    dependencies : [tomlf_dep, datetimefortran_dep, stdlib_dep],
)

#test(
#    'SelleMorvillers', e,
#    args : ['selle_morvillers.toml'],
#    workdir : meson.project_source_root() + '/tests/data/selle_morvillers'
#)
#
#test(
#    'MarneBarrage', e,
#    args : ['Eros_Marne.toml'],
#    workdir : meson.project_source_root() + '/tests/data/marne_barrage',
#    timeout : 0
#)