from base import BaseTestCase
import pygardenia.core as pg

class TestForecastParameters(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.obj = pg.ForecastParameters
        self.keys = {
            "river":pg.ForecastCorrection(halflife=2.1),
            "groundwater":pg.ForecastCorrection(halflife=1.1),
        }