from pygardenia.wrappers._base_wrapper_class import BaseWrapperClass
from typing import Optional, Union, Literal
from datetime import timedelta, datetime
import pygardenia as pg
import numpy as np

class ForecastOptions(BaseWrapperClass):
    """
    Forecast class.

    :param emission_date: Forecast emission date, defaults to None. 
        If None, emission date corresponds to the last time step
        of the simulation. Default to None.
    :param scope: Forecast scope.
    :param input_control: Inputs. Default to None.
    :param year_members: Years. Default to None.
    :param correction: Default to None.
    :param pumping_date: Default to None.
    :param quantiles_output: Default to False.
    :param quantiles: Default to [10, 20, 50, 80, 90].
    """
    def __init__(
        self,
        emission_date: Optional[datetime] = None,
        scope: Union[int, float] = timedelta(1),
        input_control: Optional[Union[dict, pg.InputControl]] = None,
        year_members: Optional[Union[np.ndarray[int], list[int]]] = None,
        correction: Optional[Literal["no", "halflife"]] = None,
        pumping_date: Optional[datetime] = None,
        quantiles_output: bool = False,
        quantiles: Optional[Union[np.ndarray[int], list[int]]] = np.ndarray([10, 20, 50, 80, 90]),
        norain: bool = False
    ) -> None:
        self.emission_date: datetime
        self.scope: timedelta
        self.input_control: pg.InputControl
        self.year_members: np.ndarray[int]
        self.correction: str
        self.files: pg.Files
        self.input_format: pg.InputFormat
        self.quantiles_output: bool
        self.quantiles: np.ndarray[int]
        self.norain: bool

    