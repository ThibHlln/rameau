import pygardenia.core as pg
from base import BaseTestCase

class TestThornthwaite(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.obj = pg.ThornthwaiteReservoir
        self.keys = {
            "capacity":self.param
        }