Installation
============

Installing Python
-----------------

To install rameau, a working version of Python 3.9 or higher has to be
installed on your computer. You are free to install any Python IDE distribution
you want.

Installing rameau
---------------------

The easiest is to use the Python Package Index (PyPI), where many official
python packages are gathered. To get the latest version of rameau, open the
Anaconda Prompt, a Windows Command Prompt (also called command window) or a
Mac/Linux terminal and type::

    pip install -i https://nexus.brgm.fr/repository/pypi-all/simple rameau

Update rameau
-----------------

If you have already installed rameau, it is possible to update
rameau easily. To update, open a Anaconda/Windows command prompt or a
Mac/Linux terminal and type::

    pip install --upgrade -i https://nexus.brgm.fr/repository/pypi-all/simple rameau

Required dependencies
---------------------

rameau depends on a number of Python packages, of which all of the necessary are
automatically installed when using the pip install manager. To summarize, the
following packages are necessary for an installation of rameau::

    numpy
    pandas

Other optional, but recommended dependencies include::

    jupyter # For running notebooks
    matplotlib # For plotting results

