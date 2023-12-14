from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass
from typing import Optional, Union
import pygardenia.core as pg

class Basin(_BaseWrapperClass):
    """
    Basin class.

    :param name: Default to None.
    :param is_confluence: Default to False.
    :param river: Default to None.
    :param correction: Default to None.
    :param thornthwaite_reservoir: Default to None.
    :param progressive_reservoir: Default to None.
    :param tranfer_reservoir: Default to None.
    :param snow_reservoir: Default to None.
    :param pumping: Default to None.
    :param groundwater: Default to None.
    :param meteo: Default to None.
    :param forecast_parameters: Default to None
    """
    def __init__(
        self,
        name: str = None,
        is_confluence: bool = False,
        river: Optional[Union[dict, pg.River]] = None,
        correction: Optional[Union[dict, pg.Correction]] = None,
        thornthwaite_reservoir: Optional[Union[dict, pg.ThornthwaiteReservoir]] = None,
        progressive_reservoir: Optional[Union[dict, pg.ProgressiveReservoir]] = None,
        transfer_reservoir: Optional[Union[dict, pg.TransferReservoir]] = None,
        snow_reservoir: Optional[Union[dict, pg.SnowReservoir]] = None,
        pumping: Optional[Union[dict, pg.Pumping]] = None,
        groundwater: Optional[Union[dict, pg.Groundwater]] = None,
        meteo: Optional[Union[dict, pg.Meteo]] = None,
        forecast_parameters: Optional[Union[dict, pg.ForecastParameters]] = None
    ) -> None:
        self.name: str
        self.is_confluence: bool
        self.river: pg.River
        self.correction: pg.Correction
        self.thornthwaite_reservoir: pg.ThornthwaiteReservoir
        self.progressive_reservoir: pg.ProgressiveReservoir
        self.transfer_reservoir: pg.TransferReservoir
        self.snow_reservoir: pg.SnowReservoir
        self.pumping: pg.Pumping
        self.groundwater: pg.Groundwater
        self.meteo: pg.Meteo
        self.forecast_parameters: pg.ForecastParameters
        self.strahler_order: int
        self.id_basin: int
        self.is_source: bool
        self.id_downstream: int
    