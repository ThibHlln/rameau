import unittest
import numpy as np
import matplotlib.pyplot as plt
import os
import datetime
import pygardenia

doc = {
    "optimization": {
        "maxit": 10,
        "starting-date": datetime.datetime(1989, 1, 1),
    },
    "files": {
        "evapotranspiration":"etp_moy_9_stat_selle_1985_2003.prn",
        "rainfall": "pluv_moy_9_stat_selle_1985_2003.prn",
        "tree": "selle_et_morvillers.csv",
        "river-observation": "debit_selle_plachy_1985_2003.prn",
        "groundwater-observation": "niv_morvillers_00608X0028_1985_2003.prn"
    },
    "basin": {
        "all": {
            "river" : {
                "weight": 1,
                "area": dict(value=524),
                "concentration-time": dict(value=0, opti=True, lower=0.1, upper=45),
                "propagation-time": dict(value=0, opti=False),
            },
            "thornthwaite" : {
                "capacity": dict(value=0, opti=True, lower=0.1, upper=350)
            },
            "progressive" : {
                "capacity": dict(value=180, opti=True, lower=0.1, upper=650)
            },
            "transfer" : {
                "runoff-seepage": dict(value=600, opti=True, lower=5, upper=9999),
                "halflife-seepage": dict(value=5, opti=True, lower=0.15, upper=50),
            },
            "groundwater" : {
                "watertable-reservoir": 1,
                "weight" : 1,
                "baselevel" : dict(value=125, opti=True),
                "storage" : {
                    "regression": True,
                    "coefficient": dict(value=1, opti=True, lower=0.02, upper=50)
                },
            "1": {
                "halflife-baseflow": dict(value=20, opti=True, lower=0.1, upper=70),
            }
            }
        }
    }
}


TOML_FILENAME = os.path.join(os.path.dirname(__file__),
    'data/selle_morvillers/selle_morvillers.toml')
    # Only for the test

class TestWrapperModel(unittest.TestCase):
    def setUp(self):
        self.toml = doc
        self.cwd = os.getcwd()
        os.chdir(os.path.dirname(TOML_FILENAME))

    def test_create_model(self):
        try:
            model = pygardenia.create_model(self.toml)
        except (RuntimeError, ValueError) as err:
            self.fail(str(err))

    def test_two_create_model(self):
        try:
            model = pygardenia.create_model(self.toml)
            model = pygardenia.create_model(self.toml)
        except (RuntimeError, ValueError) as err:
            self.fail(str(err))
    
    def test_init_model(self):
        model = pygardenia.create_model(self.toml)
        try:
            model.init_model()
        except RuntimeError as err:
            self.fail(str(err))

    def test_two_init_model(self):
        model = pygardenia.create_model(self.toml)
        try:
            model.init_model()
            model.init_model()
        except RuntimeError as err:
            self.fail(str(err))

    def test_multiple_call(self):
        model = pygardenia.create_model(self.toml)
        model.init_model()
        try:
            model.optimize_model()
            model.run_model()
            model.forecast_model()
        except RuntimeError as err:
            self.fail(str(err))

    def test_optimize_model(self):
        model = pygardenia.create_model(self.toml)
        model.init_model()
        try:
            model.optimize_model()
        except RuntimeError as err:
            self.fail(str(err))

    def test_two_optimize_model(self):
        model = pygardenia.create_model(self.toml)
        model.init_model()
        try:
            model.optimize_model()
            model.optimize_model()
        except RuntimeError as err:
            self.fail(str(err))

    def test_run_model(self):
        model = pygardenia.create_model(self.toml)
        model.init_model()
        try:
            model.run_model()
        except RuntimeError as err:
            self.fail(str(err))

    def test_two_run_model(self):
        model = pygardenia.create_model(self.toml)
        model.init_model()
        try:
            model.run_model()
            model.run_model()
        except RuntimeError as err:
            self.fail(str(err))

    
    def test_get_outputs(self):
        model = pygardenia.create_model(self.toml)
        try:
            oc = model.get_outputs()
            _ = oc.dates
            _ = oc.riverflow.data
            _ = oc.watertable.data
        except RuntimeError as err:
            self.fail(str(err))
    
    def tearDown(self):
        os.chdir(self.cwd)

class TestWrapperForecast(unittest.TestCase):
    def setUp(self):
        self.toml = doc
        self.toml["forecast"] = {}
        self.toml["forecast"]["scope"] = dict(days=30)
        self.toml["forecast"]["emission-date"] = datetime.datetime(1988, 1, 1)
        self.toml["forecast"]["year-members"] = [1985, 1986, 1987]
        self.cwd = os.getcwd()
        os.chdir(os.path.dirname(TOML_FILENAME))

    def test_forecast_model(self):
        model = pygardenia.create_model(self.toml)
        model.init_model()
        try:
            model.forecast_model()
        except RuntimeError as err:
            self.fail(str(err))

    def test_two_forecast_model(self):
        model = pygardenia.create_model(self.toml)
        model.init_model()
        try:
            model.forecast_model()
            model.forecast_model()
        except RuntimeError as err:
            self.fail(str(err))

    def test_forecast_outputs(self):
        model = pygardenia.create_model(self.toml)
        model.init_model()
        model.forecast_model()
        try:
            oc = model.get_outputs_forecast()
            _ = oc.forecast_results[:, :, :, 1]
        except RuntimeError as err:
            self.fail(str(err))

    def tearDown(self):
        os.chdir(self.cwd)

class TestExceptions(unittest.TestCase):
    def test_read_empty_string(self):
        model = pygardenia.core.Model()
        with self.assertRaises(RuntimeError):
            model.read('')

    def test_read_empty_list(self):
        model = pygardenia.core.Model()
        with self.assertRaises(ValueError):
            model.read([])

    def test_two_consecutive_read(self):
        model = pygardenia.core.Model()
        with self.assertRaises(RuntimeError):
            model.read(TOML_FILENAME)
            model.read(TOML_FILENAME)

    def test_no_init_optimize(self):
        model = pygardenia.core.Model()
        with self.assertRaises(RuntimeError):
            model.optimize_model()

    def test_no_init_forecast(self):
        model = pygardenia.core.Model()
        with self.assertRaises(RuntimeError):
            model.forecast_model()

    def test_no_init_run(self):
        model = pygardenia.core.Model()
        with self.assertRaises(RuntimeError):
            model.run_model()
