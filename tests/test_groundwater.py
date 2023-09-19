import pygardenia as pg
import numpy as np
from base import BaseTestCase

class TestGroundwater(BaseTestCase.BaseParamClass):
    def setUp(self):
        of = pg.Overflow(threshold=self.param)
        res = pg.GroundwaterReservoir(
            halflife_baseflow=self.param,
            halflife_drainage=self.param,
            exchanges=self.param,
            overflow=of
        )
        sto = pg.Storage(
            coefficient=self.param
        )

        self.keys = {
            'weight':1.2,
            'reservoir':np.array([res, res]),
            'storage':sto,
            'baselevel':self.param,
            'watertable':1
        }
        self.obj = pg.Groundwater
    
    def test_default_watertable(self):
        foo = pg.Groundwater(reservoir=[pg.GroundwaterReservoir()])
        self.assertEqual(foo.watertable, 1)
