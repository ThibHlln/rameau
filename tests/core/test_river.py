import pygardenia.core as pg
from base import BaseTestCase

class TestRiver(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.keys = {
            "weight":2.3,
            "area":self.param,
            "concentration":self.param,
            "propagation":self.param,
            "minimum_riverflow":self.param,
            "obslim":[2, 4],
        }
        self.obj = pg.River
    