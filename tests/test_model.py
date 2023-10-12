import pygardenia as pg
import pandas as pd
import unittest
import datetime

class BaseClass(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rainfall = pd.read_csv(
            "pygardenia/tests/data/selle_morvillers/pluv_moy_9_stat_selle_1985_2003.prn",
            sep="\t",
            parse_dates=True,
            dayfirst=True,
            index_col=0
        )
        cls.pet = pd.read_csv(
            "pygardenia/tests/data/selle_morvillers/etp_moy_9_stat_selle_1985_2003.prn",
            sep="\t",
            parse_dates=True,
            dayfirst=True,
            index_col=0
        )
        cls.niv = pd.read_csv(
            "pygardenia/tests/data/selle_morvillers/niv_morvillers_00608X0028_1985_2003.prn",
            sep="\t",
            parse_dates=True,
            dayfirst=True,
            index_col=0
        )
        cls.deb = pd.read_csv(
            "pygardenia/tests/data/selle_morvillers/debit_selle_plachy_1985_2003.prn",
            sep="\t",
            parse_dates=True,
            dayfirst=True,
            index_col=0
        )
        cls.basin = {
            "river" : {
                "weight": 1,
                "area": dict(value=524),
                "concentration": dict(value=0, opti=True, lower=0.1, upper=45),
                "propagation": dict(value=0, opti=False),
            },
            "thornthwaite_reservoir" : {
                "capacity": dict(value=0, opti=True, lower=0.1, upper=350)
            },
            "progressive_reservoir" : {
                "capacity": dict(value=180, opti=True, lower=0.1, upper=650)
            },
            "transfer_reservoir" : {
                "runsee": dict(value=600, opti=True, lower=5, upper=9999),
                "halflife": dict(value=5, opti=True, lower=0.15, upper=50),
            },
            "groundwater" : {
                "watertable": 1,
                "weight" : 1,
                "baselevel" : dict(value=125, opti=True),
                "storage" : {
                    "regression": True,
                    "coefficient": dict(value=1, opti=True, lower=0.02, upper=50)
                },
                "reservoir":[
                    {
                        "halflife_baseflow": dict(value=20, opti=True, lower=0.1, upper=70),
                    }
                ]
            }
        }

class TestModel(BaseClass):
    def test_simulation(self):
        inputs = pg.InputControl(
            rainfall=self.rainfall, pet=self.pet,
            groundwaterobs=self.niv, riverobs=self.deb
        )
        tree = pg.Tree(
            basins=[self.basin],
        )
        model = pg.Model(
            input_control=inputs,
            tree=tree
        )
        sim = model.run_simulation("selle_morvillers")
        oc = sim.output_control
        self.assertGreaterEqual(oc.crit_riv[0].nash, 0.63)
        self.assertEqual(sim.name, "selle_morvillers")
    
    def test_optimization(self):
        inputs = pg.InputControl(
            rainfall=self.rainfall, pet=self.pet,
            groundwaterobs=self.niv, riverobs=self.deb
        )
        tree = pg.Tree(
            basins=[self.basin],
        )
        model = pg.Model(
            input_control=inputs,
            tree=tree,
            opt=dict(
                maxit=200,
                starting_date=datetime.datetime(
                    1985, 1, 1
                )
            )
        )
        sim = model.run_optimization("selle_morvillers")
        oc = sim.output_control
        self.assertGreaterEqual(oc.crit_opti_riv[0].nash, 0.7)
        self.assertGreaterEqual(oc.crit_opti_gw[0].nash, 0.7)

    def test_forecast(self):
        inputs = pg.InputControl(
            rainfall=self.rainfall, pet=self.pet,
            groundwaterobs=self.niv, riverobs=self.deb
        )
        tree = pg.Tree(
            basins=[self.basin],
        )
        model = pg.Model(
            input_control=inputs,
            tree=tree,
            forecast_options=dict(
                scope=datetime.timedelta(2)
            )
        )
        sim = model.run_forecast("selle_morvillers")
        oc = sim.output_control
        self.assertEqual(oc.forecast_results.shape, (2, 1, 18, 2))

    def test_input_control(self):
        inputs = pg.InputControl(
            rainfall=self.rainfall, pet=self.pet,
        )
        tree = pg.Tree(
            basins=[self.basin],
        )
        model = pg.Model(
            input_control=inputs,
            tree=tree,
        )
        model.input_control.rainfall
        self.assertEqual(model.input_control.rainfall.data.shape, (6786, 1))

    #def test_dump_to_toml(self):
    #    inputs = pg.InputControl(
    #        rainfall=self.rainfall, pet=self.pet,
    #        groundwaterobs=self.niv, riverobs=self.deb
    #    )
    #    tree = pg.Tree(
    #        basins=[self.basin],
    #    )
    #    model = pg.Model(
    #        input_control=inputs,
    #        tree=tree,
    #        forecast=dict(
    #            scope=datetime.timedelta(2)
    #        )
    #    )
    #    model.dump_to_toml('toto.toml', 'toto', model.tree)

