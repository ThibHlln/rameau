import unittest
import pygardenia as pg

class TestGroundwater(unittest.TestCase):
    def test_constructor(self):
        gw1 = pg.GroundwaterReservoir(
            halflife_baseflow=dict(
                value=1, opti=1
            ),
            halflife_drainage=dict(
                value=1, opti=1
            ),
        )
        gw2 = pg.GroundwaterReservoir(
            halflife_baseflow=dict(
                value=1, opti=1
            ),
        )
        foo = pg.Groundwater(
            reservoir=[gw1, gw2],
            storage=dict(
                coefficient=dict(value=1),
                regression=True
            ),
            baselevel=dict(opti=1),
        )
        self.assertEqual(foo.storage.coefficient.value, 1)
        self.assertEqual(foo.baselevel.opti, 1)
        self.assertEqual(foo.reservoir[0].halflife_baseflow.value, 1)
    
    def test_gwres_dict(self):
        gw1 = pg.GroundwaterReservoir(
            halflife_baseflow=dict(
                value=1, opti=1
            ),
            halflife_drainage=dict(
                value=1, opti=1
            ),
        )
        gw2 = dict(
            halflife_baseflow=dict(
                value=1, opti=1
            ),
        )
        foo = pg.Groundwater(
            reservoir=[gw1, gw2],
            storage=dict(
                coefficient=dict(value=1),
                regression=True
            ),
            baselevel=dict(opti=1),
        )
        self.assertEqual(foo.storage.coefficient.value, 1)
        self.assertEqual(foo.baselevel.opti, 1)
        self.assertEqual(foo.reservoir[0].halflife_baseflow.value, 1)

    def test_full_dict(self):
        gw1 = dict(
            halflife_baseflow=dict(
                value=1, opti=1
            ),
            halflife_drainage=dict(
                value=1, opti=1
            ),
        )
        gw2 = dict(
            halflife_baseflow=dict(
                value=2, opti=1
            ),
        )
        foo = pg.Groundwater(
            reservoir=[gw1, gw2],
            storage=dict(
                coefficient=dict(value=1),
                regression=True
            ),
            baselevel=dict(opti=1),
            watertable=2
        )
        self.assertEqual(foo.storage.coefficient.value, 1)
        self.assertEqual(foo.baselevel.opti, 1)
        self.assertEqual(foo.reservoir[1].halflife_baseflow.value, 2)

    def test_watertable(self):
        foo = pg.Groundwater(reservoir=[pg.GroundwaterReservoir()])
        self.assertEqual(foo.watertable, 1)
