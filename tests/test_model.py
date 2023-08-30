import pygardenia as pg
from base import BaseClass

class BaseTest(BaseClass):
    def test_model(self):
        inputs = pg.InputControl(
            rainfall=self.data_rainfall,
            pet=self.data_pet,
            dates=self.dates
        )
        basins = []
        for basin in range(12):
            meteo=pg.Meteo(weights=[1,0.5], columns=[1, 2])
            river = pg.River(weight=1, area=pg.Param(value=254))
            thorn = pg.Thornthwaite(capacity=pg.Param(value=2, opti=1))
            trans = pg.Transfer(
                runoffseepage=pg.Param(value=2, opti=1), 
                overflow=pg.Overflow(
                    loss="no",
                    threshold=pg.Parameter(value=2, opti=1)
                )
            )
            gw_res = [
                pg.GroundwaterReservoir(
                    exchanges=pg.Parameter(value=0, opti=1)
                )
            ]
            gws = pg.Groundwater(
                weight=1,
                reservoirs=pg.GroundwaterReservoir
                )
            basin = pg.Basin(
                river=river
                thornthwaite=thorn
                transfer=trans
            )
        basin = pg.Tree(
            basins=basins
            
        )
        model = pg.Model(
            tree=basin_tree,
            inputc=inputs,
        )
        model.run()
