# Update toml-f patch and generate the appropriate archive and meson wrap file
import zipfile
from utils import compute_file_hash

sources = [
    "fortran_stdlib/src/CMakeLists.txt",
]
fzip = "packagefiles/fortran_stdlib_patch.zip"
with zipfile.ZipFile("packagefiles/fortran_stdlib_patch.zip", "w") as z:
    for s in sources:
        z.write(s)
    
h = compute_file_hash(fzip)

txt = f"""[wrap-git]
directory = fortran_stdlib
url = https://github.com/fortran-lang/stdlib
revision = v0.7.0
patch_filename = fortran_stdlib_patch.zip
patch_hash = {h}"""

with open("fortran_stdlib.wrap", 'w') as f:
    f.write(txt)