from numpy cimport ndarray
import pandas as pd
cdef class _BaseWrapperClass:
    __slots__ = ()
    def __eq__(self, other):
        a = []
        for key in self.__slots__:
            if isinstance(getattr(self, key), (ndarray, pd.DatetimeIndex)):
                a.append((getattr(self, key) == getattr(other, key)).all())
            else:
                a.append(getattr(self, key) == getattr(other, key))
        return isinstance(other, type(self)) and all(a)
    
    # For pickling
    def __getstate__(self):
        return {key: getattr(self, key) for key in self.__slots__}
    
    # For pickling
    def __setstate__(self, state):
        for key in self.__slots__:
            setattr(self, key, state[key])
    
    def to_dict(self):
        return {key: getattr(self, key) for key in self.__slots__}
    
