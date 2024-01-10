import unittest

from pygardenia.core import FilePaths

class TestFilePaths(unittest.TestCase):
    def setUp(self):
        self.ref = 'foé'

    def test_properties_instances(self):
        for key in FilePaths._computed_attributes:
            with self.subTest(key):
                foo = FilePaths(**{key:self.ref})
                self.assertIsInstance(getattr(foo, key), str)
    
    def test_properties_values(self):
        foo = FilePaths(
            **{
                key:self.ref
                for key in FilePaths._computed_attributes
            }
        )
        for key in FilePaths._computed_attributes:
            with self.subTest(key):
                self.assertEqual(foo[key], self.ref)
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in FilePaths._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    FilePaths(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = FilePaths(
            **{
                key:self.ref
                for key in FilePaths._computed_attributes
            }
        )
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)