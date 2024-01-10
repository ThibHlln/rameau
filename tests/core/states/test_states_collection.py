import unittest

from pygardenia.core.states import States, StatesCollection


class TestStatesControl(unittest.TestCase):
    def setUp(self):
        self.refs = {
            "states":[States(), States(h_transfer=0.2)]
        }

    def test_is_instance(self):
        foo = StatesCollection(**self.refs)
        self.assertIsInstance(foo, StatesCollection)

    def test_properties_instances(self):
        instances = { "states":list, }
        foo = StatesCollection(**self.refs)
        for key in StatesCollection._computed_attributes:
            with self.subTest(key):
                self.assertIsInstance(getattr(foo, key), instances[key])
    
    def test_properties_values(self):
        foo = StatesCollection(**self.refs)
        self.assertListEqual(foo["states"], self.refs["states"])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in StatesCollection._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    StatesCollection(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = StatesCollection(**self.refs)
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)