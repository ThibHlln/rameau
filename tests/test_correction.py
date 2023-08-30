import unittest
import pygardenia as pg

class TestCorrection(unittest.TestCase):
    def test_constructor(self):
        area = pg.Parameter(value=5, max=10)
        rain = pg.Parameter(value=4, min=10)
        pet = pg.Parameter(value=3, opti=0)
        foo = pg.Correction(
            rainfall=rain,
            area=area,
            pet=pet
        )
        self.assertEqual(foo.area.value, 5)
        self.assertEqual(foo.rainfall.min, 10)
        self.assertEqual(foo.pet.opti, 0)
