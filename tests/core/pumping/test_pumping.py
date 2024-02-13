import unittest

from pygardenia.core.pumping import Pumping, PumpingReservoir
from pygardenia.core import Parameter


class TestPumping(unittest.TestCase):
    def setUp(self):
        ref = Parameter(value=0.3, lower=0.1, upper=0.5, opti=True, sameas=1)
        ref2 = PumpingReservoir(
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
        foo = Pumping(**self.refs)
        for key in Pumping._computed_attributes:
            self.assertEqual(foo[key], self.refs[key])
    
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