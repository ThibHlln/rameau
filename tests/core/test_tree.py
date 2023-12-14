import pygardenia.core as pg
import numpy as np
from base import BaseTestCase
import tempfile

class TestTree(BaseTestCase.BaseBasinClass):
    def setUp(self):
        basin_keys = {
            "name":"foo",
            "is_confluence":True,
            "river":self.river,
            "correction":self.correction,
            "thornthwaite_reservoir":self.thorn,
            "progressive_reservoir":self.prog,
            "transfer_reservoir":self.trans,
            "transfer_reservoir":self.trans,
            "snow_reservoir":self.snow,
            "pumping":self.pump,
            "groundwater":self.gw,
            "meteo":self.meteo,
        }
        basin = pg.Basin(**basin_keys)
        basin.id_basin = 1
        basin._ibasin = 1
        basin.id_downstream = 0
        basin.is_source = True
        self.keys = {
            'basins':np.array([basin]),
        }
        self.obj = pg.Tree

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
        strahl = [1, 1, 2]
        gw_res = [1, 2, 1]
        for i in range(3):
            self.assertEqual(tree.basins[i].strahler_order, strahl[i])
            self.assertEqual(len(tree.basins[i].groundwater.reservoir), gw_res[i])
    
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
        strahl = [1, 1, 2]
        gw_res = [1, 2, 1]
        for i in range(3):
            self.assertEqual(tree.basins[i].strahler_order, strahl[i])
            self.assertEqual(len(tree.basins[i].groundwater.reservoir), gw_res[i])
    
    def test_to_csv(self):
        tree = pg.Tree(
            basins=dict(
                {
                    10:pg.Basin(name="foo"),
                    9:pg.Basin(
                        groundwater=pg.Groundwater(
                            reservoir=[
                                pg.GroundwaterReservoir(),
                                pg.GroundwaterReservoir()
                            ]
                        )
                    ),
                    14:pg.Basin(name='hého')
                }
            ),
            connection={
                10:14,
                9:14,
                14:0
            }
        )
        ref = (
            'Basin Upstream Confluence Name\n'
            '10 14 0 "foo"\n'
            '9 14 0 ""\n'
            '14 0 0 "hého"'
        )


        with tempfile.TemporaryDirectory() as tmpdirname:
            fname = tmpdirname + '/foo'
            tree.to_csv(fname)
            with open(fname, 'r') as ff:
                self.assertEqual(ff.read(), ref)
    
    def test_from_csv(self):
        ref = (
            'Basin Upstream Confluence Name\n'
            '10 14 0 "foo"\n'
            '9 14 0 ""\n'
            '14 0 0 "hého"'
        )
        with tempfile.TemporaryDirectory() as tmpdirname:
            fname = tmpdirname + '/foo'
            with open(fname, 'w', encoding='utf-8') as f:
                f.write(ref)
            tree = pg.Tree.from_csv(
                fname,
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
                )
            )
            strahl = [1, 1, 2]
            gw_res = [1, 2, 1]
            for i in range(3):
                self.assertEqual(tree.basins[i].strahler_order, strahl[i])
                self.assertEqual(len(tree.basins[i].groundwater.reservoir), gw_res[i])
    
    def test_get_parameter(self):
        tree = self.obj(**self.keys)
        sr = tree.get_parameter("correction.rainfall.value", basin_id='name')
        self.assertAlmostEqual(sr["foo"], 1.2)

    def test_set_parameter(self):
        tree = self.obj(**self.keys)
        tree.set_parameter("correction.rainfall.value", 3.2)
        self.assertAlmostEqual(tree.basins[0].correction.rainfall.value, 3.2)