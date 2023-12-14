from base import BaseTestCase
import pygardenia.core as pg

class TestStatesControl(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.obj = pg.StatesControl
        self.keys = {
            "states":[pg.States(), pg.States(h_transfer=0.2)]
        }