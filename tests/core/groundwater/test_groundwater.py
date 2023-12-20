import unittest

from _helpers import deep_get

from pygardenia.core.groundwater import GroundwaterParameters, StorageParameters
from pygardenia.core import Parameter

class TestGroundwaterParameters(unittest.TestCase):
    def setUp(self):
        ref = dict(value=0.3, lower=0.1, upper=0.5, opti=True, sameas=1)
        storage = dict(coefficient=ref, regression=True)
        reservoir = dict(
            halflife_baseflow=ref, halflife_drainage=ref, exchanges=ref
        )
        self.refs = {
            "storage":storage, 
            "base_level": ref,
            "weight": 2,
            "obslim": [0.8, 1.2],
            "observed_reservoir": 2,
            "reservoirs":[reservoir, reservoir]
        }

    def test_is_instance(self):
        foo = GroundwaterParameters()
        self.assertIsInstance(foo, GroundwaterParameters)

    def test_properties_instances(self):
        instances = {
            "storage":StorageParameters, 
            "base_level": Parameter,
            "weight": float,
            "obslim": list,
            "observed_reservoir": int,
            "reservoirs":list
        }
        for key in GroundwaterParameters._computed_attributes:
            with self.subTest(key):
                foo = GroundwaterParameters(**{key:self.refs[key]})
                self.assertIsInstance(getattr(foo, key), instances[key])
    
    def test_properties_values(self):
        foo = GroundwaterParameters(
            **{
                key:self.refs[key]
                for key in GroundwaterParameters._computed_attributes
            }
        )
        for i in range(2):
            self.assertAlmostEqual(foo["obslim"][i], self.refs["obslim"][i])
        self.assertEqual(foo["weight"], self.refs["weight"])
        for value1, value2 in zip(deep_get(foo["base_level"].to_dict()), deep_get(self.refs["base_level"])):
            self.assertAlmostEqual(value1, value2)
        for value1, value2 in zip(deep_get(foo["storage"].to_dict()), deep_get(self.refs["storage"])):
            self.assertAlmostEqual(value1, value2)
        for res1, res2 in zip(foo["reservoirs"], self.refs["reservoirs"]):
            for value1, value2 in zip(deep_get(res1.to_dict()), deep_get(res2)):
                self.assertAlmostEqual(value1, value2)
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in GroundwaterParameters._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    GroundwaterParameters(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = GroundwaterParameters(
            **{
                key:self.refs[key]
                for key in GroundwaterParameters._computed_attributes
            }
        )
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)