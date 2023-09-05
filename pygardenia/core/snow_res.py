import pygardenia.wrappers.snow_res as wrapper
from pygardenia.core.base import _construct_type, _check_kwargs
import pygardenia as pg

class SnowReservoir(wrapper.SnowReservoir):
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

        _check_kwargs(
            kwargs,
            ["retention", "melting", "degreeday", "correction"]
        )

        if retention is not None:
            self.retention = _construct_type(retention, pg.Parameter)
        if melting is not None:
            self.melting = _construct_type(melting, pg.Parameter)
        if degreeday is not None:
            self.degreeday = _construct_type(degreeday, pg.Degreeday)
        if correction is not None:
            self.correction = _construct_type(correction, pg.SnowCorrection)
