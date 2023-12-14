import pygardenia.core as pg
from base import BaseTestCase

class TestPumpingReservoir(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.keys = {
            "coefficient":self.param,
            "halflife_rise":self.param,
        }
        self.obj = pg.PumpingReservoir