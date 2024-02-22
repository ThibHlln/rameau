import unittest
import datetime

from pygardenia.core.forecast import ForecastCorrection, ForecastParameter

class TestForecastCorrection(unittest.TestCase):
    def setUp(self):
        self.ref = ForecastParameter(halflife=1.3)
        self.refs = {
            'da_priority':'watertable',
            'river':self.ref,
            'groundwater':self.ref
        }

    def test_properties_instances(self):
        instances = {
            'da_priority':str,
            'river':ForecastParameter,
            'groundwater':ForecastParameter
        }
        foo = ForecastCorrection(**self.refs)
        for key in ForecastCorrection._computed_attributes:
            with self.subTest(key):
                self.assertIsInstance(getattr(foo, key), instances[key])
    
    def test_properties_values(self):
        foo = ForecastCorrection(**self.refs)
        for key in ForecastCorrection._computed_attributes:
            self.assertEqual(foo[key], self.refs[key])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in ForecastCorrection._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    ForecastCorrection(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = ForecastCorrection(**self.refs)
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)