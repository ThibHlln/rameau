import re

print(re.findall( r'__version__ =\s*"(.*)"', open("rameau/version.py").read())[0])