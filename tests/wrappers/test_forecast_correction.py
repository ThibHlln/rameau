from base import BaseTestCase
import pygardenia as pg

class TestForecastCorrection(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.obj = pg.ForecastCorrection
        self.keys = {
            "halflife":2.2,
        }