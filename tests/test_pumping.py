import unittest
import pygardenia as pg

class TestPumping(unittest.TestCase):
    def test_constructor(self):
        coef = pg.Parameter(value=5, upper=10)
        hlfrise = pg.Parameter(value=1, upper=9)
        foo = pg.PumpingReservoir(
            coefficient=coef,
            halflife_rise=hlfrise
        )
        foo2 = pg.Pumping(
            river=foo
        )
        self.assertEqual(foo2.river.coefficient.value, 5)
        self.assertEqual(foo2.river.halflife_rise.upper, 9)