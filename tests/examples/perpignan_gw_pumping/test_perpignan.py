import pygardenia.core as pg
import unittest
import os
import pylab as plt

class TestOptimizationPerpignan(unittest.TestCase):
    def setUp(self):
        rep = os.path.join(os.path.dirname(__file__),
            'data')
        os.chdir(rep)
        self.model = pg.Model.from_toml("perpignan.toml")
        self.sim = self.model.run_optimization()

    def test_opti_scores_watertable(self):
        scores = self.sim.get_opti_metrics("watertable", header_type='id')
        self.assertGreater(scores.loc["nse", 1], 0.92)
    
    def tearDown(self):
        os.chdir(os.path.dirname(__file__))
