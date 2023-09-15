import unittest
import pygardenia as pg

class TestProgressive(unittest.TestCase):
    def test_constructor(self):
        cap = pg.Parameter(value=5, upper=10)
        foo = pg.ProgressiveReservoir(
            capacity=cap, pet_decrease=True
        )
        self.assertEqual(foo.capacity.value, 5)
        self.assertEqual(foo.pet_decrease, True)