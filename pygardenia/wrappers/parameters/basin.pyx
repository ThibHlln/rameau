from libc.stdlib cimport malloc, free
import numpy as np
cimport numpy as np
from numpy cimport ndarray

from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.parameters.river cimport River
from pygardenia.wrappers.parameters.correction cimport Correction
from pygardenia.wrappers.parameters.surface.thornthwaite_reservoir cimport ThornthwaiteReservoir
from pygardenia.wrappers.parameters.surface.progressive_reservoir cimport ProgressiveReservoir
from pygardenia.wrappers.parameters.transfer_reservoir cimport TransferReservoir
from pygardenia.wrappers.parameters.snow.snow_reservoir cimport SnowReservoir
from pygardenia.wrappers.parameters.pumping.pumping cimport Pumping
from pygardenia.wrappers.parameters.groundwater.groundwater cimport Groundwater
from pygardenia.wrappers.parameters.groundwater.groundwater_reservoir cimport GroundwaterReservoir
from pygardenia.wrappers.parameters.meteo cimport Meteo
from pygardenia.wrappers.parameters.forecast.forecast_parameters cimport ForecastParameters
cimport pygardenia.wrappers.parameters.basin as wrapper
from pygardenia.wrappers._utils import _build_type, _check_bool, _check_str


cdef class Basin(_BaseWrapperClass):
    __slots__ = (
        "name", "is_source", "is_confluence", "river",
        "correction", "thornthwaite_reservoir",
        "progressive_reservoir", "transfer_reservoir",
        "snow_reservoir", "pumping", "groundwater",
        "meteo", "forecast_parameters", 
        "strahler_order", "id_basin", 
        "_ibasin", "id_downstream", "_iupstream",
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.basin_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.basin_dealloc(&self._ptr)

    def __init__(
            self,
            name=None,
            is_confluence=None,
            river=None,
            correction=None,
            thornthwaite_reservoir=None,
            progressive_reservoir=None,
            transfer_reservoir=None,
            snow_reservoir=None,
            pumping=None,
            groundwater=None,
            meteo=None,
            forecast_parameters=None,
        ):

        if name is not None:
            _check_str(name)
            self.name = name
        else:
            self.name = ''
        if is_confluence is not None:
            _check_bool(is_confluence)
            self.is_confluence = is_confluence
        if river is not None:
            self.river = _build_type(river, River)
        if correction is not None:
            self.correction = _build_type(correction, Correction)
        if thornthwaite_reservoir is not None:
            self.thornthwaite_reservoir = _build_type(
                thornthwaite_reservoir, ThornthwaiteReservoir
            )
        if progressive_reservoir is not None:
            self.progressive_reservoir = _build_type(
                progressive_reservoir, ProgressiveReservoir
            )
        if transfer_reservoir is not None:
            self.transfer_reservoir = _build_type(
                transfer_reservoir, TransferReservoir
            )
        if snow_reservoir is not None:
            self.snow_reservoir = _build_type(
                snow_reservoir, SnowReservoir
            )
        if pumping is not None:
            self.pumping = _build_type(
                pumping, Pumping
            )
        if groundwater is not None:
            self.groundwater = _build_type(
                groundwater, Groundwater
            )
        else:
            self.groundwater = Groundwater(
                reservoir=[GroundwaterReservoir()]
            )
        if meteo is not None:
            self.meteo = _build_type(
                meteo, Meteo
            )

        if forecast_parameters is not None:
            self.forecast_parameters = _build_type(
                forecast_parameters, ForecastParameters
            )
            
    @staticmethod
    cdef Basin _no_alloc():
        cdef Basin wrapper = Basin.__new__(Basin, _alloc=False)
        return wrapper
    
    @property
    def river(self):
        var = River._no_alloc()
        wrapper.basin_get_river(&self._ptr, &var._ptr)
        return var

    @river.setter
    def river(self, River var):
        wrapper.basin_set_river(&self._ptr, &var._ptr)

    @property
    def forecast_parameters(self):
        var = ForecastParameters._no_alloc()
        wrapper.basin_get_forecast_parameters(&self._ptr, &var._ptr)
        return var

    @forecast_parameters.setter
    def forecast_parameters(self, ForecastParameters var):
        wrapper.basin_set_forecast_parameters(&self._ptr, &var._ptr)
    
    @property
    def correction(self):
        var = Correction._no_alloc()
        wrapper.basin_get_correction(&self._ptr, &var._ptr)
        return var

    @correction.setter
    def correction(self, Correction var):
        wrapper.basin_set_correction(&self._ptr, &var._ptr)

    @property
    def thornthwaite_reservoir(self):
        var = ThornthwaiteReservoir._no_alloc()
        wrapper.basin_get_thornthwaite_reservoir(&self._ptr, &var._ptr)
        return var

    @thornthwaite_reservoir.setter
    def thornthwaite_reservoir(self, ThornthwaiteReservoir var):
        wrapper.basin_set_thornthwaite_reservoir(&self._ptr, &var._ptr)

    @property
    def progressive_reservoir(self):
        var = ProgressiveReservoir._no_alloc()
        wrapper.basin_get_progressive_reservoir(&self._ptr, &var._ptr)
        return var

    @progressive_reservoir.setter
    def progressive_reservoir(self, ProgressiveReservoir var):
        wrapper.basin_set_progressive_reservoir(&self._ptr, &var._ptr)

    @property
    def transfer_reservoir(self):
        var = TransferReservoir._no_alloc()
        wrapper.basin_get_transfer_reservoir(&self._ptr, &var._ptr)
        return var

    @transfer_reservoir.setter
    def transfer_reservoir(self, TransferReservoir var):
        wrapper.basin_set_transfer_reservoir(&self._ptr, &var._ptr)

    @property
    def snow_reservoir(self):
        var = SnowReservoir._no_alloc()
        wrapper.basin_get_snow_reservoir(&self._ptr, &var._ptr)
        return var

    @snow_reservoir.setter
    def snow_reservoir(self, SnowReservoir var):
        wrapper.basin_set_snow_reservoir(&self._ptr, &var._ptr)

    @property
    def pumping(self):
        var = Pumping._no_alloc()
        wrapper.basin_get_pumping(&self._ptr, &var._ptr)
        return var

    @pumping.setter
    def pumping(self, Pumping var):
        wrapper.basin_set_pumping(&self._ptr, &var._ptr)

    @property
    def groundwater(self):
        var = Groundwater._no_alloc()
        wrapper.basin_get_groundwater(&self._ptr, &var._ptr)
        return var

    @groundwater.setter
    def groundwater(self, Groundwater var):
        wrapper.basin_set_groundwater(&self._ptr, &var._ptr)

    @property
    def meteo(self):
        var = Meteo._no_alloc()
        wrapper.basin_get_meteo(&self._ptr, &var._ptr)
        return var

    @meteo.setter
    def meteo(self, Meteo var):
        wrapper.basin_set_meteo(&self._ptr, &var._ptr)

    @property
    def name(self):
        cdef int d
        wrapper.basin_get_name_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        wrapper.basin_get_name(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        free(var)
        return py_string.decode("utf-8")
    
    @name.setter
    def name(self, str var):
        bvar = var.encode("utf-8")
        cdef char* cvar
        cvar = bvar
        cdef int d = len(cvar)
        wrapper.basin_set_name(&self._ptr, cvar, &d)

    @property
    def meteo(self):
        var = Meteo._no_alloc()
        wrapper.basin_get_meteo(&self._ptr, &var._ptr)
        return var

    @meteo.setter
    def meteo(self, Meteo var):
        wrapper.basin_set_meteo(&self._ptr, &var._ptr)

    @property
    def is_confluence(self):
        cdef bint val
        wrapper.basin_get_is_confluence(&self._ptr, &val)
        return val

    @is_confluence.setter
    def is_confluence(self, bint var):
        wrapper.basin_set_is_confluence(&self._ptr, &var)

    @property
    def is_source(self):
        cdef bint val
        wrapper.basin_get_is_source(&self._ptr, &val)
        return val

    @is_source.setter
    def is_source(self, bint var):
        wrapper.basin_set_is_source(&self._ptr, &var)

    @property
    def strahler_order(self):
        cdef int val
        wrapper.basin_get_strahler_order(&self._ptr, &val)
        return val

    @strahler_order.setter
    def strahler_order(self, int var):
        wrapper.basin_set_strahler_order(&self._ptr, &var)

    @property
    def id_basin(self):
        cdef int val
        wrapper.basin_get_id_basin(&self._ptr, &val)
        return val

    @id_basin.setter
    def id_basin(self, int var):
        wrapper.basin_set_id_basin(&self._ptr, &var)

    @property
    def _ibasin(self):
        cdef int val
        wrapper.basin_get_ibasin(&self._ptr, &val)
        return val

    @_ibasin.setter
    def _ibasin(self, int var):
        wrapper.basin_set_ibasin(&self._ptr, &var)

    @property
    def id_downstream(self):
        cdef int val
        wrapper.basin_get_id_downstream(&self._ptr, &val)
        return val

    @id_downstream.setter
    def id_downstream(self, int var):
        wrapper.basin_set_id_downstream(&self._ptr, &var)

    @property
    def _iupstream(self):
        cdef int d
        cdef bint alloc
        wrapper.basin_get_iupstream_size(&self._ptr, &d, &alloc)
        cdef ndarray var = np.empty((d, ), dtype=np.int32)
        if alloc:
            wrapper.basin_get_iupstream(&self._ptr, <int *>var.data, &d)
        return np.array(var).astype(np.int32)

    @_iupstream.setter
    def _iupstream(self, ndarray[int, ndim=1] val):
        cdef int d
        d = val.shape[0]
        if d > 0:
            wrapper.basin_set_iupstream(&self._ptr, <int *> val.data, &d)