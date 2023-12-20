class AbstractWrapper():

    _computed_attributes = []

    def __eq__(self, other):
        a = []
        for key in self._computed_attributes:
            a.append(getattr(self, key) == getattr(other, key))
        return isinstance(other, type(self)) and all(a)
    
    # For pickling
    def __getstate__(self):
        return {key: getattr(self, key) for key in self._computed_attributes}
    
    # For pickling
    def __setstate__(self, state):
        self.__init__(**state)
    
    def __repr__(self):
        return self.to_dict().__repr__()

    def __str__(self):
        return self.to_dict().__str__()
    
    def __getitem__(self, __key):
        return getattr(self, __key)

    def __setitem__(self, __key, __value):
        if __key not in self._computed_attributes:
            raise KeyError(f'{__key} is not a Pygardenia setting')
        setattr(self, __key, __value)

    def __delitem__(self, __key):
        raise RuntimeError(
            f"Pygardenia settings cannot be deleted"
        )

    def to_dict(self):
        return {key: getattr(self, key) for key in self._computed_attributes}