import pygardenia as pg
import datetime
from base import BaseTestCase
import numpy as np
import pandas as pd
import unittest
import os
import tempfile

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
        basin = pg.Basin(**basin_keys)
        tree = pg.Tree([basin, basin], connection={1:2, 2:0})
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
    
    # TO DO : test_from_toml
    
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
        


