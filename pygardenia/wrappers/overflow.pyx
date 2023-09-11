from pygardenia.wrappers.parameter cimport Parameter
from pygardenia.wrappers.utils import _check_kwargs, _construct_type
cimport pygardenia.wrappers.overflow as wrapper

cdef class Overflow:
    def __cinit__(self, **kwargs):
        alloc = kwargs.get("alloc", True)
        if alloc:
            wrapper.overflow_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            wrapper.overflow_dealloc(&self._ptr)

    def __init__(
            self,
            threshold: dict | Parameter = None,
            halflife: dict | Parameter = None,
            loss: str = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            ["alloc", "threshold", "halflife", "loss"]
        )

        if threshold is not None:
            self.threshold = _construct_type(threshold, Parameter)
        if halflife is not None:
            self.halflife = _construct_type(halflife, Parameter)

        if isinstance(loss, str):
            self.loss = loss.encode("utf-8")

    @property
    def threshold(self):
        var = Parameter(alloc=False)
        wrapper.overflow_get_threshold(&self._ptr, &var._ptr)
        return var

    @threshold.setter
    def threshold(self, Parameter var):
        wrapper.overflow_set_threshold(&self._ptr, &var._ptr)
    
    @property
    def halflife(self):
        var = Parameter(alloc=False)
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
    def loss(self, char* var):
        wrapper.overflow_set_loss(&self._ptr, var)
