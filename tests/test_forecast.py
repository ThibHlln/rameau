import unittest
import datetime
import pygardenia as pg

class TestForecast(unittest.TestCase):
    def test_constructor(self):
        foo = pg.Forecast(
            emission_date=datetime.datetime(1992, 2, 3),
            scope=datetime.timedelta(30)
        )
        self.assertEqual(foo.emission_date.year, 1992)
        self.assertEqual(foo.scope.days, 30)
    