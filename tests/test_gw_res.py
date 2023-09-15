import unittest
import pygardenia as pg

class TestGroundwater(unittest.TestCase):
    def test_constructor(self):
        rs = pg.Parameter(value=5, upper=10)
        hl = pg.Parameter(value=5, upper=10)
        of = pg.Overflow(
            threshold=pg.Parameter(
                value=2
            )
        )
        foo = pg.GroundwaterReservoir(
            halflife_baseflow=hl,
            halflife_drainage=hl,
            exchanges=rs,
            overflow=of
        )
        self.assertEqual(foo.exchanges.value, 5)
        self.assertEqual(foo.overflow.threshold.value, 2)
