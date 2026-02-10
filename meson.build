# rameau
project(
    'rameau',
    ['fortran', 'c', 'cpp'],
    version : run_command('python', 'find_version.py').stdout().strip(),
    default_options : [
        'buildtype=release',
        'b_vscrt=static_from_buildtype',
        'c_std=c17',
        'cpp_std=c++17'
    ],
)

fc = meson.get_compiler('fortran')

compile_args = []
if fc.get_id() == 'gcc'
    compile_args += ['-cpp', 'Wno-missing-include-dirs']
    if host_machine.system() == 'windows'
        compile_args += ['-w']
    endif
elif fc.get_id() in ['intel-llvm', 'intel', 'intel-llvm-cl', 'intel-cl']
    compile_args += ['-fpp']
endif

add_project_arguments(fc.get_supported_arguments(compile_args), language: 'fortran')

# python dependency
py = import('python').find_installation(pure: false)
dep_py = py.dependency()

# nanobind dependency
nb_dep = dependency('nanobind')

# datetime-fortran dependency
datetimefortran_dep = dependency(
    'datetime-fortran',
    fallback: ['datetime-fortran', 'datetimefortran_dep']
)

# stdlib-fortran subproject depency
cmake = import('cmake')
opt_var = cmake.subproject_options()
opt_var.add_cmake_defines({
    'BUILD_TESTING': 'off',
    'CMAKE_Fortran_MODULE_DIRECTORY': ''
})
opt_var.append_compile_args('fortran', '-fPIC')
opt_var.append_compile_args('c', '-fPIC')
stdlib_proj = cmake.subproject('fortran_stdlib', options: opt_var)
stdlib_dep = stdlib_proj.dependency('fortran_stdlib')

# toml-fortran dependency
tomlf_dep = dependency(
    'toml-f',
    version: '>=0.2.0',
    fallback: ['toml-f', 'tomlf_dep'],
    default_options: ['default_library=static'],
)

# subdirectories
subdir('src')
subdir('rameau')
subdir('tests')

largs = []
if fc.get_id() == 'gcc' and host_machine.system() == 'windows'
    largs = ['-static', '-lquadmath']
endif

# executable
e = executable('rameau-cli-' + build_machine.cpu_family() + '-' + build_machine.system() + '-' + meson.project_version(), 'src/main.f90',
    link_with: librameau_static,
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