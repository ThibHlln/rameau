import unittest
import datetime
import pygardenia as pg
from base import BaseTestCase

class TestForecast(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.keys = {
            "emission_date":datetime.datetime(1992, 2, 3),
            "scope":datetime.timedelta(30)
        }
        self.obj = pg.Forecast
    