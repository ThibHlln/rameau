import numpy as np
import pandas as pd
import unittest

class BaseClass(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.nbasin = 2
        cls.data_rainfall = np.array([[1, 4], [2, 5], [3, 6]])
        cls.data_pet = np.array([[0.2, 4], [2, 5], [3, 6]])
        cls.data_snow = np.array([[0.2, 0.4], [2, 5], [3, 6]])
        cls.data_temperature = np.array([[0.2, 0.4], [0.1, 5], [3, 6]])
        cls.data_riverobs = np.array([[0.2, 0.4], [0.1, 5], [3, 3]])
        cls.data_riverpumping = np.array([[0.2, 0.4], [0.1, 5], [2, 3]])
        cls.data_groundwaterobs = np.array([[0.2, 0.4], [0.1, 5], [3, 3]])
        cls.data_groundwaterpumping = np.array([[0.2, 0.4], [0.1, 5], [2, 3]])
        cls.dates = pd.date_range("2000-8-1", "2000-8-3", freq='D')
        cls.default_dates = pd.date_range("1900-1-1", "1900-1-3", freq='D')
