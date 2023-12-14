from base import BaseTestCase
import pygardenia.core as pg

class TestDegreeday(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.obj = pg.Degreeday
        self.keys = {
            "coefficient":self.param,
            "temperature":self.param,
        }