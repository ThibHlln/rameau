import unittest

from pygardenia.core.snow import SnowCorrectionParameters
from pygardenia.core import Parameter

class TestDegreedayParameters(unittest.TestCase):
    def setUp(self):
        self.ref = Parameter(value=0.3, lower=0.1, upper=0.5, opti=True, sameas=1)

    def test_is_instance(self):
        foo = SnowCorrectionParameters()
        self.assertIsInstance(foo, SnowCorrectionParameters)

    def test_properties_instances(self):
        for key in SnowCorrectionParameters._computed_attributes:
            with self.subTest(key):
                foo = SnowCorrectionParameters(**{key:dict(value=0.3)})
                self.assertIsInstance(getattr(foo, key), Parameter)
    
    def test_properties_values(self):
        foo = SnowCorrectionParameters(**{
            i:self.ref for i in SnowCorrectionParameters._computed_attributes}
        )
        for key in SnowCorrectionParameters._computed_attributes:
            self.assertAlmostEqual(foo[key], self.ref)
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in SnowCorrectionParameters._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    SnowCorrectionParameters(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = SnowCorrectionParameters(
            **{
                key:self.ref
                for key in SnowCorrectionParameters._computed_attributes
            }
        )
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)