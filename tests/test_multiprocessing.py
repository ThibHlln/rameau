import unittest
import datetime
from functools import partial

import pandas as pd
import numpy as np

import pygardenia as pg

def task(date, model: pg.core.Model):
    sim = model.run_forecast(
        emission_date=date,
        scope=datetime.timedelta(days=4)
    )
    res = []
    for data in sim._m.getForecastOutputs().getVariable(0):
        res.append(data.getData())
    return np.array(res)

class TestParallel(unittest.TestCase):
    def setUp(self):
        inputs = pg.core.inputs.InputCollection(
            rainfall=np.random.random((900, 2)),
            pet=np.random.random((900, 2)),
            dates = pd.date_range(start="2000-1-1", periods=900)
        )
        tree = pg.core.Tree(
            watersheds=[pg.core.Watershed(), pg.core.Watershed()],
            connection={1:2, 2:0}
        )
        self.model = pg.core.Model(tree, inputs)

    def test_multiprocessing_run_forecast(self):
        import multiprocessing
        dates = pd.date_range("2000-1-1", "2000-1-2")
        refs = [task(date, self.model) for date in dates]
        results = []
        with multiprocessing.Pool(4) as pool:
            for result in pool.map(partial(task, model=self.model), dates):
                results.append(result)
        np.testing.assert_almost_equal(refs, results)

    #def test_joblib_run_forecast(self):
    #    from joblib import Parallel, delayed
    #    dates = pd.date_range("2000-1-1", "2000-1-2")
    #    refs = [task(date, self.model) for date in dates]
    #    results = Parallel(2)(delayed(task)(date, self.model) for date in dates)
    #    np.testing.assert_almost_equal(refs, results)