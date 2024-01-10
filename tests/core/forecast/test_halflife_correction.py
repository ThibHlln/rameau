import unittest

from pygardenia.core.forecast import HalflifeCorrection, HalflifeParameter

class TestHalflifeCorrection(unittest.TestCase):
    def setUp(self):
        self.ref = dict(halflife=1.3)

    def test_properties_instances(self):
        for key in HalflifeCorrection._computed_attributes:
            with self.subTest(key):
                foo = HalflifeCorrection(**{key:self.ref})
                self.assertIsInstance(getattr(foo, key), HalflifeParameter)
    
    def test_properties_values(self):
        foo = HalflifeCorrection(
            **{
                key:self.ref
                for key in HalflifeCorrection._computed_attributes
            }
        )
        for key in HalflifeCorrection._computed_attributes:
            foo2 = foo[key]
            for key_ref in self.ref:
                self.assertAlmostEqual(foo2[key_ref], self.ref[key_ref])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in HalflifeCorrection._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    HalflifeCorrection(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = HalflifeCorrection(
            **{
                key:self.ref
                for key in HalflifeCorrection._computed_attributes
            }
        )
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)