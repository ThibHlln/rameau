components = {
  'forecast_correction':'forecast_correction.pyx',
  'forecast_parameters':'forecast_parameters.pyx',
}

foreach name, source : components
  py.extension_module(
    name,
    [source],
    include_directories : [inc_np],
    dependencies : [dep_py, libwrapper_dep],
    install : true,
    subdir : 'pygardenia/wrappers/parameters/forecast',
    link_args : link_args
  )
endforeach

python_sources = [
  '__init__.py',
  'forecast_correction.pyi',
  'forecast_parameters.pyi',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/wrappers/parameters/forecast'
)