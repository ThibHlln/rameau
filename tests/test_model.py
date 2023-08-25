import pygardenia as pg
from base import BaseClass

class BaseTest(BaseClass):
    def test_model(self):
        inputs = pg.InputControl(
            rainfall=self.data_rainfall,
            pet=self.data_pet,
            dates=self.dates
        )
        basin = pg.Basin(
            
        )
        model = pg.Model(
            inputs=inputs,
        )
        model.run()
