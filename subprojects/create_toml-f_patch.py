# Update toml-f patch and generate the appropriate archive and meson wrap file
import zipfile
from .utils import compute_file_hash

sources = [
    "toml-f/src/tomlf/ser.f90",
    "toml-f/src/tomlf/utils.f90",
    "toml-f/src/tomlf/type/table.f90",
]
fzip = "packagefiles/toml-f_patch.zip"
with zipfile.ZipFile("packagefiles/toml-f_patch.zip", "w") as z:
    for s in sources:
        z.write(s)
    
h = compute_file_hash(fzip)

txt = f"""[wrap-git]
directory = toml-f
url = https://github.com/toml-f/toml-f
revision = v0.4.2
patch_filename = toml-f_patch.zip
patch_hash = {h}"""

with open("toml-f.wrap", 'w') as f:
    f.write(txt)