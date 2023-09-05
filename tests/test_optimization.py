import unittest
import datetime
import pygardenia as pg

class TestOptimization(unittest.TestCase):
    def test_constructor(self):
        foo = pg.Optimization(
            maxit=25,
            cycles=30,
            starting_date=datetime.datetime(1992, 2, 3),
            ending_date=datetime.datetime(1993, 3, 2),
            transformation="square root",
        )
        self.assertEqual(foo.starting_date.year, 1992)
        self.assertEqual(foo.ending_date.month, 3)
        self.assertEqual(foo.transformation, "square root")
    
    def test_nodate(self):
        foo = pg.Optimization()
        with self.assertWarns(RuntimeWarning):
            foo.starting_date
