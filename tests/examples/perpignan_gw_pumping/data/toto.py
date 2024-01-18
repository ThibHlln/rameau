import sys
sys.path.append('/home/vergnes/gardenia9/build-install/usr/lib/python3/dist-packages')

import pygardenia.core as pg


model = pg.Model.from_toml("perpignan.toml")
sim = model.run_optimization()