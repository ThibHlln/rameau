import numpy as np
import pandas as pd
from base import BaseTestCase
import pygardenia as pg
import datetime
import tempfile

class TestInputControl(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.obj = pg.InputControl
        data_gw = pg.Input(self.data.data, self.data.dates, nodata=9999)
        self.keys = {
            'rainfall': self.data,
            'pet': self.data,
            'snow': self.data,
            'temperature': self.data,
            'riverobs': self.data,
            'riverpumping': self.data,
            'groundwaterobs': data_gw,
            'groundwaterpumping': self.data,
        }
    
    def test_check_size(self):
        with self.assertRaises(RuntimeError):
            data = pg.Input(data=np.array([[1.2], [2.2], [3]]))
            _ = pg.InputControl(
                rainfall=self.data, pet=data
            )
    
    def test_from_files(self):
        with tempfile.TemporaryDirectory() as tmpdirname:
            fname = tmpdirname + '/foo'
            with open(fname , 'w') as f:
                f.write("Header\n")
                np.savetxt(f, self.data.data)
            foo = pg.InputControl.from_files(
                2, fname, fname,
                input_format=pg.InputFormat(
                    starting_date=datetime.datetime(2000, 1, 1)
                )
            )
            self.assertEqual(self.data, foo.rainfall)

    def test_ndarray_dates(self):
        foo = pg.InputControl(
            rainfall=self.data, pet=self.data, dates=self.dates
        )
        self.assertEqual(foo.rainfall, self.data)
        pd.testing.assert_index_equal(foo.rainfall.dates, self.dates)

    def test_dataframe(self):
        rainfall = pd.DataFrame(self.data.data)
        foo = pg.InputControl(
            rainfall=rainfall, pet=self.data, dates=self.dates
        )
        self.assertEqual(foo.rainfall, self.data)

    def test_dataframe_with_dates(self):
        rainfall = pd.DataFrame(self.data.data, index=self.dates)
        foo = pg.InputControl(
            rainfall=rainfall, pet=self.data, dates=self.dates
        )
        self.assertEqual(foo.rainfall, self.data)
        pd.testing.assert_index_equal(foo.rainfall.dates, self.dates)

    def test_groundwater_nan(self):
        data_ref = np.array([[0.2, 0.4], [9999, 5], [3, 3]])
        data_in = np.array([[0.2, 0.4], [np.nan, 5], [3, 3]])
        foo = pg.InputControl(
            rainfall=self.data, pet=self.data, groundwaterobs=data_in, dates=self.dates
        )
        np.testing.assert_almost_equal(foo.groundwaterobs.data, data_ref)

    def test_river_nan(self):
        data_ref = np.array([[0.2, 0.4], [-2, 5], [3, 3]])
        data_in = np.array([[0.2, 0.4], [np.nan, 5], [3, 3]])
        foo = pg.InputControl(
            rainfall=self.data, pet=self.data, riverobs=data_in, dates=self.dates
        )
        np.testing.assert_almost_equal(foo.riverobs.data, data_ref)
