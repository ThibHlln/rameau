import datetime
import unittest
from pygardenia.core.settings import OptimizationSettings

class TestOptimizationSettings(unittest.TestCase):
    def setUp(self):
        self.refs = {
            "maxit":25,
            "starting_date":datetime.datetime(1992, 2, 3),
            "ending_date":datetime.datetime(1993, 3, 2),
            "method":"strahler",
            "transformation":"square root",
            "river_objective_function":"kge",
            "selected_watersheds":[1, 2],
            "verbose":True
        }

    def test_properties_instances(self):
        instances = {
            "maxit":int,
            "starting_date":datetime.datetime,
            "ending_date":datetime.datetime,
            "method":str,
            "transformation":str,
            "river_objective_function":str,
            "selected_watersheds":list,
            "verbose":bool
        }
        for key in OptimizationSettings._computed_attributes:
            with self.subTest(key):
                foo = OptimizationSettings(**{key:self.refs[key]})
                self.assertIsInstance(getattr(foo, key), instances[key])
    
    def test_assign_maxit(self):
        foo = OptimizationSettings(maxit=4)
        foo.maxit = 5
        self.assertEqual(foo.maxit, 5)
    
    def test_properties_values(self):
        foo = OptimizationSettings(**self.refs)
        for key, value in foo.items():
            self.assertEqual(value, self.refs[key])
    
    def test_bad_literal(self):
        with self.assertRaises(ValueError):
            OptimizationSettings(transformation="toto")
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in OptimizationSettings._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    OptimizationSettings(**{key:DummyType()})
    
    def test_default_starting_date(self):
        opt = OptimizationSettings()
        self.assertEqual(opt.starting_date, datetime.datetime(9999, 12, 31))
    
    def test_pickle(self):
        import pickle
        foo = OptimizationSettings(**self.refs)
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)
    