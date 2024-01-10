from collections.abc import MutableMapping
class AbstractWrapper(MutableMapping):
    def _init_c(self):
        self._m = self._c_class()

    def __getitem__(self, __key):
        return getattr(self, __key)

    def __setitem__(self, __key, __value):
        if __key not in self._computed_attributes:
            raise KeyError(f'{__key} is not an attribute of {self}')
        setattr(self, __key, __value)

    def __delitem__(self, _):
        raise RuntimeError(
            f"Pygardenia parameters cannot be deleted"
        )
    
    def __iter__(self):
        for key in self._computed_attributes:
            yield key
    
    def __len__(self):
        return len(self._computed_attributes)

    # For pickling
    def __getstate__(self):
        return {key: getattr(self, key) for key in self._computed_attributes}
    
    # For pickling
    def __setstate__(self, state: dict):
        self._init_c()
        for key, value in state.items():
            setattr(self, key, value)
    
    @classmethod 
    def makeit(cls):
        self = cls.__new__(cls)
        return self

    #def __eq__(self, other):
    #    a = []
    #    for key in self._computed_attributes:
    #        a.append(getattr(self, key) == getattr(other, key))
    #    return isinstance(other, type(self)) and all(a)
    
    #def __repr__(self):
    #    return self.to_dict().__repr__()

    #def __str__(self):
    #    return self.to_dict().__str__()