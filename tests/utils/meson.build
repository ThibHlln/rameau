
python_sources = [
  'test_eros_reader.py',
  'test_gardenia_parser.py',
  'data/eros_marne_v73a.eros',
  'data/eros_marne_v73.arbros',
  'data/eros_marne_v73c.ros',
  'data/eros_marne_v73e.ros',
  'data/gardenia_buclay_v881.gar',
  'data/gardenia_buclay_v881.rga',
  'data/gardenia_buclay_v881.toml',
  'data/gardenia_chateauneuf_v881.gar',
  'data/gardenia_chateauneuf_v881.rga',
  'data/gardenia_chateauneuf_v881.toml',
  'data/gardenia_savigne_v881.gar',
  'data/gardenia_savigne_v881.rga',
  'data/gardenia_savigne_v881.toml',
  'data/data/fake_rainfall.prn',
  'data/data/fake_pet.prn',
  'data/data/fake_riverflow.prn',
  'data/data/fake_groundwaterobs.prn',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/tests/utils',
  install_tag: 'test',
  preserve_path: true
)

#install_data(
#  [
#    './data/eros_marne_v73a.eros',
#    './data/eros_marne_v73.arbros',
#    './data/eros_marne_v73c.ros',
#    './data/eros_marne_v73e.ros',
#  ],
#  install_dir : py.get_install_dir() + 'pygardenia/tests/utils/data',
#  install_tag: 'test'
#)
