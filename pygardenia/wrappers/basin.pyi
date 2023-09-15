from typing import Optional
import pygardenia as pg

class Basin:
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
    def __init__(
            self,
            name: str = None,
            is_confluence: bool = False,
            river: Optional[dict | pg.River] = None,
            correction: Optional[dict | pg.Correction] = None,
            thornthwaite_reservoir: Optional[dict | pg.ThornthwaiteReservoir] = None,
            progressive_reservoir: Optional[dict | pg.ProgressiveReservoir] = None,
            transfer_reservoir: Optional[dict | pg.TransferReservoir] = None,
            snow_reservoir: Optional[dict | pg.SnowReservoir] = None,
            pumping: Optional[dict | pg.Pumping] = None,
            groundwater: Optional[dict | pg.Groundwater] = None,
            meteo: Optional[dict | pg.Meteo] = None,
        ) -> None:
        self.name: str
        self.river: pg.River
        self.correction: pg.Correction
        self.thornthwaite_reservoir: pg.ThornthwaiteReservoir
        self.progressive_reservoir: pg.ProgressiveReservoir
        self.transfer_reservoir: pg.TransferReservoir
        self.snow_reservoir: pg.SnowReservoir
        self.pumping: pg.Pumping
        self.groundwater: pg.Groundwater
        self.meteo: pg.Meteo
    