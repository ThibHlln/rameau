import pygardenia.wrappers.parameter as wrapper

class Parameter(wrapper.Parameter):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            value: int | float = 0,
            min: int | float = 0,
            max: int | float = 0,
            opti: int | float = 0,
            sameas: int | float = 0,
            **kwargs
        ):
        super().__init__()

        self.value = float(value)
        self.min = float(min)
        self.max = float(max)
        self.opti = int(opti)
        self.sameas = int(sameas)
    
    def to_dict(self):
        return {
            "value":self.value,
            "min":self.min,
            "max":self.max,
            "opti":self.opti,
        }