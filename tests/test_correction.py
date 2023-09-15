import unittest
import pygardenia as pg

class TestCorrection(unittest.TestCase):
    def test_constructor(self):
        area = pg.Parameter(value=5, upper=10)
        rain = pg.Parameter(value=4, lower=10)
        pet = pg.Parameter(value=3, opti=False)
        foo = pg.Correction(
            rainfall=rain,
            area=area,
            pet=pet
        )
        self.assertEqual(foo.area.value, 5)
        self.assertEqual(foo.rainfall.lower, 10)
        self.assertEqual(foo.pet.opti, False)

    def test_assign_parameter(self):
        rain = pg.Parameter(value=4, lower=10)
        foo = pg.Correction(
            rainfall=rain,
        )
        rain = pg.Parameter(value=2, lower=10)
        foo.rainfall = rain
        self.assertEqual(foo.rainfall.value, 2)