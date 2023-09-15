import unittest
import pygardenia as pg

class TestThornthwaite(unittest.TestCase):
    def test_constructor(self):
        cap = pg.Parameter(value=5, upper=10)
        foo = pg.ThornthwaiteReservoir(
            capacity=cap,
        )
        self.assertEqual(foo.capacity.value, 5)