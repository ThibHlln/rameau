import unittest
import pygardenia as pg
import numpy as np

class TestBasin(unittest.TestCase):
    def test_constructor(self):
        river = pg.River(
            area=pg.Parameter(value=4),
        )
        correction = pg.Correction(
            rainfall=dict(value=2)
        )
        basin = pg.Basin(
            river=river,
            correction=correction,
            thornthwaite_reservoir=dict(
                capacity=dict(value=250)
            ),
            meteo=pg.Meteo(
                zones=[1,2],
                weights=[0.5, 1]
            )
        )
        np.testing.assert_array_equal(basin.meteo.zones, [1, 2])
        self.assertEqual(basin.thornthwaite_reservoir.capacity.value, 250)
    
    def test_name(self):
        basin = pg.Basin(name="coucou")
        self.assertEqual(basin.name, "coucou")

    def test_is_confluence(self):
        basin = pg.Basin(is_confluence=True)
        self.assertEqual(basin.is_confluence, True)
    
    def test_groundwater(self):
        basin = pg.Basin()
        self.assertEqual(len(basin.groundwater.reservoir), 1)

