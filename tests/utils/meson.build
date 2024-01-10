
python_sources = [
  'test_eros_reader.py'
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/tests',
  install_tag: 'test'
)

install_data(
  [
    './data/eros_marne_v73a.eros',
    './data/eros_marne_v73.arbros',
    './data/eros_marne_v73c.ros',
    './data/eros_marne_v73e.ros',
  ],
  install_dir : py.get_install_dir() + 'pygardenia/tests/helpers/data/',
  install_tag: 'test'
)
