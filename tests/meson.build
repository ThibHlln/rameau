
python_sources = [
  'test_exception.py',
  'test_selle_morvillers.py'
]

py.install_sources(
  python_sources,
  subdir: 'pyavengers/tests'
)

# Selle et Morvillers
install_data(
  [
    './data/selle_morvillers/debit_selle_plachy_1985_2003.prn',
    './data/selle_morvillers/etp_moy_9_stat_selle_1985_2003.prn',
    './data/selle_morvillers/pluv_moy_9_stat_selle_1985_2003.prn',
    './data/selle_morvillers/niv_morvillers_00608X0028_1985_2003.prn',
    './data/selle_morvillers/selle_et_morvillers.csv',
    './data/selle_morvillers/selle_morvillers.toml',
  ],
  install_dir : py.get_install_dir() + 'pyavengers/tests/data/selle_morvillers'
)