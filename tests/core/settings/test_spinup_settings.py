import datetime
import unittest
from pygardenia.core.settings import SpinupSettings

class TestSpinupSettings(unittest.TestCase):
    def setUp(self):
        self.refs = {
            "starting_date":datetime.datetime(2000, 1, 1),
            "ending_date":datetime.datetime(2000, 1, 1),
            "cycles":2
        }

    def test_properties_instances(self):
        instances = {
            "cycles":int,
            "starting_date":datetime.datetime,
            "ending_date":datetime.datetime,
        }
        for key in SpinupSettings._computed_attributes:
            with self.subTest(key):
                foo = SpinupSettings(**{key:self.refs[key]})
                self.assertIsInstance(getattr(foo, key), instances[key])

    def test_properties_values(self):
        foo = SpinupSettings(
            **{
                key:self.refs[key]
                for key in SpinupSettings._computed_attributes
            }
        )
        for key, value in foo.items():
            self.assertEqual(value, self.refs[key])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in SpinupSettings._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    SpinupSettings(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = SpinupSettings(
            **{
                key:self.refs[key]
                for key in SpinupSettings._computed_attributes
            }
        )
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)
    