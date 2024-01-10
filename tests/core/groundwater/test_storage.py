import unittest

from _helpers import deep_get

from pygardenia.core import Parameter
from pygardenia.core.groundwater import StorageParameters

class TestStorageParameters(unittest.TestCase):
    def setUp(self):
        self.ref = dict(value=0.3, lower=0.1, upper=0.5, opti=True, sameas=1)
        self.refs = {
            "coefficient":self.ref,
            "regression":True
        }
        self.instances = {
            "coefficient":Parameter,
            "regression":bool
        }

    def test_properties_instances(self):
        for key in StorageParameters._computed_attributes:
            with self.subTest(key):
                foo = StorageParameters(**{key:self.refs[key]})
                self.assertIsInstance(getattr(foo, key), self.instances[key])
    
    def test_properties_values(self):
        foo = StorageParameters(
            **{
                key:self.refs[key]
                for key in StorageParameters._computed_attributes
            }
        )
        keys = list(self.refs.keys())
        for value1, value2 in zip(
            deep_get(self.refs[keys[0]]), deep_get(foo[keys[0]])
        ):
            self.assertAlmostEqual(value1, value2)
        self.assertEqual(foo[keys[1]], self.refs[keys[1]])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in StorageParameters._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    StorageParameters(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = StorageParameters(
            **{
                key:self.refs[key]
                for key in StorageParameters._computed_attributes
            }
        )
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)
    
    def test_assign_coefficient_value(self):
        foo = StorageParameters(
            coefficient=self.ref
        )
        foo.coefficient.value = 0.4
        self.assertAlmostEqual(foo.coefficient.value, 0.4)
