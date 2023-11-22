from pygardenia.wrappers._base_wrapper_class cimport _BaseWrapperClass
from pygardenia.wrappers.parameters.parameter cimport Parameter
from pygardenia.wrappers._utils import _build_type, _check_str
cimport pygardenia.wrappers.parameters.overflow as wrapper

cdef class Overflow(_BaseWrapperClass):
    __slots__ = (
        "threshold", "halflife", "loss"
    )
    def __cinit__(self, *args, **kwargs):
        self._alloc = kwargs.get("_alloc", True)
        if self._alloc:
            wrapper.overflow_alloc(&self._ptr)
    
    def __dealloc__(self):
        if self._alloc:
            wrapper.overflow_dealloc(&self._ptr)

    def __init__(self, threshold=None, halflife=None, loss='no'):
        if threshold is not None:
            self.threshold = _build_type(threshold, Parameter)
        if halflife is not None:
            self.halflife = _build_type(halflife, Parameter)

        _check_str(loss)
        self.loss = loss
    
    @staticmethod
    cdef Overflow _no_alloc():
        cdef Overflow wrapper = Overflow.__new__(Overflow, _alloc=False)
        return wrapper

    @property
    def threshold(self):
        var = Parameter._no_alloc()
        wrapper.overflow_get_threshold(&self._ptr, &var._ptr)
        return var

    @threshold.setter
    def threshold(self, Parameter var):
        wrapper.overflow_set_threshold(&self._ptr, &var._ptr)
    
    @property
    def halflife(self):
        var = Parameter._no_alloc()
        wrapper.overflow_get_halflife(&self._ptr, &var._ptr)
        return var

    @halflife.setter
    def halflife(self, Parameter var):
        wrapper.overflow_set_halflife(&self._ptr, &var._ptr)
    
    @property
    def loss(self):
        cdef char var[21]
        wrapper.overflow_get_loss(&self._ptr, var)
        return var.decode('utf-8')

    @loss.setter
    def loss(self, var):
        bvar = var.encode("utf-8")
        cdef char* cvar = bvar
        wrapper.overflow_set_loss(&self._ptr, cvar)
