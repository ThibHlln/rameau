import pygardenia.core as pg
import datetime
from base import BaseTestCase

class TestSimulationOptions(BaseTestCase.BaseInput):
    def setUp(self):
        self.keys = {
            "name": "foo",
            "starting_date":datetime.datetime(2000, 1, 1),
            "spinup_options":pg.SpinupOptions(
                cycles=1,
                ending_date=datetime.datetime(2001, 1, 1)
            )
        }
        self.obj = pg.SimulationOptions