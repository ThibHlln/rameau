import unittest
import pygardenia as pg

class TestParameter(unittest.TestCase):
    def test_constructor(self):
        foo = pg.Parameter(value=5, lower=0, upper=10, opti=True, sameas=1)
        self.assertEqual(foo.value, 5.)
        self.assertEqual(foo.lower, 0)
        self.assertEqual(foo.upper, 10.)
        self.assertEqual(foo.opti, True)
        self.assertEqual(foo.sameas, 1)
   
    def test_setter(self):
        foo = pg.Parameter(value=5, lower=0, upper=10, opti=True, sameas=1)
        self.assertEqual(foo.value, 5)
    
    def test_novalues(self):
        foo = pg.Parameter()
        self.assertEqual(foo.value, 0)

    def test_nokw(self):
        foo = pg.Parameter(1, False, 2, 5, 0)
        self.assertEqual(foo.upper, 5)

    def test_toomanyargs(self):
        with self.assertRaises(TypeError):
            foo = pg.Parameter(1, False, 2, 5, 0, 5)

    def test_wrongkeyword(self):
        with self.assertRaises(TypeError):
            foo = pg.Parameter(truc=4)
