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

        if value is not None:
            self.value = float(value)
        if min is not None:
            self.min = float(min)
        if max is not None:
            self.max = float(max)
        if opti is not None:
            self.opti = int(opti)
        if sameas is not None:
            self.sameas = int(sameas)

    def to_dict(self):
        return {
            "value":self.value,
            "min":self.min,
            "max":self.max,
            "opti":self.opti,
            "saemas":self.sameas
        }