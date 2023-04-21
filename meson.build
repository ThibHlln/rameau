project(
    'avengers',
    ['fortran', 'c', 'cython'],
    default_options : [
      'fortran_args="-fpp"',
      'buildtype=release',
      'b_vscrt=static_from_buildtype'
    ],
)

py = import('python').find_installation(pure: false)
dep_py = py.dependency()

cmake = import('cmake')
opt_var = cmake.subproject_options()
opt_var.add_cmake_defines(
    {
        'CMAKE_MSVC_RUNTIME_LIBRARY': 'MultiThreaded',
        'CMAKE_POLICY_DEFAULT_CMP0091': 'NEW'
    }
)
sub_proj = cmake.subproject('datetime-fortran', options: opt_var)
datetimefortran_dep = sub_proj.dependency('datetime')

tomlf_dep = dependency(
    'toml-f',
    version: '>=0.2.0',
    fallback: ['toml-f', 'tomlf_dep'],
    default_options: ['default_library=static'],
)

subdir('src')
subdir('pyavengers')
subdir('tests')

e = executable('avengers', 'src/main.f90',
    link_with: libavengers_static,
    dependencies : [tomlf_dep, datetimefortran_dep],
)

test(
    'SelleMorvillers', e,
    args : ['selle_morvillers.toml'],
    workdir : meson.project_source_root() + '/tests/data/selle_morvillers'
)