import unittest
import pygardenia as pg

class TestRiver(unittest.TestCase):
    def test_river_constructor(self):
        area = pg.Parameter(value=5, max=10)
        foo = pg.River(weight=1, area=area)
        self.assertEqual(foo.area.value, 5)

    def test_river_to_dict(self):
        area = pg.Parameter(value=5, max=10)
        foo = pg.River(weight=1, area=area)
        a = foo.area.to_dict()
        self.assertEqual(a["value"], 5)

    def test_river_dict(self):
        area = dict(value=5, max=10)
        foo = pg.River(weight=1, area=area)
        self.assertEqual(foo.area.value, 5)