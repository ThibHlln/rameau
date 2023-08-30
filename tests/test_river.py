import unittest
import pygardenia as pg

class TestRiver(unittest.TestCase):
    def test_constructor(self):
        area = pg.Parameter(value=5, max=10)
        conc = pg.Parameter(value=4, min=10)
        prop = pg.Parameter(value=3, opti=0)
        mminriv = pg.Parameter(value=3, max=11)
        foo = pg.River(
            weight=1,
            area=area,
            concentration=conc,
            propagation=prop,
            minimum_riverflow=mminriv
        )
        self.assertEqual(foo.area.value, 5)
        self.assertEqual(foo.concentration.min, 10)
        self.assertEqual(foo.propagation.opti, 0)
        self.assertEqual(foo.minimum_riverflow.max, 11)

    def test_to_dict(self):
        area = pg.Parameter(value=5, max=10)
        foo = pg.River(weight=1, area=area)
        a = foo.area.to_dict()
        self.assertEqual(a["value"], 5)

    def test_dict(self):
        area = dict(value=5, max=10)
        foo = pg.River(weight=1, area=area)
        self.assertEqual(foo.area.value, 5)

    def test_default(self):
        foo = pg.River()
        self.assertEqual(foo.area.value, 1)
    