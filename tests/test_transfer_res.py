import unittest
import pygardenia as pg

class TestTransfer(unittest.TestCase):
    def test_constructor(self):
        rs = pg.Parameter(value=5, upper=10)
        hl = pg.Parameter(value=5, upper=10)
        of = pg.Overflow(
            threshold=pg.Parameter(
                value=2
            )
        )
        foo = pg.TransferReservoir(
            runsee=rs,
            halflife=hl,
            overflow=of
        )
        self.assertEqual(foo.runsee.value, 5)
        self.assertEqual(foo.overflow.threshold.value, 2)

    def test_dict(self):
        rs = pg.Parameter(value=5, upper=10)
        hl = pg.Parameter(value=5, upper=10)
        of = dict(
            threshold=pg.Parameter(
                value=2
            )
        )
        foo = pg.TransferReservoir(
            runsee=rs,
            halflife=hl,
            overflow=of
        )
        self.assertEqual(foo.runsee.value, 5)
        self.assertEqual(foo.overflow.threshold.value, 2)

    def test_dict2(self):
        rs = pg.Parameter(value=5, upper=10)
        hl = pg.Parameter(value=5, upper=10)
        of = dict(
            threshold=dict(
                value=2
            )
        )
        foo = pg.TransferReservoir(
            runsee=rs,
            halflife=hl,
            overflow=of
        )
        self.assertEqual(foo.runsee.value, 5)
        self.assertEqual(foo.overflow.threshold.value, 2)

    def test_dict3(self):
        rs = pg.Parameter(value=5, upper=10)
        hl = pg.Parameter(value=5, upper=10)
        of = dict(
            threshold=pg.Parameter(
                value=2
            )
        )
        foo = pg.TransferReservoir(
            runsee=rs,
            halflife=hl,
            overflow=of
        )
        self.assertEqual(foo.runsee.value, 5)
        self.assertEqual(foo.overflow.threshold.value, 2)