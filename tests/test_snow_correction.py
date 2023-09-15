import unittest
import pygardenia as pg

class TestSnowCorrection(unittest.TestCase):
    def test_constructor(self):
        temp = pg.Parameter(value=5, upper=10)
        rain = pg.Parameter(value=4, lower=10)
        pet = pg.Parameter(value=3, opti=False)
        foo = pg.SnowCorrection(
            rainfall=rain,
            temperature=temp,
            pet=pet
        )
        self.assertEqual(foo.temperature.value, 5)
        self.assertEqual(foo.rainfall.lower, 10)
        self.assertEqual(foo.pet.opti, False)
