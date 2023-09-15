import unittest
import pygardenia as pg

class TestSnow(unittest.TestCase):
    def test_constructor(self):
        max = pg.Parameter(value=5, upper=10)
        melt = pg.Parameter(value=5, upper=10)
        dd = pg.Degreeday(
            coefficient=pg.Parameter(value=4),
            temperature=pg.Parameter(value=2)
        )
        cor = pg.SnowCorrection(
            rainfall=dict(value=7)
        )
        foo = pg.SnowReservoir(
            retention=max,
            melting=melt, 
            degreeday=dd,
            correction=cor
        )
        self.assertEqual(foo.degreeday.coefficient.value, 4)
        self.assertEqual(foo.correction.rainfall.value, 7)

    def test_dict(self):
        max = pg.Parameter(value=5, upper=10)
        melt = pg.Parameter(value=5, upper=10)
        dd = pg.Degreeday(
            coefficient=pg.Parameter(value=4),
            temperature=pg.Parameter(value=2)
        )
        cor = dict(
            rainfall=dict(value=7)
        )
        foo = pg.SnowReservoir(
            retention=max,
            melting=melt, 
            degreeday=dd,
            correction=cor
        )
        self.assertEqual(foo.degreeday.coefficient.value, 4)
        self.assertEqual(foo.correction.rainfall.value, 7)