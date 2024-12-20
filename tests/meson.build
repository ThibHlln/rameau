subdir('core')
subdir('utils')
subdir('examples')

python_sources = [
    'test_multiprocessing.py'
]

py.install_sources(
    python_sources,
    subdir: 'rameau/tests',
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
#  install_dir : py.get_install_dir() + 'rameau/tests/data/marne_barrage',
#  install_tag: 'test'
#)