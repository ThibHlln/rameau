import numpy as np
from base import BaseTestCase
import pygardenia.core as pg

class TestInput(BaseTestCase.BaseInput):
    def setUp(self):
        self.obj = pg.Input
        self.keys = {
            'data': np.array([[1, 4], [2, 5.2], [3, 6]]).astype(np.float32),
            'dates': self.dates
        }

    def test_input_nan(self):
        foo = pg.Input(np.array([[np.nan, 2]]))
        np.testing.assert_array_equal(foo.data, [[np.nan, 2]])