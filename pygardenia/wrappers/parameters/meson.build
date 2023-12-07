subdir('forecast')
subdir('groundwater')
subdir('pumping')
subdir('snow')
subdir('surface')

components = {
  'basin':'basin.pyx',
  'correction':'correction.pyx',
  'files':'files.pyx',
  'forecast_options':'forecast_options.pyx',
  'input_format':'input_format.pyx',
  'meteo':'meteo.pyx',
  'optimization_options':'optimization_options.pyx',
  'overflow':'overflow.pyx',
  #'parameter':'parameter.pyx',
  'river':'river.pyx',
  'simulation_options':'simulation_options.pyx',
  'spinup_options':'spinup_options.pyx',
  'transfer_reservoir':'transfer_reservoir.pyx', 
  'tree':'tree.pyx', 
}

foreach name, source : components
  py.extension_module(
    name,
    [source],
    include_directories : [inc_np],
    dependencies : [dep_py, libwrapper_dep],
    install : true,
    subdir : 'pygardenia/wrappers/parameters',
    link_args : link_args
  )
endforeach

py.extension_module(
    'parameter',
    'parameter.cpp',
    dependencies : [dep_py, libwrapper_dep, nb_dep],
    install : true,
    subdir : 'pygardenia/wrappers/parameters',
)

python_sources = [
  '__init__.py',
  'basin.pyi',
  'correction.pyi',
  'files.pyi',
  'forecast_options.pyi',
  'input_format.pyi',
  'meteo.pyi',
  'optimization_options.pyi',
  'overflow.pyi',
  #'parameter.pyi',
  'river.pyi',
  'simulation_options.pyi',
  'spinup_options.pyi',
  'transfer_reservoir.pyi',
  'tree.pyi',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/wrappers/parameters'
)