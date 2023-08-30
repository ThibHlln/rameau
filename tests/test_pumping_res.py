import unittest
import pygardenia as pg

class TestPumping(unittest.TestCase):
    def test_constructor(self):
        coef = pg.Parameter(value=5, max=10)
        hlfrise = pg.Parameter(value=1, max=9)
        foo = pg.PumpingReservoir(
            coefficient=coef,
            halflife_rise=hlfrise
        )
        self.assertEqual(foo.coefficient.value, 5)
        self.assertEqual(foo.halflife_rise.max, 9)