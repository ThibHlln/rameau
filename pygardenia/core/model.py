import pygardenia.wrappers.model as wrapper
import pygardenia as pg
import warnings
from pygardenia.core.base import _construct_type, _check_kwargs

class Model(wrapper.Model):
    def __new__(cls, **kwargs):
        return super().__new__(cls, **kwargs)

    def __init__(
            self,
            tree: dict | pg.Tree,
            input_control: dict | pg.InputControl,
            opt: dict | pg.Optimization = None,
            forecast: dict | pg.Forecast = None,
            **kwargs
        ):
        super().__init__()

        _check_kwargs(
            kwargs,
            ["tree", "input_control", "opt", "forecast"]
        )

        self.tree = _construct_type(tree, pg.Tree)
        self.input_control = _construct_type(input_control, pg.InputControl)
        if opt is not None:
            self.opt = _construct_type(opt, pg.Optimization)
        else:
            self.opt = pg.Optimization()
        if forecast is not None:
            self.forecast = _construct_type(forecast, pg.Forecast)
        else:
            self.forecast = pg.Forecast()
    
    def run_simulation(self, name):
        return self._run_simulation(name.encode("utf-8"))

    def run_optimization(self, name):
        if self.opt.maxit > 0:
            return self._run_optimization(name.encode("utf-8"))
        else:
            raise RuntimeError("0 iterations defined (maxit=0).")

    def run_forecast(self, name):
        return self._run_forecast(name.encode("utf-8"))

#def create_model(filename_or_obj):
#    model = Model()
#    model.read(filename_or_obj)
#    return model

#class Model(main.BaseModel):
#    def __init__(self):
#        super().__init__()
#        self.reset_model()
#
#    def read(self, filename_or_obj):
#        if type(filename_or_obj) is str:
#            self.read_from_toml(filename_or_obj)
#        elif type(filename_or_obj) is dict:
#            self.read_from_dict(filename_or_obj)
#        else:
#            raise ValueError(
#                "Invalid file path or object type: ", 
#                type(filename_or_obj)
#            )
#
#    def read_from_toml(self, filename):
#        self.load_model_from_toml(filename)
#        if self.error.stat != 0:
#            raise RuntimeError(self.error.message)
#    
#    def read_from_dict(self, obj):
#        with tempfile.NamedTemporaryFile('w', delete=False) as fp:
#            config = tomli_w.dumps(obj)
#            fp.write(config)
#            name = fp.name
#        self.load_model_from_toml(name)
#        os.remove(name)
#        if self.error.stat != 0:
#            raise RuntimeError(self.error.message)