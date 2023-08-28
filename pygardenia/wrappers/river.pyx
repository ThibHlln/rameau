from pygardenia.wrappers.parameter cimport Parameter
import pygardenia as pg

def convert_cython_to_python(cython_obj):
    python_obj = pg.Parameter(
        value=cython_obj.value,
        min=cython_obj.min,
        max=cython_obj.max,
        opti=cython_obj.opti,
        sameas=cython_obj.sameas
    )
    return python_obj

cdef class River:
    def __cinit__(self, bint alloc = True, **kwargs):
        if alloc:
            river_alloc(&self._ptr)
            self._destroy = True
        else:
            self._destroy = False
    
    def __dealloc__(self):
        if self._destroy:
            river_dealloc(&self._ptr)

    @property
    def weight(self):
        cdef float val
        river_get_weight(&self._ptr, &val)
        return val
        
    @weight.setter
    def weight(self, float val):
        river_set_weight(&self._ptr,  &val)
    
    @property
    def area(self):
        var = Parameter(alloc=False)
        river_get_area(&self._ptr, &var._ptr)
        return convert_cython_to_python(var)

    @area.setter
    def area(self, Parameter var):
        river_set_area(&self._ptr, &var._ptr)
    