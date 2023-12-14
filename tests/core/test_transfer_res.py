import pygardenia.core as pg
from base import BaseTestCase

class TestTransfer(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.obj = pg.TransferReservoir
        of = pg.Overflow(threshold=self.param)
        self.keys = {
            "runsee":self.param,
            "halflife":self.param,
            "overflow":of
        }