import unittest
import pygardenia as pg

class TestParameter(unittest.TestCase):
    def test_instance(self):
        foo = pg.Parameter()
        self.assertIsInstance(foo, pg.Parameter)
    
    def test_default_keywords(self):
        default_values = {
            'value':0, 'opti':False, 'lower':0, 'upper':0
        }
        foo = pg.Parameter()
        for key, value in default_values.items():
            with self.subTest(key):
                self.assertEqual(getattr(foo, key), value)
    
    def test_keyvalues(self):
        keyvalues = {
            'value':1.2, 'opti':True, 'lower':0.2, 'upper':15
        }
        foo = pg.Parameter(**keyvalues)
        for key, value in keyvalues.items():
            with self.subTest(key):
                self.assertAlmostEqual(getattr(foo, key), value)

    def test_mixedkeywords(self):
        foo = pg.Parameter(1.4, True, upper=1.2)
        self.assertAlmostEqual(foo.value, 1.4)
        self.assertEqual(foo.opti, True)
        self.assertAlmostEqual(foo.upper, 1.2)

    def test_toomanyargs(self):
        with self.assertRaises(TypeError):
            pg.Parameter(1, False, 2, 5, 0, 5)

    def test_wrongkeyword(self):
        with self.assertRaises(TypeError):
            pg.Parameter(truc=4)
    
    def test_type_error(self):
        keys = ['value', 'opti', 'lower', 'upper', 'sameas']
        for key in keys:
            with self.subTest(key):
                with self.assertRaises((TypeError, ValueError)):
                    pg.Parameter(**{key:'foo'})
    
    def test_pickle(self):
        import pickle
        keyvalues = {
            'value':1.2, 'opti':True, 'lower':0.2, 'upper':15
        }
        p = pg.Parameter(**keyvalues)
        p_data = pickle.dumps(p)
        p_new = pickle.loads(p_data)
        self.assertEqual(p, p_new)
