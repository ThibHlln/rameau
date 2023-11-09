
python_sources = [
  'test_selle_morvillers.py'
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/tests',
  install_tag: 'test'
)

install_data(
  [
    './data/debit_selle_plachy_1985_2003.prn',
    './data/etp_moy_9_stat_selle_1985_2003.prn',
    './data/niv_morvillers_00608X0028_1985_2003.prn',
    './data/pluv_moy_9_stat_selle_1985_2003.prn',
    './data/selle_morvillers.csv',
    './data/selle_morvillers.toml'
  ],
  install_dir : py.get_install_dir() + 'pygardenia/tests/examples/selle_morvillers',
  install_tag: 'test'
)
