import datetime
import pygardenia.core as pg
from base import BaseTestCase
import numpy as np

class TestForecastOptions(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.keys = {
            "emission_date":datetime.datetime(1992, 2, 3),
            "scope":datetime.timedelta(30),
            "year_members":np.array([1992, 1993, 1994]),
            "correction":'halflife',
            "pumping_date":datetime.datetime(1992, 2, 3),
            "quantiles_output":True,
            "quantiles":[10, 50, 90],
            "norain":True
        }
        self.obj = pg.ForecastOptions
    