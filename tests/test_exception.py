import unittest
import os

import pyavengers

TOML_FILENAME = os.path.join(os.path.dirname(__file__), 'data/selle_morvillers/selle_morvillers.toml')

class TestException(unittest.TestCase):
    def test_read(self):
        model = pyavengers.core.Model()
        with self.assertRaises(RuntimeError):
            model.read('')

    def test_read_value_error(self):
        model = pyavengers.core.Model()
        with self.assertRaises(ValueError):
            model.read([])

    def test_two_read(self):
        model = pyavengers.core.Model()
        with self.assertRaises(RuntimeError):
            model.read(TOML_FILENAME)
            model.read(TOML_FILENAME)

    def test_optimize(self):
        model = pyavengers.core.Model()
        with self.assertRaises(RuntimeError):
            model.optimize_model()