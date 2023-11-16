import pygardenia as pg
import datetime
from base import BaseTestCase
import numpy as np
import pandas as pd
import unittest
import os
import shutil
import tempfile

toml_ref = """[files]
pet = "pet"
rainfall = "rainfall"
tree = "tree"
[optimization]
maxit = 250
starting-date = 1989-01-01
river-objective-function = "nse"
[basin.all]
river.weight = 5
river.area = {value=524, opti=false}
thornthwaite.capacity = {value=0, opti=true, sameas=0, lower=0.1, upper=350}
progressive.capacity = {value=180, opti=true, sameas=0, lower=0.000, upper=650}
transfer.runsee = {value=600, opti=true, sameas=0, lower=5.0, upper=9999}
transfer.halflife = {value=5, opti=true, sameas=0, lower=0.15, upper=50}
groundwater.watertable-reservoir = 1
groundwater.weight = 2
groundwater.baselevel = {value=125, opti=true}
groundwater.storage.regression = true
groundwater.storage.coefficient = {value=1, opti=true, lower=0.02, upper=50}
groundwater.1.exchanges = {value=0, opti=false, sameas=0, lower=-50, upper=50}
groundwater.1.halflife-baseflow = {value=20, opti=true, sameas=0, lower=0.1, upper=70}"""

class TestModel(BaseTestCase.BaseBasinClass):
    def setUp(self):
        inputs = pg.InputControl(
            rainfall=self.data, pet=self.data,
            riverobs=self.data, dates=self.dates,
        )
        self.obj = pg.Model
        basin_keys = {
            "river":self.river,
            "correction":self.correction,
            "thornthwaite_reservoir":self.thorn,
            "progressive_reservoir":self.prog,
            "transfer_reservoir":self.trans,
            "snow_reservoir":self.snow,
            "pumping":self.pump,
            "groundwater":self.gw,
            "meteo":self.meteo,
        }
        basin1 = pg.Basin(**basin_keys)
        basin2 = pg.Basin(**basin_keys)
        tree = pg.Tree([basin1, basin2], connection={1:2, 2:0})
        sim_opts = pg.SimulationOptions(
            name='foo',
            starting_date=datetime.datetime(2000, 1, 1),
            spinup_options=dict(
                starting_date=datetime.datetime(2000, 1, 1),
                ending_date=datetime.datetime(2000, 1, 1),
            )
        )
        self.keys = {
            'tree':tree,
            'input_control':inputs,
            'simulation_options':sim_opts
        }

    def test_run_simulation(self):
        model = pg.Model(**self.keys)
        sim = model.run_simulation()
        self.assertIsInstance(sim, pg.Simulation)
        self.assertIsInstance(sim.output_control, pg.OutputControl)
    
    def test_two_run_simulation(self):
        model = pg.Model(**self.keys)
        sim = model.run_simulation()
        sim = model.run_simulation()
        self.assertIsInstance(sim, pg.Simulation)
    
    def test_run_optimization(self):
        model = pg.Model(**self.keys)
        sim = model.run_optimization(
            maxit=2,
            starting_date=datetime.datetime(2000, 1, 1),
            ending_date=datetime.datetime(2000, 1, 2)
        )
        opt = pg.Optimization(
            maxit=2,
            starting_date=datetime.datetime(2000, 1, 1),
            ending_date=datetime.datetime(2000, 1, 2)
        )
        self.assertIsInstance(sim, pg.Simulation)
        self.assertIsInstance(sim, pg.OptiSimulation)
        self.assertIsInstance(sim.output_control, pg.OutputControl)
        self.assertIsInstance(sim.output_control.riverflow, pg.Output)
        self.assertIsInstance(sim.output_control.crit_riv[0], pg.CriteriaRiverflow)
        self.assertIsInstance(sim.output_control.crit_opti_riv[0], pg.CriteriaRiverflow)
        self.assertIsInstance(sim.output_control.crit_gw[0], pg.CriteriaGroundwater)
        self.assertIsInstance(sim.output_control.crit_opti_gw[0], pg.CriteriaGroundwater)
        self.assertEqual(sim.optimization, opt)

    def test_two_run_optimization(self):
        model = pg.Model(**self.keys)
        sim = model.run_optimization(
            maxit=2,
            starting_date=datetime.datetime(2000, 1, 1),
            ending_date=datetime.datetime(2000, 1, 2)
        )
        sim = model.run_optimization(
            maxit=2,
            starting_date=datetime.datetime(2000, 1, 1),
            ending_date=datetime.datetime(2000, 1, 2)
        )
        self.assertIsInstance(sim, pg.Simulation)

    def test_forecast_1_scope(self):
        dates = pd.date_range('1990-1-1', '2002-7-31')
        data = np.random.random(size=len(dates)*2)
        data = np.reshape(data, (len(dates), 2))
        keys = self.keys.copy()
        inputs = pg.InputControl(
            rainfall=data, pet=data,
            riverobs=data, dates=dates,
        )
        keys["input_control"] = inputs
        model = pg.Model(**keys)
        sim = model.run_forecast()
        self.assertIsInstance(sim, pg.Simulation)

    def test_run_forecast(self):
        model = pg.Model(**self.keys)
        sim = model.run_forecast(
            emission_date=datetime.datetime(2000, 1, 1),
            scope=datetime.timedelta(days=2),
            quantiles_output=True,
            norain=True
        )
        fcast = pg.ForecastOptions(
            emission_date=datetime.datetime(2000, 1, 1),
            scope=datetime.timedelta(days=2),
            quantiles_output=True,
            norain=True
        )
        self.assertIsInstance(sim, pg.Simulation)
        self.assertIsInstance(sim, pg.ForecastSimulation)
        self.assertIsInstance(sim.output_control, pg.OutputControl)
        self.assertIsInstance(sim.forecast_output_control, pg.ForecastOutputControl)
        self.assertEqual(sim.forecast_options, fcast)
    
    def test_two_run_forecast(self):
        model = pg.Model(**self.keys)
        sim = model.run_forecast(
            emission_date=datetime.datetime(2000, 1, 1),
            scope=datetime.timedelta(days=2)
        )
        sim = model.run_forecast(
            emission_date=datetime.datetime(2000, 1, 1),
            scope=datetime.timedelta(days=2)
        )
        self.assertIsInstance(sim, pg.Simulation)
    
    def test_to_toml(self):
        TOML_FILENAME = os.path.join(os.path.dirname(__file__),
            'wrappers/data/data_test_dump_to_toml.toml')
        with open(TOML_FILENAME) as f:
            ref = f.read()

        model = pg.Model(**self.keys)
        opt = pg.Optimization(
            maxit=2,
            starting_date=datetime.datetime(2000, 1, 1),
            ending_date=datetime.datetime(2000, 1, 2)
        )
        fcast = pg.ForecastOptions(
            emission_date=datetime.datetime(2000, 1, 1),
            scope=datetime.timedelta(days=2),
            norain=True
        )
        fcast.input_control.input_format = pg.InputFormat(
            starting_date=datetime.datetime(2000, 1, 1)
        )
        fcast.input_control.files = pg.Files(
            rainfall='foo'
        )
        model.forecast_options = fcast
        model.optimization = opt
        model.input_control.files = pg.Files(rainfall='foo/f o o/féo')
        with tempfile.TemporaryDirectory() as tmpdirname:
            fname = tmpdirname + '/foo'
            model.to_toml(fname)
            with open(fname) as ff:
                self.assertEqual(ff.read(), ref)
    
    def test_get_input_rainfall(self):
        model = pg.Model(**self.keys)
        df = model.get_input()
        np.testing.assert_almost_equal(df.values, self.data.data)
        np.testing.assert_equal(df.index.values, self.dates.values)

    def test_get_input_rainfall(self):
        model = pg.Model(**self.keys)
        df = model.get_input("pet")
        np.testing.assert_almost_equal(df.values, self.data.data)
        np.testing.assert_equal(df.index.values, self.dates.values)

    def test_get_input_snow(self):
        model = pg.Model(**self.keys)
        df = model.get_input("snow")
        self.assertIsInstance(df, pd.DataFrame)

class TestModelFromToml(unittest.TestCase):
    def setUp(self):
        self.tmpdirname = tempfile.mkdtemp()

    def test_from_toml(self):
        river = pg.River(
            area=dict(value=524, opti=False),
            weight=5
        )
        thorn = pg.ThornthwaiteReservoir(
            capacity=dict(value=0, opti=True, lower=0.1, upper=350)
        )
        prog = pg.ProgressiveReservoir(
            capacity=dict(value=180, opti=True, lower=0.0, upper=650)
        )
        transfer = pg.TransferReservoir(
            runsee=dict(value=600, opti=True, lower=5, upper=9999),
            halflife=dict(value=5, opti=True, lower=0.15, upper=50)
        )
        gw = pg.Groundwater(
            weight=2,
            watertable=1,
            baselevel=dict(value=125, opti=True),
            storage=pg.Storage(
                regression=True,
                coefficient=dict(value=1, opti=True, lower=0.02, upper=50)
            ),
            reservoir=[
                pg.GroundwaterReservoir(
                    halflife_baseflow=dict(value=20, opti=True, lower=0.1, upper=70),
                    exchanges=dict(value=0, opti=False, lower=-50, upper=50)
                )
            ]
        )
        basin = pg.Basin(
            river=river,
            thornthwaite_reservoir=thorn,
            progressive_reservoir=prog,
            transfer_reservoir=transfer,
            groundwater=gw
        )
        opt = pg.Optimization(
            maxit=250,
            starting_date=datetime.datetime(1989, 1, 1),
        )
        data = np.random.random((5000, 1))
        inputs = pg.InputControl(
            rainfall=pg.Input(data),
            pet=pg.Input(data)
        )
        inputs.files = pg.Files(
            rainfall='rainfall',
            pet='pet',
            tree='tree'
        )
        model_ref = pg.Model(
            tree=pg.Tree(
                basins=[basin]
            ),
            input_control=inputs
        )
        model_ref.optimization = opt
        fname = self.tmpdirname + '/rainfall'
        with open(fname , 'w') as f:
            f.write("Header\n")
            np.savetxt(f, data)
        fname = self.tmpdirname + '/pet'
        with open(fname , 'w') as f:
            f.write("Header\n")
            np.savetxt(f, data)
        fname = self.tmpdirname + '/tree'
        model_ref.tree.to_csv(fname)
        fname = self.tmpdirname + '/toml_ref.toml'
        with open(fname , 'w') as f:
            f.write(toml_ref)
        os.chdir(self.tmpdirname)
        model = pg.Model.from_toml('toml_ref.toml')
        self.assertEqual(model, model_ref)
    
    def tearDown(self):
        shutil.rmtree(self.tmpdirname, ignore_errors=True)
        os.chdir(os.path.dirname(__file__))

    
class TestModelExceptions(unittest.TestCase):
    def setUp(self):
        self.data = np.array([[1, 2, 3]]).T
        self.dates = pd.date_range("2000-1-1", "2000-1-3")
        inputs = pg.InputControl(
            rainfall=self.data, pet=self.data,
            riverobs=self.data, dates=self.dates
        )
        basin_keys = {
            "name":"foo",
        }
        basin = pg.Basin(**basin_keys)
        tree = pg.Tree([basin, basin], connection={1:2, 2:0})
        self.keys = {
            'tree':tree,
            'input_control':inputs,
        }
    
    def test_missing_columns(self):
        with self.assertRaises(RuntimeError):
            self.model = pg.Model(**self.keys)
        


