import pygardenia as pg
from base import BaseTestCase


class TestCorrection(BaseTestCase.BaseInput):
    def setUp(self):
        self.obj = pg.Correction
        self.keys = {
            #"rainfall":pg.Parameter(value=2),
            "area":pg.Parameter(value=2),
            #"pet":pg.Parameter(value=2),
        }

    def test_assign_parameter(self):
        foo = pg.Correction()
        foo.rainfall = self.param
        self.assertEqual(foo.rainfall, self.param)
    