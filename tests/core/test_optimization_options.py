import datetime
import pygardenia.core as pg
from base import BaseTestCase

class TestOptimizationOptions(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.obj = pg.OptimizationOptions
        self.keys = {
            "maxit":25,
            "starting_date":datetime.datetime(1992, 2, 3),
            "ending_date":datetime.datetime(1993, 3, 2),
            "method":"strahler",
            "transformation":"square root",
            "objective_function":"kge",
            "selected_basins":[1, 2]
        }
    
    def test_bad_options(self):
        keys = ["method", "transformation", "objective_function"]
        for key in keys:
            with self.subTest(key):
                with self.assertRaises(ValueError):
                    foo = pg.OptimizationOptions(**{key:'foo'})

