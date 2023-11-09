import pygardenia as pg
import numpy as np
import unittest
import os
import datetime

class TestSelleMorvillers(unittest.TestCase):
    def setUp(self):
        rep = os.path.join(os.path.dirname(__file__),
            'examples/selle_morvillers')
        os.chdir(rep)
        self.model = pg.Model.from_toml("selle_morvillers.toml")

    def test_optimization(self):
        sim = self.model.run_optimization()
        self.assertGreater(sim.output_control.crit_opti_riv[0].nse, 0.8)
        self.assertGreater(sim.output_control.crit_opti_gw[0].nse, 0.9)

    def test_simulation(self):
        sim = self.model.run_simulation()
        self.assertGreater(sim.output_control.crit_riv[0].nse, 0.5)
    
    def test_forecast(self):
        import matplotlib.pyplot as plt
        bas = self.model.tree.basins[0]
        bas.forecast_parameters.river = pg.ForecastCorrection(halflife=2)
        sim = self.model.run_forecast(
            scope=datetime.timedelta(days=90),
            norain=True,
            quantiles_output=True,
            correction='halflife'
        )
        self.assertEqual(len(sim.forecast_output_control.riverflow), 6)
    
    def tearDown(self):
        os.chdir(os.path.dirname(__file__))