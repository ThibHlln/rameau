import unittest
import pygardenia as pg

class TestDegreeday(unittest.TestCase):
    def test_constructor(self):
        coef = pg.Parameter(value=5, upper=10)
        temp = pg.Parameter(value=4, lower=10)
        foo = pg.Degreeday(
            temperature=temp,
            coefficient=coef,
        )
        self.assertEqual(foo.coefficient.value, 5)
        self.assertEqual(foo.temperature.lower, 10)
