import unittest

from pygardenia.core import ProgressiveReservoir, Parameter

class TestProgressiveReservoir(unittest.TestCase):
    def setUp(self):
        self.ref = Parameter(value=0.3, lower=0.1, upper=0.5, opti=True, sameas=1)
        self.refs = {
            "h":0.1,
            "capacity":self.ref,
            "pet_decrease":True
        }
        self.instances = {
            "h":float,
            "capacity":Parameter,
            "pet_decrease":bool
        }

    def test_properties_instances(self):
        for key in ProgressiveReservoir._computed_attributes:
            with self.subTest(key):
                foo = ProgressiveReservoir(**{key:self.refs[key]})
                self.assertIsInstance(getattr(foo, key), self.instances[key])
    
    def test_properties_values(self):
        foo = ProgressiveReservoir(**self.refs)
        for key in ProgressiveReservoir._computed_attributes:
            if key == "h":
                self.assertAlmostEqual(foo[key], self.refs[key])
            else:
                self.assertEqual(foo[key], self.refs[key])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in ProgressiveReservoir._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    ProgressiveReservoir(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = ProgressiveReservoir(**self.refs)
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)

    def test_production(self):
        res = ProgressiveReservoir(
            capacity=dict(value=150),
            h=12,
        )
        toto = res.production(5, 2)
        self.assertEqual(
            toto,
            {
                'effective_rainfall':0.02435779571533203,
                'aet':2.0,
                'unsatisfied_pet':0.0
            }
        )
        self.assertAlmostEqual(res.h, 14.975642, places=3)

