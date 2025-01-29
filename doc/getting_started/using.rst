Using |rameau|
==============

You can use |rameau| either through the command line interface (cli) or through the
API. The command line interface is a convenient way to run simulations without
writing code. The API is more flexible and allows you to build more complex
models and use the Python ecosystem.

To use |rameau| through the cli, you need to write a `TOML configuration file
<:ref:_tomlfile>`_ that describes the settings and physical parameters of your
model. This file is then passed to the |rameau| executable as an argument to run
the model:

.. code-block:: bash

    ./rameau my_model.toml

To use |rameau| through the API, see `Quick overview <:ref:_quick_overview>`_.