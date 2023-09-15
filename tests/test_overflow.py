import unittest
import pygardenia as pg

class TestOverflow(unittest.TestCase):
    def test_constructor(self):
        thres = pg.Parameter(value=5, upper=10)
        hlife = pg.Parameter(value=4, lower=10)
        foo = pg.Overflow(
            threshold=thres,
            halflife=hlife,
            loss="loss"
        )
        self.assertEqual(foo.threshold.value, 5)
        self.assertEqual(foo.halflife.lower, 10)
        self.assertEqual(foo.loss, "loss")
