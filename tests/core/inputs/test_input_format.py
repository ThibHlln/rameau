import datetime
import unittest
from pygardenia.core.inputs import InputFormat

class TestInputFormat(unittest.TestCase):
    def setUp(self):
        self.refs = {
            "starting_date":datetime.datetime(1992, 2, 3),
            "time_step":datetime.timedelta(30),
            "meteo_files":True,
        }

    def test_properties_instances(self):
        instances = {
            "starting_date":datetime.datetime,
            "time_step":datetime.timedelta,
            "meteo_files":bool,
        }
        for key in InputFormat._computed_attributes:
            with self.subTest(key):
                foo = InputFormat(**{key:self.refs[key]})
                self.assertIsInstance(getattr(foo, key), instances[key])
    
    def test_properties_values(self):
        foo = InputFormat(
            **{
                key:self.refs[key]
                for key in InputFormat._computed_attributes
            }
        )
        for key, value in foo.items():
            self.assertEqual(value, self.refs[key])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in InputFormat._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    InputFormat(**{key:DummyType()})
    
    def test_default_starting_date(self):
        foo = InputFormat()
        self.assertEqual(foo.starting_date, datetime.datetime(9999, 12, 31))
    
    def test_pickle(self):
        import pickle
        foo = InputFormat(**self.refs)
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)
    