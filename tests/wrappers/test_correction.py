import pygardenia as pg
from base import BaseTestCase


class TestCorrection(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.obj = pg.Correction
        self.keys = {
            "rainfall":self.param,
            "area":self.param,
            "pet":self.param
        }

    def test_assign_parameter(self):
        foo = pg.Correction()
        foo.rainfall = self.param
        self.assertEqual(foo.rainfall, self.param)
    