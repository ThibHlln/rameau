from base import BaseTestCase
import pygardenia.core as pg

class TestSnowReservoir(BaseTestCase.BaseParamClass):
    def setUp(self):
        dd = pg.Degreeday(
            coefficient=self.param,
            temperature=self.param
        )
        cor = pg.SnowCorrection(
            rainfall=self.param
        )
        self.keys = {
            "retention":self.param,
            "melting":self.param,
            "degreeday":dd,
            "correction":cor
        }
        self.obj = pg.SnowReservoir