import pygardenia.core as pg
import numpy as np
import unittest
import os

class TestOptimizationTouques(unittest.TestCase):
    def setUp(self):
        rep = os.path.join(os.path.dirname(__file__),
            'data')
        os.chdir(rep)
        self.model = pg.Model.from_toml("touques.toml")

    def test_is_confluence(self):
        self.model.tree.watersheds[2].is_confluence = True
        sim = self.model.run_simulation()
        riverflow = sim.get_output()
        pump = self.model.get_input("riverpumping")
        data = riverflow.iloc[:, [0, 1]].sum(axis=1) + pump.iloc[:,2].values
        np.testing.assert_array_equal(data.values, riverflow.iloc[:, 2].values)
    
    def test_is_confluence_no_pumping(self):
        self.model.tree.watersheds[2].is_confluence = True
        for wat in self.model.tree.watersheds:
            wat.pumping.river.coefficient.value = 0.0
        sim = self.model.run_simulation()
        riverflow = sim.get_output()
        data = riverflow.iloc[:, [0, 1]].sum(axis=1)
        np.testing.assert_array_equal(data.values, riverflow.iloc[:, 2].values)

    def test_opti_strahler(self):
        sim = self.model.run_optimization(
            method="strahler",
            maxit=5,
            river_objective_function='nse'
        )
        scores = sim.get_opti_metrics()
        self.assertGreater(scores.loc['nse', :].mean(), 0.62)
    
    def test_opti_all(self):
        sim = self.model.run_optimization(
            method="all",
            maxit=25,
            river_objective_function='nse'
        )
        scores = sim.get_opti_metrics()
        self.assertGreater(scores.loc['nse', :].mean(), 0.62)

    def test_opti_all_is_confluence(self):
        self.model.tree.watersheds[2].is_confluence = True
        sim = self.model.run_optimization(
            method="all",
            maxit=25,
            river_objective_function='nse'
        )
        val1 = self.model.tree.watersheds[2].transfer_reservoir.runsee.value
        val2 = sim.tree.watersheds[2].transfer_reservoir.runsee.value
        self.assertEqual(val1, val2)

    def test_opti_selected_watersheds(self):
        for l in [[1, 2], [3]]:
            sim = self.model.run_optimization(
                method="all",
                maxit=5,
                river_objective_function='nse',
                selected_watersheds=l
            )
            self.model.tree = sim.tree
        scores = sim.get_opti_metrics()
        self.assertGreater(scores.loc['nse', :].mean(), 0.62)
    
    def tearDown(self):
        os.chdir(os.path.dirname(__file__))


class TestForecastTouques(unittest.TestCase):
    def setUp(self):
        rep = os.path.join(os.path.dirname(__file__),
            'data')
        os.chdir(rep)
        self.model = pg.Model.from_toml("touques.toml")
    
    def test_halflife(self):
        import datetime
        import pylab as plt
        sim = self.model.run_optimization(
            method="all",
            maxit=650,
            river_objective_function='nse'
        )
        self.model.tree = sim.tree
        edate = datetime.datetime(2021, 12, 31)
        self.model.tree.watersheds[0].forecast_correction.river.halflife = 5
        self.model.tree.watersheds[1].forecast_correction.river.halflife = 6
        self.model.tree.watersheds[2].forecast_correction.river.halflife = 7
        sim = self.model.run_forecast(
            scope=datetime.timedelta(days=90),
            emission_date=edate,
            year_members=[2021],
            correction='halflife'
        )
        riv_obs = self.model.get_input("riverobs")

        # Get forecast groundwater flow
        hist = sim.get_output("riverflow")
        fore = sim.get_forecast_output("riverflow")

        # Plot the spaghettis
        s = datetime.datetime(2021, 11, 1)
        e = hist.index[-1] + sim.forecast_settings.scope

        fig, ax = plt.subplots(3, 1, figsize=(10, 8))
        for i, obs in enumerate(hist.columns):
            riv_obs.loc[s:e, obs].plot(ax=ax[i])
            hist.loc[s:e, obs].plot(ax=ax[i])
            fore.loc[s:e, (slice(None), slice(obs, obs, None))].plot(ax=ax[i], legend=False)
            ax[i].grid()
        fig.tight_layout()
        plt.show()

#    def test_kalman(self):
#        import datetime
#        import pylab as plt
#        sim = self.model.run_optimization(
#            method="all",
#            maxit=650,
#            river_objective_function='nse'
#        )
#        self.model.tree = sim.tree
#        # Run a forecast
#        for w in self.model.tree.watersheds:
#            w.forecast_correction.da_priority = 'watertable'
#            w.forecast_correction.river.kalman_date = datetime.datetime(2021, 1, 1)
#            w.forecast_correction.groundwater.kalman_date = datetime.datetime(2021, 1, 1)
#        edate = datetime.datetime(2021, 12, 31)
#        sim_for = self.model.run_forecast(
#            scope=datetime.timedelta(days=90),
#            emission_date=edate,
#            year_members=[2021],
#            #correction='enkf'
#        )
#        sim_for2 = self.model.run_forecast(
#            scope=datetime.timedelta(days=90),
#            emission_date=edate,
#            year_members=[2021],
#            correction='enkf'
#        )
#        riv_obs = self.model.get_input("groundwaterobs")
#        hist = sim_for2.get_output("watertable")
#
#        # Get forecast groundwater flow
#        fore = sim_for.get_forecast_output("watertable")
#        fore2 = sim_for2.get_forecast_output("watertable")
#
#        # Plot the spaghettis
#        s = datetime.datetime(2021, 11, 1)
#        e = hist.index[-1] + sim_for.forecast_settings.scope
#
#        fig, ax = plt.subplots(3, 1, figsize=(10, 8))
#        for i, obs in enumerate(hist.columns):
#            riv_obs.loc[s:e, obs].plot(ax=ax[i])
#            hist.loc[s:e, obs].plot(ax=ax[i])
#            fore.loc[s:e, (slice(None), slice(obs, obs, None))].plot(ax=ax[i], legend=False)
#            fore2.loc[s:e, (slice(None), slice(obs, obs, None))].plot(ax=ax[i], legend=False)
#            ax[i].grid()
#        fig.tight_layout()
#        plt.show()
#
    def tearDown(self):
        os.chdir(os.path.dirname(__file__))
