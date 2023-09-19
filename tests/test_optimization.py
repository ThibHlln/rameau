import datetime
import pygardenia as pg
from base import BaseTestCase

class TestOptimization(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.obj = pg.Optimization
        self.keys = {
            "maxit":25,
            "cycles":30,
            "starting_date":datetime.datetime(1992, 2, 3),
            "ending_date":datetime.datetime(1993, 3, 2),
            "method":"strahler",
            "transformation":"square root",
            "objective_function":"kge",
        }
    
    def test_nodate(self):
        foo = pg.Optimization()
        with self.assertWarns(RuntimeWarning):
            foo.starting_date
    
    def test_bad_options(self):
        keys = ["method", "transformation", "objective_function"]
        for key in keys:
            with self.subTest(key):
                with self.assertRaises(ValueError):
                    foo = pg.Optimization(**{key:'foo'})

