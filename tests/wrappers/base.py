import numpy as np
import pandas as pd
import unittest
import pygardenia as pg
from pygardenia.core._utils import _build_type
import pickle

class DummyType:
    pass

class BaseTestCase:
    class BaseInput(unittest.TestCase):
        keys = {}
        obj = object
        @classmethod
        def setUpClass(cls):
            cls.dates = pd.date_range("2000-1-1", "2000-1-3")

        def test_build_type(self):
            foo = self.obj(**{key:value for key, value in self.keys.items()})
            print(foo.area)
            #var = _build_type(self.keys, self.obj)
            #self.assertEqual(var, foo)

        def test_constructor(self):
            foo = self.obj(**{key:value for key, value in self.keys.items()})
            for key, value in self.keys.items():
                with self.subTest(key):
                    toto = getattr(foo, key)
                    if type(toto) is np.ndarray:
                        if toto.dtype == float or toto.dtype == int:
                            np.testing.assert_array_almost_equal(
                                toto, value
                            )
                        else:
                            np.testing.assert_array_equal(
                                toto, value
                            )
                    elif type(toto) is pd.DatetimeIndex:
                        pd.testing.assert_index_equal(
                            toto, value
                        )
                    else:
                        self.assertEqual(toto, value)

        def test_type_error(self):
            for key in self.keys:
                with self.subTest(key):
                    with self.assertRaises(TypeError):
                        self.obj(**{key:DummyType()})

        def test_pickle(self):
            foo = self.obj(**{key:value for key, value in self.keys.items()})
            foo_data = pickle.dumps(foo)
            foo_new = pickle.loads(foo_data)
            self.assertEqual(foo, foo_new)

    #class BaseParamClass(BaseInput):
    #    @classmethod
    #    def setUpClass(cls):
    #        super().setUpClass()
    #        cls.param = pg.Parameter(
    #            value=1.2, lower=-0.2, upper=5, opti=True
    #        )
    #        cls.data = pg.Input(data=np.array([[1.2, 4], [2.2, 5], [3, 6.3]]))

    #class BaseBasinClass(BaseParamClass):
    #    @classmethod
    #    def setUpClass(cls):
    #        super().setUpClass()
    #        cls.river = pg.River(area=cls.param)
    #        cls.thorn = pg.ThornthwaiteReservoir(
    #            capacity=cls.param
    #        )
    #        cls.prog = pg.ProgressiveReservoir(
    #            capacity=cls.param,
    #            pet_decrease=True
    #        )
    #        cls.correction = pg.Correction(
    #            rainfall=cls.param,
    #            pet=cls.param,
    #        )
    #        cls.meteo=pg.Meteo(
    #            zones=[1,2],
    #            weights=[0.5, 1]
    #        )
    #        cls.trans = pg.TransferReservoir(
    #            runsee=cls.param,
    #            halflife=cls.param
    #        )
    #        cls.snow = pg.SnowReservoir(
    #            retention=cls.param,
    #            melting=cls.param,
    #        )
    #        cls.pump_res = pg.PumpingReservoir(
    #                coefficient=cls.param,
    #                halflife_fall=cls.param,
    #                halflife_rise=cls.param
    #            )

    #        cls.pump = pg.Pumping(
    #            river=cls.pump_res,
    #            groundwater=cls.pump_res
    #        )
    #        cls.gw_res = pg.GroundwaterReservoir(
    #            halflife_baseflow=cls.param,
    #            halflife_drainage=cls.param,
    #            exchanges=cls.param,
    #        )
    #        cls.gw = pg.Groundwater(
    #            reservoir=[cls.gw_res, cls.gw_res],
    #            baselevel=cls.param,
    #            watertable=2,
    #            storage=pg.Storage(coefficient=cls.param, regression=False)
    #        )