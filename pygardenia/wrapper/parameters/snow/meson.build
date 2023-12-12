components = {
  'degree_day':'degree_day.pyx',
  'snow_correction':'snow_correction.pyx',
  'snow_reservoir':'snow_reservoir.pyx',
}

foreach name, source : components
  py.extension_module(
    name,
    [source],
    include_directories : [inc_np],
    dependencies : [dep_py, libwrapper_dep],
    install : true,
    subdir : 'pygardenia/wrappers/parameters/snow',
    link_args : link_args
  )
endforeach

python_sources = [
  '__init__.py',
  'degree_day.pyi',
  'snow_correction.pyi',
  'snow_reservoir.pyi',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/wrappers/parameters/snow'
)