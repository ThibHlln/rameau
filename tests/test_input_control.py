import numpy as np
import pandas as pd
from base import BaseClass
import pygardenia as pg

class TestInputControl(BaseClass):
    def test_input_control_input(self):
        rainfall = pg.Input(self.data_rainfall, self.dates)
        pet = pg.Input(self.data_pet, self.dates)
        foo = pg.InputControl( rainfall=rainfall, pet=pet)
        np.testing.assert_array_almost_equal(foo.rainfall.data, self.data_rainfall)
        np.testing.assert_array_almost_equal(foo.pet.data, self.data_pet)
        pd.testing.assert_index_equal(foo.rainfall.dates, self.dates)

    def test_input_control_input_with_dates(self):
        rainfall = pg.Input(self.data_rainfall)
        pet = pg.Input(self.data_pet)
        foo = pg.InputControl( rainfall=rainfall, pet=pet, dates=self.dates)
        pd.testing.assert_index_equal(foo.rainfall.dates, self.dates)

    def test_input_control_ndarray(self):
        foo = pg.InputControl( rainfall=self.data_rainfall, pet=self.data_pet)
        np.testing.assert_array_almost_equal(foo.rainfall.data, self.data_rainfall)
        pd.testing.assert_index_equal(foo.rainfall.dates, self.default_dates)
        np.testing.assert_array_almost_equal(foo.pet.data, self.data_pet)

    def test_input_control_ndarray_dates(self):
        foo = pg.InputControl(
            rainfall=self.data_rainfall,
            pet=self.data_pet,
            dates=self.dates
        )
        np.testing.assert_array_almost_equal(foo.rainfall.data, self.data_rainfall)
        pd.testing.assert_index_equal(foo.rainfall.dates, self.dates)
        np.testing.assert_array_almost_equal(foo.pet.data, self.data_pet)

    def test_input_control_dataframe(self):
        rainfall = pd.DataFrame(self.data_rainfall)
        foo = pg.InputControl( rainfall=rainfall, pet=self.data_pet,)
        np.testing.assert_array_almost_equal(foo.rainfall.data, self.data_rainfall)
        pd.testing.assert_index_equal(foo.rainfall.dates, self.default_dates)
        np.testing.assert_array_almost_equal(foo.pet.data, self.data_pet)

    def test_input_control_dataframe_with_dates(self):
        rainfall = pd.DataFrame(self.data_rainfall, index=self.dates)
        pet = pd.DataFrame(self.data_pet, index=self.dates)
        foo = pg.InputControl(rainfall=rainfall, pet=pet)
        np.testing.assert_array_almost_equal(foo.rainfall.data, self.data_rainfall)
        pd.testing.assert_index_equal(foo.rainfall.dates, self.dates)
        np.testing.assert_array_almost_equal(foo.pet.data, self.data_pet)

    def test_input_control_with_all_fields(self):
        foo = pg.InputControl(
            rainfall=self.data_rainfall,
            pet=self.data_pet,
            snow=self.data_snow,
            temperature=self.data_temperature,
            riverobs=self.data_riverobs,
            riverpumping=self.data_riverpumping,
            groundwaterobs=self.data_groundwaterobs,
            groundwaterpumping=self.data_groundwaterpumping,
            dates=self.dates
        )
        np.testing.assert_array_almost_equal(foo.riverobs.data, self.data_riverobs)
        pd.testing.assert_index_equal(foo.groundwaterpumping.dates, self.dates)