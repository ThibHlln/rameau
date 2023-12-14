import pygardenia.core as pg
from base import BaseTestCase

class TestProgressive(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.keys = {
            "capacity":self.param,
            "pet_decrease":True
        }
        self.obj = pg.ProgressiveReservoir