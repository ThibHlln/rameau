import unittest
import pygardenia as pg
import numpy as np

class TestMeteo(unittest.TestCase):
    def test_constructor(self):
        foo = pg.Meteo(
            zones=[1, 2, 3],
            weights=[1.1, 2.2, 3],
        )
        np.testing.assert_equal(foo.zones, [1, 2, 3])
        np.testing.assert_almost_equal(foo.weights, [1.1, 2.2, 3.])

    def test_empty(self):
        foo = pg.Meteo(
            zones=[],
        )
        np.testing.assert_equal(foo.zones, [])

    def test_no_init(self):
        foo = pg.Meteo()
        np.testing.assert_equal(foo.zones, [])
