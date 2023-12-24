subdir('forecast')
subdir('groundwater')
subdir('pumping')
subdir('snow')

python_sources = [
  '__init__.py',
  '_utils.py',
  '_abstract_wrapper.py',
  'correction.py',
  'files.py',
  'overflow.py',
  'parameter.py',
  'progressive_reservoir.py',
  'thornthwaite_reservoir.py',
  'transfer_reservoir.py',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/core'
)