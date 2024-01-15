subdir('forecast')
subdir('pumping')
subdir('snow')
subdir('groundwater')
subdir('settings')
subdir('inputs')
subdir('states')

python_sources = [
  'test_watershed.py',
  'test_correction.py',
  'test_files.py',
  'test_meteo.py',
  'test_model.py',
  'test_overflow.py',
  'test_parameter.py',
  'test_progressive_reservoir.py',
  'test_river.py',
  'test_thornthwaite_reservoir.py',
  'test_transfer_reservoir.py',
  'test_tree.py',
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
