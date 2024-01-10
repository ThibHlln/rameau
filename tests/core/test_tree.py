import unittest
import tempfile

import numpy as np

from pygardenia.core import (
    RiverParameters, CorrectionParameters,
    ThornthwaiteReservoir, ProgressiveReservoir,
    TransferReservoir, Meteo, Parameter, Basin, Tree
)
from pygardenia.core.snow import SnowReservoir, DegreeDayParameters
from pygardenia.core.pumping import Pumping, PumpingReservoir
from pygardenia.core.groundwater import GroundwaterParameters, GroundwaterReservoir
from pygardenia.core.forecast import HalflifeCorrection, HalflifeParameter

class TestTree(unittest.TestCase):
    def setUp(self):
        ref = Parameter(value=0.3, lower=0.1, upper=0.5, opti=True, sameas=1)
        self.refs= {
            "name":"foé",
            "is_confluence":True,
            "river":RiverParameters(
                area=ref, concentration_time=ref
            ),
            "correction":CorrectionParameters(
                rainfall=ref, pet=ref
            ),
            "thornthwaite_reservoir":ThornthwaiteReservoir(
                capacity=ref
            ),
            "progressive_reservoir":ProgressiveReservoir(
                capacity=ref
            ),
            "transfer_reservoir":TransferReservoir(
                halflife=ref, runsee=ref
            ),
            "snow_reservoir":SnowReservoir(
                melting=ref, retention=ref,
                degree_day=DegreeDayParameters(
                    coefficient=ref
                )
            ),
            "pumping":Pumping(
                river=PumpingReservoir(coefficient=ref),
                groundwater=PumpingReservoir(coefficient=ref)
            ),
            "groundwater":GroundwaterParameters(
                reservoirs=[
                    GroundwaterReservoir(
                        halflife_baseflow=ref,
                        exchanges=ref
                    )
                ],
            ),
            "meteo":Meteo(
                columns=[3, 5],
                weights=[1.2, 1.3]
            ),
            "halflife_correction":HalflifeCorrection(
                river=HalflifeParameter(halflife=0.2)
            )
        }
        basin1 = Basin(**self.refs)
        self.refs = {
            'basins':[basin1],
        }

    def test_is_instance(self):
        foo = Tree(basins=[Basin()])
        self.assertIsInstance(foo, Tree)

    def test_properties_instances(self):
        instances = {
            "basins":list,
            "connection":dict
        }
        foo = Tree(**self.refs)
        for key in Tree._computed_attributes:
            with self.subTest(key):
                self.assertIsInstance(getattr(foo, key), instances[key])

    def test_properties_values(self):
        foo = Tree(**self.refs)
        self.assertEqual(foo["basins"], self.refs["basins"])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in Tree._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    Tree(**{key:DummyType()})

    def test_pickle(self):
        import pickle
        foo = Tree(**self.refs)
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)

    def test_three_basin(self):
        tree = Tree(
            basins=([
                    Basin(),
                    Basin(
                        groundwater=GroundwaterParameters(
                            reservoirs=[
                                GroundwaterReservoir(),
                                GroundwaterReservoir()
                            ]
                        )
                    ),
                    Basin()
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
            self.assertEqual(len(tree.basins[i].groundwater.reservoirs), gw_res[i])
    
    def test_three_basin_dict(self):
        tree = Tree(
            basins=dict(
                {
                    10:Basin(),
                    9:Basin(
                        groundwater=GroundwaterParameters(
                            reservoirs=[
                                GroundwaterReservoir(),
                                GroundwaterReservoir()
                            ]
                        )
                    ),
                    14:Basin()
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
            self.assertEqual(len(tree.basins[i].groundwater.reservoirs), gw_res[i])
    
    def test_to_csv(self):
        tree = Tree(
            basins=dict(
                {
                    10:Basin(name="foo"),
                    9:Basin(
                        groundwater=GroundwaterParameters(
                            reservoirs=[
                                GroundwaterReservoir(),
                                GroundwaterReservoir()
                            ]
                        )
                    ),
                    14:Basin(name='hého')
                }
            ),
            connection={
                10:14,
                9:14,
                14:0
            }
        )
        ref = (
            'Basin Downstream\n'
            '9 14\n'
            '10 14\n'
            '14 0\n'
        )


        with tempfile.TemporaryDirectory() as tmpdirname:
            fname = tmpdirname + '/foo'
            tree.to_csv(fname)
            with open(fname, 'r') as ff:
                self.assertEqual(ff.read(), ref)
    
    def test_from_csv(self):
        ref = (
            'Basin Downstream\n'
            '10 14\n'
            '9 14\n'
            '14 0'
        )
        with tempfile.TemporaryDirectory() as tmpdirname:
            fname = tmpdirname + '/foo'
            with open(fname, 'w', encoding='utf-8') as f:
                f.write(ref)
            tree = Tree.from_csv(
                fname,
                basins=dict(
                    {
                        10:Basin(),
                        9:Basin(
                            groundwater=GroundwaterParameters(
                                reservoirs=[
                                    GroundwaterReservoir(),
                                    GroundwaterReservoir()
                                ]
                            )
                        ),
                        14:Basin()
                    }
                )
            )
            strahl = [1, 1, 2]
            gw_res = [1, 2, 1]
            for i in range(3):
                self.assertEqual(tree.basins[i].strahler_order, strahl[i])
                self.assertEqual(len(tree.basins[i].groundwater.reservoirs), gw_res[i])
    
    #def test_get_parameter(self):
    #    tree = Tree(**self.keys)
    #    sr = tree.get_parameter("correction.rainfall.value", basin_id='name')
    #    self.assertAlmostEqual(sr["foo"], 1.2)

    #def test_set_parameter(self):
    #    tree = self.obj(**self.keys)
    #    tree.set_parameter("correction.rainfall.value", 3.2)
    #    self.assertAlmostEqual(tree.basins[0].correction.rainfall.value, 3.2)