subdir('forecast')
subdir('pumping')
subdir('snow')
subdir('groundwater')

python_sources = [
  'base.py',
  #'test_basin.py',
  'test_correction.py',
  'test_files.py',
  #'test_forecast_options.py',
  #'test_forecast_parameters.py',
  #'test_groundwater.py',
  #'test_input.py',
  #'test_input_control.py',
  #'test_input_format.py',
  #'test_meteo.py',
  #'test_model.py',
  #'test_optimization_options.py',
  #'test_output.py',
  'test_overflow.py',
  'test_parameter.py',
  'test_progressive_reservoir.py',
  #'test_river.py',
  #'test_simulation_options.py',
  #'test_spinup_options.py',
  #'test_states.py',
  #'test_states_control.py',
  'test_thornthwaite_reservoir.py',
  'test_transfer_reservoir.py',
  #'test_tree.py',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/tests',
  install_tag: 'test'
)

#install_data(
#  [
#    './data/data_test_dump_to_toml.toml',
#  ],
#  install_dir : py.get_install_dir() + 'pygardenia/tests/wrappers/data/',
#  install_tag: 'test'
#)
