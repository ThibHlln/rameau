import pygardenia.wrappers.snow_res as wrapper
from pygardenia.core.base import BaseParam
import pygardenia as pg

class SnowReservoir(BaseParam, wrapper.SnowReservoir):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            retention: dict | pg.Parameter = None,
            melting: dict | pg.Parameter = None,
            degreeday: dict | pg.Degreeday = None,
            correction: dict | pg.SnowCorrection = None,
            **kwargs
        ):
        super().__init__()

        self._construct_parameter(retention, "retention")
        self._construct_parameter(melting, "melting")
        self._construct_degreeday(degreeday, "degreeday")
        self._construct_snowcorrection(correction, "correction")
