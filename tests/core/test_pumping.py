import unittest
import pygardenia.core as pg
from base import BaseTestCase

class TestPumping(BaseTestCase.BaseParamClass):
    def setUp(self):
        pump = pg.PumpingReservoir(
            halflife_fall=self.param,
            halflife_rise=self.param,
            coefficient=self.param
        )
        self.keys = {
            "river":pump,
            "groundwater":pump,
        }
        self.obj = pg.Pumping