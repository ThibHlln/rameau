from pygardenia.wrappers.river cimport River
from pygardenia.wrappers.correction cimport Correction
from pygardenia.wrappers.thorn_res cimport ThornthwaiteReservoir
from pygardenia.wrappers.prog_res cimport ProgressiveReservoir
from pygardenia.wrappers.transfer_res cimport TransferReservoir
from pygardenia.wrappers.snow_res cimport SnowReservoir
from pygardenia.wrappers.pumping cimport Pumping
from pygardenia.wrappers.groundwater cimport Groundwater
from pygardenia.wrappers.meteo cimport Meteo
import pygardenia as pg
from pygardenia.wrappers.utils import (
    convert_cytopy_correction,
    convert_cytopy_groundwater,
    convert_cytopy_meteo,
    convert_cytopy_progressive_reservoir,
    convert_cytopy_pumping,
    convert_cytopy_river,
    convert_cytopy_snow_reservoir,
    convert_cytopy_thornthwaite_reservoir,
    convert_cytopy_transfer_reservoir,
)
from libc.stdlib cimport malloc, free

cdef class Basin:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            basin_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            basin_dealloc(&self._ptr)
    
    @property
    def river(self):
        var = River(alloc=False)
        basin_get_river(&self._ptr, &var._ptr)
        return convert_cytopy_river(var)

    @river.setter
    def river(self, River var):
        basin_set_river(&self._ptr, &var._ptr)
    
    @property
    def correction(self):
        var = Correction(alloc=False)
        basin_get_correction(&self._ptr, &var._ptr)
        return convert_cytopy_correction(var)

    @correction.setter
    def correction(self, Correction var):
        basin_set_correction(&self._ptr, &var._ptr)

    @property
    def thornthwaite_reservoir(self):
        var = ThornthwaiteReservoir(alloc=False)
        basin_get_thornthwaite_reservoir(&self._ptr, &var._ptr)
        return convert_cytopy_thornthwaite_reservoir(var)

    @thornthwaite_reservoir.setter
    def thornthwaite_reservoir(self, ThornthwaiteReservoir var):
        basin_set_thornthwaite_reservoir(&self._ptr, &var._ptr)

    @property
    def progressive_reservoir(self):
        var = ProgressiveReservoir(alloc=False)
        basin_get_progressive_reservoir(&self._ptr, &var._ptr)
        return convert_cytopy_progressive_reservoir(var)

    @progressive_reservoir.setter
    def progressive_reservoir(self, ProgressiveReservoir var):
        basin_set_progressive_reservoir(&self._ptr, &var._ptr)

    @property
    def transfer_reservoir(self):
        var = TransferReservoir(alloc=False)
        basin_get_transfer_reservoir(&self._ptr, &var._ptr)
        return convert_cytopy_transfer_reservoir(var)

    @transfer_reservoir.setter
    def transfer_reservoir(self, TransferReservoir var):
        basin_set_transfer_reservoir(&self._ptr, &var._ptr)

    @property
    def snow_reservoir(self):
        var = SnowReservoir(alloc=False)
        basin_get_snow_reservoir(&self._ptr, &var._ptr)
        return convert_cytopy_snow_reservoir(var)

    @snow_reservoir.setter
    def snow_reservoir(self, SnowReservoir var):
        basin_set_snow_reservoir(&self._ptr, &var._ptr)

    @property
    def pumping(self):
        var = Pumping(alloc=False)
        basin_get_pumping(&self._ptr, &var._ptr)
        return convert_cytopy_pumping(var)

    @pumping.setter
    def pumping(self, Pumping var):
        basin_set_pumping(&self._ptr, &var._ptr)

    @property
    def groundwater(self):
        var = Groundwater(alloc=False)
        basin_get_groundwater(&self._ptr, &var._ptr)
        return convert_cytopy_groundwater(var)

    @groundwater.setter
    def groundwater(self, Groundwater var):
        basin_set_groundwater(&self._ptr, &var._ptr)

    @property
    def meteo(self):
        var = Meteo(alloc=False)
        basin_get_meteo(&self._ptr, &var._ptr)
        return convert_cytopy_meteo(var)

    @meteo.setter
    def meteo(self, Meteo var):
        basin_set_meteo(&self._ptr, &var._ptr)

    @property
    def name(self):
        cdef int d
        basin_get_name_size(&self._ptr, &d)
        cdef char* var = <char *> malloc((d + 1) * sizeof(char))
        basin_get_name(&self._ptr, var, &d)
        cdef bytes py_string
        py_string = var
        if var:
            free(var)
        return py_string.decode("utf-8")
    
    @name.setter
    def name(self, char *var):
        cdef int d = len(var)
        basin_set_name(&self._ptr, var, &d)

    @property
    def meteo(self):
        var = Meteo(alloc=False)
        basin_get_meteo(&self._ptr, &var._ptr)
        return convert_cytopy_meteo(var)

    @meteo.setter
    def meteo(self, Meteo var):
        basin_set_meteo(&self._ptr, &var._ptr)

    @property
    def is_confluence(self):
        cdef bint val
        basin_get_is_confluence(&self._ptr, &val)
        return val

    @is_confluence.setter
    def is_confluence(self, bint var):
        basin_set_is_confluence(&self._ptr, &var)

    @property
    def strahler_order(self):
        cdef int val
        basin_get_strahler_order(&self._ptr, &val)
        return val

    @strahler_order.setter
    def strahler_order(self, int var):
        basin_set_strahler_order(&self._ptr, &var)

    @property
    def id_basin(self):
        cdef int val
        basin_get_id_basin(&self._ptr, &val)
        return val

    @id_basin.setter
    def id_basin(self, int var):
        basin_set_id_basin(&self._ptr, &var)

    @property
    def ibasin(self):
        cdef int val
        basin_get_ibasin(&self._ptr, &val)
        return val

    @ibasin.setter
    def ibasin(self, int var):
        basin_set_ibasin(&self._ptr, &var)

    @property
    def id_downstream(self):
        cdef int val
        basin_get_id_downstream(&self._ptr, &val)
        return val

    @id_downstream.setter
    def id_downstream(self, int var):
        basin_set_id_downstream(&self._ptr, &var)