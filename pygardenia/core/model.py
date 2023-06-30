import tempfile
import os

import tomli_w
import pygardenia.wrappers.mod_main as main

def create_model(filename_or_obj):
    model = Model()
    model.read(filename_or_obj)
    return model

class Model(main.BaseModel):
    def __init__(self):
        super().__init__()
        self.reset_model()

    def read(self, filename_or_obj):
        if type(filename_or_obj) is str:
            self.read_from_toml(filename_or_obj)
        elif type(filename_or_obj) is dict:
            self.read_from_dict(filename_or_obj)
        else:
            raise ValueError(
                "Invalid file path or object type: ", 
                type(filename_or_obj)
            )

    def read_from_toml(self, filename):
        self.load_model_from_toml(filename)
        if self.error.stat != 0:
            raise RuntimeError(self.error.message)
    
    def read_from_dict(self, obj):
        with tempfile.NamedTemporaryFile('w', delete=False) as fp:
            config = tomli_w.dumps(obj)
            fp.write(config)
            name = fp.name
        self.load_model_from_toml(name)
        os.remove(name)
        if self.error.stat != 0:
            raise RuntimeError(self.error.message)