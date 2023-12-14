from base import BaseTestCase
import pygardenia.core as pg
import numpy as np

class TestStates(BaseTestCase.BaseParamClass):
    def setUp(self):
        self.obj = pg.States
        self.keys = {
            "h_thornthwaite":0.2,
            "h_progressive":4,
            "h_transfer":3.2,
            "h_snow":3.1,
            "r_snow":3.1,
            "h_groundwater":np.array([0.1, 0.2]).astype(np.float32),
        }