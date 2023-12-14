import pygardenia.core as pg
from base import BaseTestCase

class TestSnowCorrection(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.keys = {
            "temperature":self.param,
            "rainfall":self.param,
            "pet":self.param
        }
        self.obj = pg.SnowCorrection
