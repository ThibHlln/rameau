import unittest
import pygardenia as pg

class TestStorage(unittest.TestCase):
    def test_constructor(self):
        c = pg.Parameter(value=5, upper=10)
        foo = pg.Storage(
            coefficient=c,
            regression=False
        )
        self.assertEqual(foo.coefficient.value, 5)
        self.assertEqual(foo.regression, False)

    def test_regression(self):
        foo = pg.Storage(
            regression=True
        )
        self.assertEqual(foo.regression, True)