import pygardenia.wrappers.basin as wrapper
from pygardenia.core.base import  _construct_type
import pygardenia as pg

class Basin(wrapper.Basin):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            name: str = None,
            is_confluence: bool = None,
            river: dict | pg.River = None,
            correction: dict | pg.Correction = None,
            thornthwaite_reservoir: dict | pg.ThornthwaiteReservoir = None,
            progressive_reservoir: dict | pg.ProgressiveReservoir = None,
            transfer_reservoir: dict | pg.TransferReservoir = None,
            snow_reservoir: dict | pg.SnowReservoir = None,
            pumping: dict | pg.Pumping = None,
            groundwater: dict | pg.Groundwater = None,
            meteo: dict | pg.Meteo = None,
            **kwargs
        ):
        super().__init__()

        if name is not None:
            self.name = name.encode("utf-8")
        if is_confluence is not None:
            self.is_confluence = is_confluence
        if river is not None:
            self.river = _construct_type(river, pg.River)
        if correction is not None:
            self.correction = _construct_type(correction, pg.Correction)
        if thornthwaite_reservoir is not None:
            self.thornthwaite_reservoir = _construct_type(
                thornthwaite_reservoir, pg.ThornthwaiteReservoir
            )
        if progressive_reservoir is not None:
            self.progressive_reservoir = _construct_type(
                progressive_reservoir, pg.ProgressiveReservoir
            )
        if transfer_reservoir is not None:
            self.transfer_reservoir = _construct_type(
                transfer_reservoir, pg.TransferReservoir
            )
        if snow_reservoir is not None:
            self.snow_reservoir = _construct_type(
                snow_reservoir, pg.SnowReservoir
            )
        if pumping is not None:
            self.pumping = _construct_type(
                pumping, pg.Pumping
            )
        if groundwater is not None:
            self.groundwater = _construct_type(
                groundwater, pg.Groundwater
            )
        else:
            self.groundwater = pg.Groundwater(
                reservoir=[pg.GroundwaterReservoir()]
            )
        if meteo is not None:
            self.meteo = _construct_type(
                meteo, pg.Meteo
            )