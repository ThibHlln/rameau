import unittest

from pygardenia.core import OverflowParameters, Parameter

class TestOverflowParameters(unittest.TestCase):
    def setUp(self):
        self.ref = Parameter(value=0.3, lower=0.1, upper=0.5, opti=True, sameas=1)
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
        foo = OverflowParameters(**self.refs)
        for key in OverflowParameters._computed_attributes:
            self.assertEqual(foo[key], self.refs[key])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in OverflowParameters._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    OverflowParameters(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = OverflowParameters(**self.refs)
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)