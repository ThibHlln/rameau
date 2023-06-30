import unittest
import numpy as np
import matplotlib.pyplot as plt
import os
import datetime
import pygardenia


marne_eros_v73c = os.path.join(os.path.dirname(__file__),
    'data/marne_barrage/Eros_Marne.eros')

class TestConvert(unittest.TestCase):
    def setUp(self):
        self.cwd = os.getcwd()
        os.chdir(os.path.dirname(marne_eros_v73c))
    
    def test_convert_eros_v73c(self):
        file_toml = "Eros_Marne.toml"
        file_tree = "Eros_Marne.csv"
        pygardenia.convert_param_eros_v73c(
            marne_eros_v73c, file_toml, file_tree
        )

    def tearDown(self):
        os.chdir(self.cwd)
