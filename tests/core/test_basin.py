import pygardenia.core as pg
from base import BaseTestCase

class TestBasin(BaseTestCase.BaseBasinClass):
    def setUp(self):
        self.keys = {
            "name":"foé",
            "is_confluence":True,
            "river":self.river,
            "correction":self.correction,
            "thornthwaite_reservoir":self.thorn,
            "progressive_reservoir":self.prog,
            "transfer_reservoir":self.trans,
            "transfer_reservoir":self.trans,
            "snow_reservoir":self.snow,
            "pumping":self.pump,
            "groundwater":self.gw,
            "meteo":self.meteo,
            "forecast_parameters":pg.ForecastParameters(
                river=pg.ForecastCorrection(halflife=1)
            )
        }
        self.obj = pg.Basin