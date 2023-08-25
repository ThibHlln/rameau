project(
    'gardenia',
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
        'CMAKE_POLICY_DEFAULT_CMP0091': 'NEW',
        'CMAKE_POLICY_DEFAULT_CMP0126': 'NEW'
    }
)
opt_var.append_compile_args('fortran', '-fPIC')

sub_proj = cmake.subproject('datetime-fortran', options: opt_var)
datetimefortran_dep = sub_proj.dependency('datetime')

sub_proj = cmake.subproject('stdlib', options: opt_var)
stdlib_dep = sub_proj.dependency('fortran_stdlib')

tomlf_dep = dependency(
    'toml-f',
    version: '>=0.2.0',
    fallback: ['toml-f', 'tomlf_dep'],
    default_options: ['default_library=static'],
)

subdir('src')
subdir('pygardenia')
subdir('tests')

e = executable('gardenia', 'src/main.f90',
    link_with: libgardenia_static,
    dependencies : [tomlf_dep, datetimefortran_dep, stdlib_dep],
)

test(
    'SelleMorvillers', e,
    args : ['selle_morvillers.toml'],
    workdir : meson.project_source_root() + '/tests/data/selle_morvillers'
)

test(
    'MarneBarrage', e,
    args : ['Eros_Marne.toml'],
    workdir : meson.project_source_root() + '/tests/data/marne_barrage',
    timeout : 0
)