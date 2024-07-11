import unittest

from pygardenia.core import ThornthwaiteReservoir, Parameter

class TestThornthwaiteReservoir(unittest.TestCase):
    def setUp(self):
        ref = dict(value=0.3, lower=0.1, upper=0.5, opti=True, sameas=1)
        self.refs = {
            "h":0.1,
            "capacity":ref
        }

    def test_properties_instances(self):
        instances = {
            "h":float,
            "capacity":Parameter
        }
        for key in ThornthwaiteReservoir._computed_attributes:
            with self.subTest(key):
                foo = ThornthwaiteReservoir(**self.refs)
                self.assertIsInstance(getattr(foo, key), instances[key])
    
    def test_properties_values(self):
        foo = ThornthwaiteReservoir(**self.refs)
        for key, value in foo.items():
            if key == "capacity":
                for key_ref in self.refs[key]:
                    self.assertAlmostEqual(
                        value[key_ref], self.refs[key][key_ref]
                    )
            else:
                self.assertAlmostEqual(value, self.refs[key])
                    
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in ThornthwaiteReservoir._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    ThornthwaiteReservoir(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = ThornthwaiteReservoir(**self.refs)
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)
    
    def test_production(self):
        res = ThornthwaiteReservoir(
            capacity=dict(value=150),
            h=12,
        )
        toto = res.production(5, 2)
        self.assertEqual(
            toto,
            {
                'effective_rainfall':0.0,
                'aet':2.0,
                'unsatisfied_pet':0.0
            }
        )
        self.assertEqual(res.h, 15)
