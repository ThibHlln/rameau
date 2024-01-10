import unittest

from pygardenia.core import CorrectionParameters, Parameter

class TestCorrectionParameters(unittest.TestCase):
    def setUp(self):
        self.ref = dict(value=0.3, lower=0.1, upper=0.5, opti=True, sameas=1)

    def test_properties_instances(self):
        for key in CorrectionParameters._computed_attributes:
            with self.subTest(key):
                foo = CorrectionParameters(**{key:dict(value=0.3)})
                self.assertIsInstance(getattr(foo, key), Parameter)
    
    def test_properties_values(self):
        foo = CorrectionParameters(
            **{
                key:self.ref
                for key in CorrectionParameters._computed_attributes
            }
        )
        for key in CorrectionParameters._computed_attributes:
            foo2 = foo[key]
            for key_ref in self.ref:
                self.assertAlmostEqual(foo2[key_ref], self.ref[key_ref])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in CorrectionParameters._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    CorrectionParameters(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = CorrectionParameters(
            **{
                key:self.ref
                for key in CorrectionParameters._computed_attributes
            }
        )
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)