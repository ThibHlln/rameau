from typing import Optional, ClassVar, Union
import pygardenia as pg
from pydantic import BaseModel

class Basin(BaseModel):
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
    """
    strahler_order: ClassVar[int]
    name: str = None
    is_confluence: bool = False
    river: Optional[Union[dict, pg.River]] = None
    correction: Optional[Union[dict, pg.Correction]] = None
    thornthwaite_reservoir: Optional[dict | pg.ThornthwaiteReservoir] = None
    progressive_reservoir: Optional[dict | pg.ProgressiveReservoir] = None
    transfer_reservoir: Optional[dict | pg.TransferReservoir] = None
    snow_reservoir: Optional[dict | pg.SnowReservoir] = None
    pumping: Optional[dict | pg.Pumping] = None
    groundwater: Optional[dict | pg.Groundwater] = None
    meteo: Optional[dict | pg.Meteo] = None
    