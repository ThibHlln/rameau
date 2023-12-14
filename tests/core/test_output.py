import unittest
import pygardenia.core as pg
import numpy as np

#def task(value):
#    p = pg.Output()
#    p.data = value.astype(np.float32)
#    return p

class TestOutput(unittest.TestCase):
    def test_output(self):
        values = np.random.random((10, 10))
        p = pg.Output()
        p.data = values.astype(np.float32)
        np.testing.assert_almost_equal(p.data, values)
    #def test_multiprocessing(self):
    #    import multiprocessing
    #    values = np.random.random((10, 10, 10))
    #    param_ref = [task(val) for val in values]
    #    param_mul = []
    #    with multiprocessing.Pool(4) as pool:
    #        for result in pool.map(task, values):
    #            param_mul.append(result)
    #    self.assertEqual(param_ref, param_mul)