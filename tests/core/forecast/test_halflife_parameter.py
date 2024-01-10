import unittest

from pygardenia.core.forecast import HalflifeParameter

class TestHalflifeParameter(unittest.TestCase):
    def setUp(self):
        self.halflife = 1.3

    def test_instance(self):
        foo = HalflifeParameter()
        self.assertIsInstance(foo, HalflifeParameter)
    
    def test_default_keywords(self):
        foo = HalflifeParameter()
        self.assertEqual(foo.halflife, 0.0)
    
    def test_halflife_value(self):
        foo = HalflifeParameter(halflife=self.halflife)
        self.assertAlmostEqual(foo.halflife, self.halflife)
    
    def test_type_error(self):
        with self.assertRaises(ValueError):
            HalflifeParameter(halflife="foo")
    
    def test_pickle(self):
        import pickle
        p = HalflifeParameter(halflife=self.halflife)
        p_data = pickle.dumps(p)
        p_new = pickle.loads(p_data)
        self.assertEqual(p, p_new)
