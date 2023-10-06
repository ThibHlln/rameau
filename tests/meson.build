subdir('wrappers')
subdir('helpers')

python_sources = [
  'test_multiprocessing.py'
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/tests',
  install_tag: 'test'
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
  install_dir : py.get_install_dir() + 'pygardenia/tests/data/selle_morvillers',
  install_tag: 'test'
)

# Marne barrage
#install_data(
#  [
#    './data/marne_barrage/Debits_Marne_2022.txt',
#    './data/marne_barrage/ETP_Marne_2022.txt',
#    './data/marne_barrage/Pluie_Marne_2022.txt',
#    './data/marne_barrage/Piezos_Marne_2022.txt',
#    './data/marne_barrage/Eros_Marne.csv',
#    './data/marne_barrage/Eros_Marne.toml',
#  ],
#  install_dir : py.get_install_dir() + 'pygardenia/tests/data/marne_barrage',
#  install_tag: 'test'
#)