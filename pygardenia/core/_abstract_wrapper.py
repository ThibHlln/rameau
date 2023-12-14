class AbstractWrapper():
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
        return self.to_dict()
    
    def to_dict(self):
        return {key: getattr(self, key) for key in self._computed_attributes}