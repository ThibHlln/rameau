import unittest

from _helpers import deep_get

from pygardenia.core.snow import (
    SnowReservoir, DegreeDayParameters, SnowCorrectionParameters
)
from pygardenia.core import Parameter

class TestSnowReservoir(unittest.TestCase):
    def setUp(self):
        ref = dict(value=0.3, lower=0.1, upper=0.5, opti=True, sameas=1)
        degree_day = dict(
            temperature=ref, coefficient=ref
        )
        snow_correction = dict(
            temperature=ref,
            pet=ref,
            rainfall=ref
        )
        self.refs = {
            "melting":ref, 
            "retention": ref,
            "degree_day": degree_day,
            "snow_correction":snow_correction
        }

    def test_is_instance(self):
        foo = SnowReservoir()
        self.assertIsInstance(foo, SnowReservoir)

    def test_properties_instances(self):
        instances = {
            "melting":Parameter, 
            "retention": Parameter,
            "degree_day": DegreeDayParameters,
            "snow_correction":SnowCorrectionParameters
        }
        for key in SnowReservoir._computed_attributes:
            with self.subTest(key):
                foo = SnowReservoir(**{key:self.refs[key]})
                self.assertIsInstance(getattr(foo, key), instances[key])
    
    def test_properties_values(self):
        foo = SnowReservoir(
            **{
                key:self.refs[key]
                for key in SnowReservoir._computed_attributes
            }
        )
        for key in SnowReservoir._computed_attributes:
            foo2 = foo[key]
            for value1, value2 in zip(deep_get(self.refs), deep_get(foo2.to_dict())):
                self.assertEqual(value1, value2)
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in SnowReservoir._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    SnowReservoir(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = SnowReservoir(
            **{
                key:self.refs[key]
                for key in SnowReservoir._computed_attributes
            }
        )
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)