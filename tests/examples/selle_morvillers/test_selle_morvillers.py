import pygardenia.core as pg
import pandas as pd
import unittest
import os
import datetime

class TestOptimizationSelleMorvillers(unittest.TestCase):
    def setUp(self):
        rep = os.path.join(os.path.dirname(__file__),
            'examples/selle_morvillers')
        os.chdir(rep)
        self.model = pg.Model.from_toml("selle_morvillers.toml")
        self.sim = self.model.run_optimization()

    def test_opti_scores_watertable(self):
        scores = self.sim.get_opti_metrics(variable='watertable')
        self.assertGreater(scores.loc['nse', "Selle à Plachy"], 0.9)

    def test_opti_scores_riverflow(self):
        scores = self.sim.get_opti_metrics()
        self.assertGreater(scores.loc['nse', "Selle à Plachy"], 0.8)
    
    def tearDown(self):
        os.chdir(os.path.dirname(__file__))

class TestSimulationSelleMorvillers(unittest.TestCase):
    def setUp(self):
        rep = os.path.join(os.path.dirname(__file__),
            'examples/selle_morvillers')
        os.chdir(rep)
        self.model = pg.Model.from_toml("selle_morvillers.toml")
        self.sim = self.model.run_simulation()

    def test_scores_riverflow(self):
        scores = self.sim.get_metrics(header_type="id")
        self.assertGreater(scores.loc['nse', 1], 0.5)

    def test_scores_watertable(self):
        scores = self.sim.get_metrics("watertable", header_type="id")
        self.assertGreater(scores.loc['nse', 1], 0.5)
    
    def test_output_riverflow(self):
        data = self.sim.get_outputs("riverflow")
        self.assertIsInstance(data, pd.DataFrame)

    def test_output_watertable(self):
        data = self.sim.get_outputs('watertable')
        self.assertIsInstance(data, pd.DataFrame)
    
    def tearDown(self):
        os.chdir(os.path.dirname(__file__))

class TestForecastSelleMorvillers(unittest.TestCase):
    def setUp(self):
        rep = os.path.join(os.path.dirname(__file__),
            'examples/selle_morvillers')
        os.chdir(rep)
        self.model = pg.Model.from_toml("selle_morvillers.toml")
        bas = self.model.tree.basins[0]
        bas.halflife_correction.river = pg.forecast.HalflifeParameter(halflife=2)
        self.sim = self.model.run_forecast(
            scope=datetime.timedelta(days=90),
            norain=True,
            quantiles_output=True,
            correction='halflife'
        )

    def test_get_forecast_output(self):
        data = self.sim.get_forecast_output(variable='watertable')
        self.assertEqual(len(data.columns), 6)
    
    def tearDown(self):
        os.chdir(os.path.dirname(__file__))
