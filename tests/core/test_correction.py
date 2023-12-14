import unittest
from unittest.mock import patch
import pygardenia.core as pg

class TestCorrectionParameters(unittest.TestCase):
    @patch("pygardenia.core.Parameter")
    def test_rainfall(self, mock_parameter):
        mock_parameter.return_value.value.return_value = 0.3
        foo = pg.CorrectionParameters(rainfall=dict(value=0.3))
        self.assertEqual(foo.rainfall.value, 0.3)

    #def test_assign_parameter(self, mock_parameter):
    #    foo = pg.CorrectionParameters()
    #    param = pg.Parameter(value=2)
    #    foo.rainfall
    #    self.assertEqual(foo.rainfall, param)
    