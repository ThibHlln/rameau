from base import BaseTestCase
import pygardenia.core as pg

class TestFiles(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.obj = pg.Files
        self.keys = {
            "rainfall":'foo',
            "temperature":'foo',
            "snow":'foo',
            "pet":'foo',
            "tree":'foo',
            "riverobs":'foo',
            "riverpumping":'foo',
            "groundwaterobs":'foo',
            "groundwaterpumping":'foo',
            "states":'foo',
        }