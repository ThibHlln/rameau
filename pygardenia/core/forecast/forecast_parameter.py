"""
Forecast correction parameters.
"""
import datetime

from pygardenia.wrapper import CForecastParameter

from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _set_datetime, _get_datetime

class ForecastParameter(AbstractWrapper):
    """
    Forecast correction parameters.
    
    Parameters
    ----------
    halflife : float, optional
        Float corresponding to the halflife value.
    kalman_date : datetime.datetime, optional
    """

    _computed_attributes = 'halflife', 'kalman_date'
    _c_class = CForecastParameter

    def __init__(
            self,
            halflife: float = 0.0,
            kalman_date: datetime.datetime = None
        ) -> None: 
        self._init_c()

        self.halflife = float(halflife)

        if kalman_date is not None:
            self.kalman_date = kalman_date
        else:
            self.kalman_date = datetime.datetime(9999, 12, 31)
    
    @property
    def halflife(self) -> float:
        return self._m.getHalflife()
    
    @halflife.setter
    def halflife(self, v: float) -> None:
        self._m.setHalflife(v)

    @property
    @_get_datetime
    def kalman_date(self) -> datetime.datetime:
        return self._m.getKalmanDate()

    @kalman_date.setter
    @_set_datetime
    def kalman_date(self, v: datetime.datetime) -> None:
        self._m.setKalmanDate(v)


    
