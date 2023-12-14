import unittest
import pygardenia.core as pg
import numpy as np
from base import BaseTestCase

class TestMeteo(BaseTestCase.BaseInput):
    def setUp(self):
        self.obj = pg.Meteo
        self.keys = dict(
            zones=[1, 2, 3],
            weights=np.array([1.1, 2.2, 3]).astype(np.float32),
        )
    #def test_constructor(self):
    #    foo = pg.Meteo(
    #        zones=[1, 2, 3],
    #        weights=[1.1, 2.2, 3],
    #    )
    #    np.testing.assert_equal(foo.zones, [1, 2, 3])
    #    np.testing.assert_almost_equal(foo.weights, [1.1, 2.2, 3.])
