import pygardenia.core as pg
from base import BaseTestCase
import datetime

class TestInputFormat(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.keys = {
            "meteo_files":True,
            "starting_date":datetime.datetime(1902, 3, 5),
            "tstep": datetime.timedelta(days=20)
        }
        self.obj = pg.InputFormat