import unittest

from _helpers import deep_get
from pygardenia.core import OverflowParameters, Parameter

class TestOverflowParameters(unittest.TestCase):
    def setUp(self):
        self.ref = dict(value=0.3, lower=0.1, upper=0.5, opti=True, sameas=1)
        self.refs = {
            'halflife':self.ref,
            'threshold':self.ref,
            'loss':'loss'
        }
        self.instances = {
            'halflife':Parameter,
            'threshold':Parameter,
            'loss':str
        }

    def test_properties_instances(self):
        for key in OverflowParameters._computed_attributes:
            with self.subTest(key):
                foo = OverflowParameters(**{key:self.refs[key]})
                self.assertIsInstance(getattr(foo, key), self.instances[key])
    
    def test_properties_values(self):
        foo = OverflowParameters(
            **{
                key:self.refs[key]
                for key in OverflowParameters._computed_attributes
            }
        )
        keys = list(self.refs.keys())
        for key in keys[:2]:
            for value1 , value2 in zip(deep_get(self.refs[key]), deep_get(foo[key].to_dict())):
                self.assertAlmostEqual(value1, value2)
        self.assertEqual(foo[keys[2]], self.refs[keys[2]])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in OverflowParameters._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    OverflowParameters(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = OverflowParameters(
            **{
                key:self.refs[key]
                for key in OverflowParameters._computed_attributes
            }
        )
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)