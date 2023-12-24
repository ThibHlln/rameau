import unittest

from _helpers import deep_get

from pygardenia.core.groundwater import GroundwaterReservoir
from pygardenia.core import Parameter, OverflowParameters

class TestGroundwaterReservoir(unittest.TestCase):
    def setUp(self):
        ref = dict(value=0.3, lower=0.1, upper=0.5, opti=True, sameas=1)
        overflow = dict(threshold=ref, halflife=ref)
        self.refs = {
            "halflife_baseflow":ref, 
            "halflife_drainage": ref,
            "exchanges": ref,
            "overflow":overflow
        }

    def test_is_instance(self):
        foo = GroundwaterReservoir()
        self.assertIsInstance(foo, GroundwaterReservoir)

    def test_properties_instances(self):
        instances = {
            "halflife_baseflow":Parameter, 
            "halflife_drainage": Parameter,
            "exchanges": Parameter,
            "overflow": OverflowParameters
        }
        for key in GroundwaterReservoir._computed_attributes:
            with self.subTest(key):
                foo = GroundwaterReservoir(**{key:self.refs[key]})
                self.assertIsInstance(getattr(foo, key), instances[key])
    
    def test_properties_values(self):
        foo = GroundwaterReservoir(
            **{
                key:self.refs[key]
                for key in GroundwaterReservoir._computed_attributes
            }
        )
        for key in GroundwaterReservoir._computed_attributes:
            foo2 = foo[key]
            for value1, value2 in zip(deep_get(self.refs), deep_get(foo2)):
                self.assertEqual(value1, value2)
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in GroundwaterReservoir._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    GroundwaterReservoir(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = GroundwaterReservoir(
            **{
                key:self.refs[key]
                for key in GroundwaterReservoir._computed_attributes
            }
        )
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)

    def test_assign_overflow_value(self):
        foo = GroundwaterReservoir(
            overflow=dict(
                threshold=dict(value=0.3)
            )
        )
        foo.overflow.threshold.value = 0.2
        self.assertAlmostEqual(foo.overflow.threshold.value, 0.2)
        