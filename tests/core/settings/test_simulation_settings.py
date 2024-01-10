import datetime
import unittest
from pygardenia.core.settings import SpinupSettings, SimulationSettings

class TestSimulationSettings(unittest.TestCase):
    def setUp(self):
        self.refs = {
            "name": "foo",
            "starting_date":datetime.datetime(2000, 1, 1),
            "spinup_settings":SpinupSettings(
                cycles=1,
                starting_date=datetime.datetime(2001, 1, 1),
                ending_date=datetime.datetime(2001, 1, 1)
            )
        }

    def test_properties_instances(self):
        instances = {
            "name":str,
            "starting_date":datetime.datetime,
            "spinup_settings":SpinupSettings,
        }
        for key in SimulationSettings._computed_attributes:
            with self.subTest(key):
                foo = SimulationSettings(**{key:self.refs[key]})
                self.assertIsInstance(getattr(foo, key), instances[key])

    def test_properties_values(self):
        foo = SimulationSettings(
            **{
                key:self.refs[key]
                for key in SimulationSettings._computed_attributes
            }
        )
        for key, value in foo.items():
            self.assertEqual(value, self.refs[key])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in SimulationSettings._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    SimulationSettings(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = SimulationSettings(
            **{
                key:self.refs[key]
                for key in SimulationSettings._computed_attributes
            }
        )
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)
    