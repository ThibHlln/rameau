import pygardenia as pg

class BaseParam():
    def _construct_parameter(self, var, name):
        if var is not None:
            if isinstance(var, dict):
                svar = pg.Parameter(**var)
            elif isinstance(var, pg.Parameter):
                svar = var
            setattr(self, name, svar)

    def _construct_overflow(self, var, name):
        if var is not None:
            if isinstance(var, dict):
                svar = pg.Overflow(**var)
            elif isinstance(var, pg.Overflow):
                svar = var
            setattr(self, name, svar)

    def _construct_storage(self, var, name):
        if var is not None:
            if isinstance(var, dict):
                svar = pg.Storage(**var)
            elif isinstance(var, pg.Storage):
                svar = var
            setattr(self, name, svar)

    def _construct_degreeday(self, var, name):
        if var is not None:
            if isinstance(var, dict):
                svar = pg.Degreeday(**var)
            elif isinstance(var, pg.Degreeday):
                svar = var
            setattr(self, name, svar)

    def _construct_snowcorrection(self, var, name):
        if var is not None:
            if isinstance(var, dict):
                svar = pg.SnowCorrection(**var)
            elif isinstance(var, pg.SnowCorrection):
                svar = var
            setattr(self, name, svar)

    def _construct_pumping_res(self, var, name):
        if var is not None:
            if isinstance(var, dict):
                svar = pg.PumpingReservoir(**var)
            elif isinstance(var, pg.PumpingReservoir):
                svar = var
            setattr(self, name, svar)