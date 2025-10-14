# Update toml-f patch and generate the appropriate archive and meson wrap file

import zipfile
import hashlib

#https://www.geeksforgeeks.org/python/python-program-to-find-hash-of-file/
def compute_file_hash(file_path, algorithm='sha256'):
    """Compute the hash of a file using the specified algorithm."""
    hash_func = hashlib.new(algorithm)
    
    with open(file_path, 'rb') as file:
        # Read the file in chunks of 8192 bytes
        while chunk := file.read(8192):
            hash_func.update(chunk)
    
    return hash_func.hexdigest()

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