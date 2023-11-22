from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.parameters.parameter cimport Parameter
from pygardenia.wrappers.parameters.forecast.forecast_correction cimport ForecastCorrection
cimport pygardenia.wrappers.parameters.forecast.forecast_parameters as wrapper
from pygardenia.wrappers._utils import _build_type

cdef class ForecastParameters(_BaseWrapperClass):
    __slots__ = ("river", "groundwater")
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.forecast_parameters_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.forecast_parameters_dealloc(&self._ptr)

    def __init__(
            self,
            groundwater=None,
            river=None,
        ):
        if river is not None:
            self.river = _build_type(river, ForecastCorrection)
        if groundwater is not None:
            self.groundwater = _build_type(groundwater, ForecastCorrection)

    @staticmethod
    cdef ForecastParameters _no_alloc():
        cdef ForecastParameters wrapper = ForecastParameters.__new__(ForecastParameters, _alloc=False)
        return wrapper
    
    @property
    def river(self):
        var = ForecastCorrection._no_alloc()
        wrapper.forecast_parameters_get_river(&self._ptr, &var._ptr)
        return var

    @river.setter
    def river(self, ForecastCorrection var):
        wrapper.forecast_parameters_set_river(&self._ptr, &var._ptr)

    @property
    def groundwater(self):
        var = ForecastCorrection._no_alloc()
        wrapper.forecast_parameters_get_groundwater(&self._ptr, &var._ptr)
        return var

    @groundwater.setter
    def groundwater(self, ForecastCorrection var):
        wrapper.forecast_parameters_set_groundwater(&self._ptr, &var._ptr)