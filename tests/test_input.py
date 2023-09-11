import numpy as np
import pandas as pd
from base import BaseClass
import pygardenia as pg

class TestInput(BaseClass):
    def test_constructor(self):
        foo = pg.Input(self.data_rainfall)
        np.testing.assert_array_equal(foo.data, self.data_rainfall)
        np.testing.assert_array_equal(foo.dates, self.default_dates)

    def test_property_dates(self):
        foo = pg.Input(self.data_rainfall, self.dates)
        pd.testing.assert_index_equal(foo.dates, self.dates)
    
    def test_empty(self):
        foo = pg.Input(np.array([[]]))
        np.testing.assert_array_equal(foo.data, [[]])
        self.assertEqual(foo.nbasin, 0)
        self.assertEqual(foo.ntimestep, 1)

    def test_input_nan(self):
        foo = pg.Input(np.array([[np.nan, 2]]))
        np.testing.assert_array_equal(foo.data, [[np.nan, 2]])
    
    def test_input_noargs(self):
        foo = pg.Input()
        np.testing.assert_array_equal(foo.data, [[]])
        self.assertEqual(foo.nbasin, 0)
        self.assertEqual(foo.ntimestep, 1)
    