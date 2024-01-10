import datetime
import unittest
from pygardenia.core.settings import ForecastSettings
import numpy as np

class TestForecastSettings(unittest.TestCase):
    def setUp(self):
        self.refs = {
            "emission_date":datetime.datetime(1992, 2, 3),
            "scope":datetime.timedelta(30),
            "year_members":[1992, 1993, 1994],
            "correction":'halflife',
            "pumping_date":datetime.datetime(1992, 2, 3),
            "quantiles_output":True,
            "quantiles":[10, 50, 90],
            "norain":True
        }

    def test_properties_instances(self):
        instances = {
            "emission_date":datetime.datetime,
            "scope":datetime.timedelta,
            "year_members":list,
            "correction":str,
            "pumping_date":datetime.datetime,
            "quantiles_output":bool,
            "quantiles":list,
            "norain":bool
        }
        for key in ForecastSettings._computed_attributes:
            with self.subTest(key):
                foo = ForecastSettings(**{key:self.refs[key]})
                self.assertIsInstance(getattr(foo, key), instances[key])
    
    def test_properties_values(self):
        foo = ForecastSettings(
            **{
                key:self.refs[key]
                for key in ForecastSettings._computed_attributes
            }
        )
        for key, value in foo.items():
            self.assertEqual(value, self.refs[key])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in ForecastSettings._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    ForecastSettings(**{key:DummyType()})
    
    def test_empty_list(self):
        foo = ForecastSettings(year_members=[])
        self.assertEqual(foo.year_members, [])
    
    def test_pickle(self):
        import pickle
        foo = ForecastSettings(
            **{
                key:self.refs[key]
                for key in ForecastSettings._computed_attributes
            }
        )
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)
    