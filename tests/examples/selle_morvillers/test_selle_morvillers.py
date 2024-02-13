import pygardenia.core as pg
import pandas as pd
import unittest
import os
import datetime

class TestOptimizationSelleMorvillers(unittest.TestCase):
    def setUp(self):
        rep = os.path.join(os.path.dirname(__file__),
            'data')
        os.chdir(rep)

    def test_opti_scores_watertable(self):
        model = pg.Model.from_toml("selle_morvillers.toml")
        sim = model.run_optimization()
        scores = sim.get_opti_metrics(variable='watertable')
        self.assertGreater(scores.loc['nse', "Selle à Plachy"], 0.9)

    def test_opti_scores_riverflow(self):
        model = pg.Model.from_toml("selle_morvillers.toml")
        sim = model.run_optimization()
        scores = sim.get_opti_metrics()
        self.assertGreater(scores.loc['nse', "Selle à Plachy"], 0.8)

    def test_storage_bounds(self):
        model = pg.Model.from_toml("selle_morvillers.toml")
        model.tree.watersheds[0].groundwater.storage.regression = False
        sim = model.run_optimization()
        scores = sim.get_opti_metrics("watertable")
        self.assertGreater(scores.loc['nse', "Selle à Plachy"], 0.9)
    
    def tearDown(self):
        os.chdir(os.path.dirname(__file__))

class TestSimulationSelleMorvillers(unittest.TestCase):
    def setUp(self):
        rep = os.path.join(os.path.dirname(__file__),
            'data')
        os.chdir(rep)
        self.model = pg.Model.from_toml("selle_morvillers.toml")
        self.sim = self.model.run_simulation()

    def test_scores_riverflow(self):
        scores = self.sim.get_metrics(header_type="id")
        self.assertGreater(scores.loc['nse', 1], 0.5)

    def test_scores_watertable(self):
        scores = self.sim.get_metrics("watertable", header_type="id")
        self.assertLess(scores.loc['nse', 1], -0.3)
    
    def test_output_riverflow(self):
        data = self.sim.get_output("riverflow")
        self.assertIsInstance(data, pd.DataFrame)

    def test_output_watertable(self):
        data = self.sim.get_output('watertable')
        self.assertIsInstance(data, pd.DataFrame)
    
    def tearDown(self):
        os.chdir(os.path.dirname(__file__))

class TestForecastSelleMorvillers(unittest.TestCase):
    def setUp(self):
        rep = os.path.join(os.path.dirname(__file__),
            'data')
        os.chdir(rep)
        self.model = pg.Model.from_toml("selle_morvillers.toml")
        bas = self.model.tree.watersheds[0]
        bas.forecast_correction.river = pg.forecast.ForecastParameter(halflife=2)
        self.sim = self.model.run_forecast(
            scope=datetime.timedelta(days=90),
            norain=True,
            quantiles_output=True,
            correction='halflife'
        )

    def test_get_forecast_output_watertable(self):
        data = self.sim.get_forecast_output(variable='watertable')
        self.assertEqual(len(data.columns), 6)
        self.assertGreater(data.iloc[0, 0], 194)

    def test_get_output_watertable(self):
        data = self.sim.get_output(variable='watertable')
        self.assertEqual(data.mean().values, 178.249313)

    def test_get_forecast_output_riverflow(self):
        data = self.sim.get_forecast_output()
        self.assertEqual(len(data.columns), 6)
        self.assertGreater(data.iloc[0, 0], 0.4)
    
    def tearDown(self):
        os.chdir(os.path.dirname(__file__))

class TestForecastKalmanSelleMorvillers(unittest.TestCase):
    def setUp(self):
        rep = os.path.join(os.path.dirname(__file__),
            'data')
        os.chdir(rep)
        self.model = pg.Model.from_toml("selle_morvillers.toml")
        bas = self.model.tree.watersheds[0]
        bas.forecast_correction.river = pg.forecast.ForecastParameter(kalman_date=datetime.datetime(2002, 9, 1))

    def test_kalman_simulation(self):
        sim = self.model.run_forecast(
            scope=datetime.timedelta(days=90),
            emission_date=datetime.datetime(2003, 1, 1),
            norain=True,
            quantiles_output=True,
            correction='ekf'
        )
    
    def tearDown(self):
        os.chdir(os.path.dirname(__file__))
