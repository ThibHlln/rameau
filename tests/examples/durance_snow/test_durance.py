import pygardenia.core as pg
import unittest
import os

class TestOptimizationDurance(unittest.TestCase):
    def setUp(self):
        rep = os.path.join(os.path.dirname(__file__),
            'data')
        os.chdir(rep)
        self.model = pg.Model.from_toml("durance.toml")

    def test_opti_scores_riverflow(self):
        sim = self.model.run_optimization()
        scores = sim.get_opti_metrics()
        self.assertGreater(scores.loc['nse_sqrt', "Durance"], 0.76)
    
    def tearDown(self):
        os.chdir(os.path.dirname(__file__))
