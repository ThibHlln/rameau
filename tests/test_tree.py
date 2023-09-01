import unittest
import pygardenia as pg
import numpy as np

class TestTree(unittest.TestCase):
    def test_constructor(self):
        tree = pg.Tree(
            basins=[pg.Basin()],
        )
        self.assertEqual(tree.basins[0].strahler_order, 1)
        self.assertEqual(len(tree.basins[0].groundwater.reservoir), 1)

    def test_three_basin(self):
        tree = pg.Tree(
            basins=np.array(
                [
                    pg.Basin(),
                    pg.Basin(
                        groundwater=pg.Groundwater(
                            reservoir=[
                                pg.GroundwaterReservoir(),
                                pg.GroundwaterReservoir()
                            ]
                        )
                    ),
                    pg.Basin()
                ]
            ),
            connection={
                1:3,
                2:3,
                3:0,
            }
        )
        self.assertEqual(tree.basins[0].strahler_order, 1)
        self.assertEqual(tree.basins[1].strahler_order, 1)
        self.assertEqual(tree.basins[2].strahler_order, 2)
        self.assertEqual(len(tree.basins[0].groundwater.reservoir), 1)
        self.assertEqual(len(tree.basins[1].groundwater.reservoir), 2)
    
    def test_three_basin_dict(self):
        tree = pg.Tree(
            basins=dict(
                {
                    10:pg.Basin(),
                    9:pg.Basin(
                        groundwater=pg.Groundwater(
                            reservoir=[
                                pg.GroundwaterReservoir(),
                                pg.GroundwaterReservoir()
                            ]
                        )
                    ),
                    14:pg.Basin()
                }
            ),
            connection={
                10:14,
                9:14,
                14:0
            }
        )
        self.assertEqual(tree.basins[0].strahler_order, 1)
        self.assertEqual(tree.basins[1].strahler_order, 1)
        self.assertEqual(tree.basins[2].strahler_order, 2)
        self.assertEqual(len(tree.basins[0].groundwater.reservoir), 1)
        self.assertEqual(len(tree.basins[1].groundwater.reservoir), 2)
    