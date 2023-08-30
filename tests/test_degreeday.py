import unittest
import pygardenia as pg

class TestDegreeday(unittest.TestCase):
    def test_constructor(self):
        coef = pg.Parameter(value=5, max=10)
        temp = pg.Parameter(value=4, min=10)
        foo = pg.Degreeday(
            temperature=temp,
            coefficient=coef,
        )
        self.assertEqual(foo.coefficient.value, 5)
        self.assertEqual(foo.temperature.min, 10)
