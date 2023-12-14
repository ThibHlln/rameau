import pygardenia.core as pg
import datetime
from base import BaseTestCase

class TestSpinupOptions(BaseTestCase.BaseInput):
    def setUp(self):
        self.keys = {
            "starting_date":datetime.datetime(2000, 1, 1),
            "ending_date":datetime.datetime(2000, 1, 1),
            "cycles":2
        }
        self.obj = pg.SpinupOptions