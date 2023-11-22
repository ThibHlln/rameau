from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.parameters.parameter cimport Parameter
cimport pygardenia.wrappers.parameters.forecast.forecast_correction as wrapper
from pygardenia.wrappers._utils import _build_type

cdef class ForecastCorrection(_BaseWrapperClass):
    __slots__ = ("halflife", )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.forecast_correction_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.forecast_correction_dealloc(&self._ptr)

    def __init__(
            self,
            halflife=0,
        ):
        self.halflife = halflife

    @staticmethod
    cdef ForecastCorrection _no_alloc():
        cdef ForecastCorrection wrapper = ForecastCorrection.__new__(ForecastCorrection, _alloc=False)
        return wrapper
    
    @property
    def halflife(self):
        cdef float val
        wrapper.forecast_correction_get_halflife(&self._ptr, &val)
        return round(val, 5)

    @halflife.setter
    def halflife(self, float val):
        wrapper.forecast_correction_set_halflife(&self._ptr, &val)