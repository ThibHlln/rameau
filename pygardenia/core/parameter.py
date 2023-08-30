import pygardenia.wrappers.parameter as wrapper

class Parameter(wrapper.Parameter):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            value: int | float = None,
            min: int | float  = None,
            max: int | float  = None,
            opti: int | float  = None,
            sameas: int | float  = None,
            **kwargs
        ):
        super().__init__()

        self._construct_data(value, "value")
        self._construct_data(min, "min")
        self._construct_data(max, "max")
        self._construct_data(opti, "opti")
        self._construct_data(sameas, "sameas")
    
    def _construct_data(self, var, name):
        if isinstance(var, (int, float)):
            var = float(var)
            setattr(self, name, var)
    
    def to_dict(self):
        return {
            "value":self.value,
            "min":self.min,
            "max":self.max,
            "opti":self.opti,
            "saemas":self.sameas
        }