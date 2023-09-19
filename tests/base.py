import numpy as np
import pandas as pd
import unittest
import pygardenia as pg
from pygardenia.wrappers._utils import _construct_type

class DummyType:
    pass

class BaseTestCase:
    class BaseParamClass(unittest.TestCase):
        keys = {}
        obj = object
        @classmethod
        def setUpClass(cls):
            cls.param = pg.Parameter(
                value=1.2, lower=-0.2, upper=5, opti=True
            )

        def test_construct_type(self):
            foo = self.obj(**{key:value for key, value in self.keys.items()})
            var = _construct_type(self.keys, self.obj)
            self.assertEqual(var, foo)

        def test_constructor(self):
            foo = self.obj(**{key:value for key, value in self.keys.items()})
            for key, value in self.keys.items():
                with self.subTest(key):
                    if type(value) is np.ndarray:
                        np.testing.assert_array_equal(
                            getattr(foo, key), value
                        )
                    else:
                        self.assertEqual(getattr(foo, key), value)

        def test_type_error(self):
            for key in self.keys:
                with self.subTest(key):
                    with self.assertRaises(TypeError):
                        self.obj(**{key:DummyType()})

    class BaseBasinClass(BaseParamClass):
        @classmethod
        def setUpClass(cls):
            super().setUpClass()
            cls.river = pg.River(area=cls.param)
            cls.thorn = pg.ThornthwaiteReservoir(
                capacity=cls.param
            )
            cls.prog = pg.ProgressiveReservoir(
                capacity=cls.param,
                pet_decrease=True
            )
            cls.correction = pg.Correction(
                rainfall=cls.param,
                pet=cls.param,
            )
            cls.meteo=pg.Meteo(
                zones=[1,2],
                weights=[0.5, 1]
            )
            cls.trans = pg.TransferReservoir(
                runsee=cls.param,
                halflife=cls.param
            )
            cls.snow = pg.SnowReservoir(
                retention=cls.param,
                melting=cls.param,
            )
            cls.pump_res = pg.PumpingReservoir(
                    coefficient=cls.param,
                    halflife_fall=cls.param,
                    halflife_rise=cls.param
                )

            cls.pump = pg.Pumping(
                river=cls.pump_res,
                groundwater=cls.pump_res
            )
            cls.gw_res = pg.GroundwaterReservoir(
                halflife_baseflow=cls.param,
                halflife_drainage=cls.param,
                exchanges=cls.param,
            )
            cls.gw = pg.Groundwater(
                reservoir=[cls.gw_res, cls.gw_res],
                baselevel=cls.param,
                watertable=2,
                storage=pg.Storage(coefficient=cls.param, regression=False)
            )

class BaseClass(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.nbasin = 2
        cls.data_rainfall = np.array([[1, 4], [2, 5], [3, 6]])
        cls.data_pet = np.array([[0.2, 4], [2, 5], [3, 6]])
        cls.data_snow = np.array([[0.2, 0.4], [2, 5], [3, 6]])
        cls.data_temperature = np.array([[0.2, 0.4], [0.1, 5], [3, 6]])
        cls.data_riverobs = np.array([[0.2, 0.4], [0.1, 5], [3, 3]])
        cls.data_riverpumping = np.array([[0.2, 0.4], [0.1, 5], [2, 3]])
        cls.data_groundwaterobs = np.array([[0.2, 0.4], [0.1, 5], [3, 3]])
        cls.data_groundwaterpumping = np.array([[0.2, 0.4], [0.1, 5], [2, 3]])
        cls.dates = pd.date_range("2000-8-1", "2000-8-3", freq='D')
        cls.default_dates = pd.date_range("1900-1-1", "1900-1-3", freq='D')