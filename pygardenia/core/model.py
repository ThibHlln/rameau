import pygardenia.core as pg

def write_model(model, name):
    model.tree.to_csv(f"{name}.csv")
    model.input_control.files.tree = f"{name}.csv"
    model.to_toml(f"{name}.toml")

