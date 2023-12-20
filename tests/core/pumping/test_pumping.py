import unittest
from _helpers import deep_get

from pygardenia.core.pumping import Pumping, PumpingReservoir


class TestPumping(unittest.TestCase):
    def setUp(self):
        ref = dict(value=0.3, lower=0.1, upper=0.5, opti=True, sameas=1)
        ref2 = dict(
            halflife_fall=ref, halflife_rise=ref, coefficient=ref
        )
        self.refs = dict(river=ref2, groundwater=ref2)

    def test_is_instance(self):
        foo = Pumping()
        self.assertIsInstance(foo, Pumping)

    def test_properties_instances(self):
        for key in Pumping._computed_attributes:
            with self.subTest(key):
                foo = Pumping(**{key:self.refs[key]})
                self.assertIsInstance(getattr(foo, key), PumpingReservoir)
    
    def test_properties_values(self):
        foo = Pumping(
            **{
                key:self.refs[key]
                for key in Pumping._computed_attributes
            }
        )
        for key in Pumping._computed_attributes:
            foo2 = foo[key]
            for value1, value2 in zip(deep_get(self.refs), deep_get(foo2.to_dict())):
                self.assertEqual(value1, value2)
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in Pumping._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    Pumping(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = Pumping(
            **{
                key:self.refs[key]
                for key in Pumping._computed_attributes
            }
        )
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)