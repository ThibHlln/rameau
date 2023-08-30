import pygardenia.wrappers.storage as wrapper
from pygardenia.core.base import BaseParam
import pygardenia as pg

class Storage(BaseParam, wrapper.Storage):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            coefficient: dict | pg.Parameter = None,
            regression: bool = None,
            **kwargs
        ):
        super().__init__()

        self._construct_parameter(coefficient, "coefficient")

        if isinstance(regression, bool):
            self.regression = regression
