import pygardenia.core as pg
from base import BaseTestCase

class TestOverflow(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.obj = pg.Overflow
        self.keys = {
            "threshold": self.param,
            "halflife": self.param,
            "loss": "loss"
        }
    
    def test_default_loss(self):
        foo = pg.Overflow()
        self.assertEqual(foo.loss, "no")