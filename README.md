# To install in development mode
python -m pip install --no-build-isolation --config-settings=editable-verbose=true --editable .

# To build
spin build

# To build clean
spin build --clean

# To test
spin test

# To test specitic test
spin test -- -k "test_forecast.py"
