import unittest
from pygardenia.core import Meteo

class TestMeteo(unittest.TestCase):
    def setUp(self):
        self.refs = dict(
            columns=[1, 2, 3],
            weights=[1.1, 2.2, 3],
        )

    def test_properties_instances(self):
        instances = {
            "columns":list,
            "weights":list
        }
        foo = Meteo(**{key:self.refs[key] for key in instances})
        for key in Meteo._computed_attributes:
            with self.subTest(key):
                self.assertIsInstance(getattr(foo, key), instances[key])
    
    def test_properties_values(self):
        foo = Meteo(
            **{
                key:self.refs[key]
                for key in Meteo._computed_attributes
            }
        )
        for key, value in foo.items():
            if type(value) is list:
                for i in range(len(value)):
                    self.assertAlmostEqual(value[i], self.refs[key][i])
            else:
                self.assertEqual(value, self.refs[key])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in Meteo._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    Meteo(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = Meteo(
            **{
                key:self.refs[key]
                for key in Meteo._computed_attributes
            }
        )
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)
    