import pygardenia.core as pg
from base import BaseTestCase

class TestStorage(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.keys = {
            "coefficient":self.param,
            "regression":False
        }
        self.obj = pg.Storage