subdir('forecast')
subdir('groundwater')
subdir('inputs')
subdir('pumping')
subdir('snow')
subdir('settings')
subdir('states')

python_sources = [
  '__init__.py',
  '_abstract_wrapper.py',
  '_descriptor.py',
  '_main.py',
  '_utils.py',
  'watershed.py',
  'correction.py',
  'files.py',
  'influence.py',
  'meteo.py',
  'model.py',
  'overflow.py',
  'parameter.py',
  'progressive_reservoir.py',
  'river.py',
  'simulation.py',
  'thornthwaite_reservoir.py',
  'transfer_reservoir.py',
  'tree.py',
]

py.install_sources(
  python_sources,
  subdir: 'rameau/core'
)