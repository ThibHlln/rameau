components = {
  'forecast_output_control':'forecast_output_control.pyx',
}

foreach name, source : components
  py.extension_module(
    name,
    [source],
    include_directories : [inc_np],
    dependencies : [dep_py, libwrapper_dep],
    install : true,
    subdir : 'pygardenia/wrappers/forecast',
    link_args : link_args
  )
endforeach

python_sources = [
  '__init__.py',
  'forecast_output_control.pyi',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/wrappers/forecast'
)