import pygardenia.core as pg
from base import BaseTestCase

class TestGroundwaterReservoir(BaseTestCase.BaseParamClass):
    def setUp(self):
        of = pg.Overflow(threshold=self.param)
        self.keys = {
            "exchanges":self.param,
            "halflife_baseflow":self.param,
            "halflife_drainage":self.param,
            "overflow": of
        }
        self.obj = pg.GroundwaterReservoir
