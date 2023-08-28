import unittest
import pygardenia as pg

class TestParameter(unittest.TestCase):
    def test_parameter_constructor(self):
        foo = pg.Parameter(value=5, min=0, max=10, opti=1, sameas=1)
        self.assertEqual(foo.value, 5.)
        self.assertEqual(foo.min, 0)
        self.assertEqual(foo.max, 10.)
        self.assertEqual(foo.opti, 1)
        self.assertEqual(foo.sameas, 1)
    
    def test_parameter_setter(self):
        foo = pg.Parameter(value=5, min=0, max=10, opti=1, sameas=1)
        foo.value = 2
        self.assertEqual(foo.value, 2)