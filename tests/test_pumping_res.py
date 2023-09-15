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
        self.assertEqual(foo.coefficient.value, 5)
        self.assertEqual(foo.halflife_rise.upper, 9)