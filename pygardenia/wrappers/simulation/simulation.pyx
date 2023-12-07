import numpy as np
cimport numpy as np
import pandas as pd
from collections import defaultdict

from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.parameters.tree cimport Tree
from pygardenia.wrappers.parameters.forecast_options cimport ForecastOptions
from pygardenia.wrappers.parameters.optimization_options cimport OptimizationOptions
from pygardenia.wrappers.io.output_control cimport OutputControl
from pygardenia.wrappers.forecast.forecast_output_control cimport ForecastOutputControl
cimport pygardenia.wrappers.simulation.simulation as wrapper

cdef class Simulation(_BaseWrapperClass):
    __slots__ = (
        "tree", "output_control"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.simulation_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.simulation_dealloc(&self._ptr)
        
    @staticmethod
    cdef Simulation _no_alloc():
        cdef Simulation wrapper = Simulation.__new__(Simulation, _alloc=False)
        return wrapper

    @property
    def tree(self):
        var = Tree._no_alloc()
        wrapper.simulation_get_basin_tree(&self._ptr, &var._ptr)
        return var
    
    @property
    def output_control(self):
        var = OutputControl._no_alloc()
        wrapper.simulation_get_output_control(&self._ptr, &var._ptr)
        return var
    
    def get_output(self, variable='riverflow', basin_id='id'):
        if variable == 'riverflow':
            return self._get_data(self.output_control.riverflow.data, basin_id)
        elif variable == 'watertable':
            return self._get_data(self.output_control.watertable.data, basin_id)
        else:
            raise ValueError(
                f'Value {variable} for keyword variable not allowed.'
            )
    
    def get_scores(self, variable='riverflow', basin_id='id'):
        if variable == 'riverflow':
            return self._get_scores(self.output_control.crit_riv, basin_id)
        elif variable == 'watertable':
            return self._get_scores(self.output_control.crit_gw, basin_id)
        else:
            raise ValueError(
                f'Value {variable} for keyword variable not allowed.'
            )

    def _get_scores(self, scores, basin_id):
        if len(scores) > 0:
            data = defaultdict(lambda :[])
            index = self._check_basin_id(basin_id)
            keys = scores[0].__slots__
            for i in range(self.tree.nbasin):
                for key in keys:
                    data[key].append(getattr(scores[i], key))
            df = pd.DataFrame(data, index=index)
            df.index.name = 'basin'
            df.columns.name = 'scores'
            df = df.where(df != 1e+20, np.nan)
            return df

    def _get_data(self, data, basin_id):
        columns = self._check_basin_id(basin_id)
        if np.size(data) == 0:
            return pd.DataFrame()
        df = pd.DataFrame(
            data, index=self.output_control.dates, columns=columns
        )
        df.index.name = "date"
        df.columns.name = "basin"
        return df

    def _check_basin_id(self, basin_id):
        if basin_id == 'id':
            columns = [self.tree.basins[i].id_basin for i in range(self.tree.nbasin)]
        elif basin_id == 'name':
            columns = [self.tree.basins[i].name for i in range(self.tree.nbasin)]
        else:
            raise ValueError(
                f'Value {basin_id} for keyword basin_id not allowed.'
            )
        return columns

cdef class OptiSimulation(Simulation):
    __slots__ = (
        "name", "tree", "output_control", "optimization_options"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.opti_simulation_alloc(&self._ptr)

    @staticmethod
    cdef OptiSimulation _no_alloc():
        cdef OptiSimulation wrapper = OptiSimulation.__new__(OptiSimulation, _alloc=False)
        return wrapper
    
    @property
    def optimization_options(self):
        var = OptimizationOptions._no_alloc()
        wrapper.opti_simulation_get_optimization_options(&self._ptr, &var._ptr)
        return var

    def get_opti_scores(self, variable='riverflow', basin_id='id'):
        if variable == 'riverflow':
            return self._get_scores(self.output_control.crit_opti_riv, basin_id)
        elif variable == 'watertable':
            return self._get_scores(self.output_control.crit_opti_gw, basin_id)
        else:
            raise ValueError(
                f'Value {variable} for keyword variable not allowed.'
            )


cdef class ForecastSimulation(OptiSimulation):
    __slots__ = (
        "name", "tree", "output_control",
        "optimization_options", "forecast_options",
        "forecast_output_control"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.forecast_simulation_alloc(&self._ptr)

    @staticmethod
    cdef ForecastSimulation _no_alloc():
        cdef ForecastSimulation wrapper = ForecastSimulation.__new__(ForecastSimulation, _alloc=False)
        return wrapper

    @property
    def forecast_output_control(self):
        var = ForecastOutputControl._no_alloc()
        wrapper.forecast_simulation_get_forecast_output_control(&self._ptr, &var._ptr)
        return var

    @property
    def forecast_options(self):
        var = ForecastOptions._no_alloc()
        wrapper.forecast_simulation_get_forecast_options(&self._ptr, &var._ptr)
        return var
    
    def get_forecast_output(self, variable='riverflow', basin_id='id'):
        columns = self._check_basin_id(basin_id)
        df2 = {}
        j = 0
        for i, data in enumerate(self.forecast_output_control.riverflow):
            df = pd.DataFrame(
                data.data,
                index=self.forecast_output_control.dates,
                columns=columns
            )
            df.index.name = "date"
            df.columns.name = "basin"
            if self.forecast_options.norain and i == 0:
                df2['norain'] = df
            else:
                if self.forecast_options.quantiles_output:
                    df2[f'{self.forecast_options.quantiles[j]}%'] = df
                else:
                    df2[self.forecast_options.year_members[j]] = df
                j = j + 1
        if df2:
            df2 = pd.concat(df2, axis=1, names=['member'])
            return df2
        else:
            return pd.DataFrame()

    def get_output(self, variable='riverflow', basin_id='id'):
        emission_date = self.forecast_options.emission_date
        if variable == 'riverflow':
            data = self._get_data(self.output_control.riverflow.data, basin_id)
            return data.loc[:emission_date]
        elif variable == 'watertable':
            data = self._get_data(self.output_control.watertable.data, basin_id)
            return data.loc[:emission_date]
        else:
            raise ValueError(
                f'Value {variable} for keyword variable not allowed.'
            )
    