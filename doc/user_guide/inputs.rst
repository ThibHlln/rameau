.. currentmodule:: pygardenia.core

=================
Input data format
=================

In |pygardenia|, input data are stored in text files formatting as follows:

* A mandatory first header line in free format, which is not interpreted by
  the program.
* A succession of data lines corresponding to a succesion of time step.

Each data line contain the same number of columns separated by either spaces
or tabulations. Data are stored using a point as a decimal separator.
Scientific format is allowed.

The first column contains either dates or data values. An example of 
file using dates is shown below:

.. admonition:: Example of input data text file with dates

    ::

        # Date         1   2   3
        # 2000-01-01 0.2 0.4 0.5
        # 2000-01-02 0.3 0.6 0.7
        # 2000-01-03 0.3 0.6 0.7

In this case, column numbering starts from the second column. Authorized
date formats are:

* day first format (01/01/2000)
* international format (2000-01-01)

Informations about hours, minutes and seconds are either omitted or present
(e.g. 2000-01-01 00:00:00).

Now we have the same file but without dates:

.. admonition:: Example of input data text file without dates

    ::

        #   1   2   3
        # 0.2 0.4 0.5
        # 0.3 0.6 0.7
        # 0.3 0.6 0.7

In this case, column numbering starts from the first column and dates need to be
infered from the `starting_date` and `time_step` keys of the ``[input_format]``
configuration toml file:

.. code-block:: toml

    [input_format]
    starting_date = 2000-01-01
    time_step = { days = 1 }

If not provided, the default starting date is 1900-01-01 and the default time
step is 1 day. These informations can also be provided with the `input_format`
keyword when instanciating a `InputCollection` object through the `from_csv`
method.

|pygardenia| distinguishes two kind of input data : meteorological data and
others. Meteorological data correspond to rainfall, |PET|, temperature and snow.

Meteorological data
-------------------

For meteorological input data files, column numbers are entered for each 
watershed as a list in the ``meteo.columns`` keys of the TOML configuration 
file. Default value for the ``meteo.columns`` is the watershed position in the
order of appearance of the watershed in the tree configuration file. Default
value for the ``meteo.weights`` is 1.

The computed meteorological time series (rainfall, |PET|, snowfall or
temperature) for a given watershed are derived from the weighted average of the
meteorological time series assigned to the ``meteo.columns`` key values
using the ``meteo.weights`` key values as weights. 

Let's consider an example. We have the following tree configuration file:

.. admonition:: Example of tree configuration file 

    ::

        Id Downstream
        1 0
        3 1
        2 1

and the associated physical parameters in the TOML configuration file:

.. code-block:: toml

    [watershed.1]
    meteo.columns = [1, 2]
    meteo.weights = [1, 0.5]
    [watershed.2]
    meteo.columns = [2, 3]
    meteo.weights = [0.5, 1]
    [watershed.3]
    meteo.columns = [1, 3]
    meteo.weights = [0.3, 0.8]

For the 2000-01-01 date, meteo values P_i for the watershed with id i will be:

.. math::

    P_1 = \frac{0.2 * 1 + 0.5 * 0.5}{1 + 0.5}
    P_2 = \frac{0.4 * 0.5 + 0.5 * 1}{0.5 + 1}
    P_3 = \frac{0.2 * 0.3 + 0.5 * 0.8}{0.3 + 0.8}

Meteorological data in multiple files
-------------------------------------

By default, all the meteo data need to be stored in a single file. It is also
possible to store data in separate text files which paths are filled in a 
master text file. To do so, simply set to ``true`` the ``meteo_files`` key
in the TOM configuration file:

.. code-block:: toml

    [input_format]
    meteo_files = true

This master text file will be filled in the ``[files]`` table of the TOML
configuration file.

Let's consider the two following precipitation data *precip_A.txt* and
*precip_B.txt* stored in a directory named *data*:

.. admonition:: precip_A.txt

    ::

        # Date         1   2   3
        # 2000-01-01 0.2 0.4 0.5
        # 2000-01-02 0.3 0.6 0.7
        # 2000-01-03 0.3 0.6 0.7

.. admonition:: precip_B.txt

    ::

        # Date         1   2   3
        # 2000-01-04 1.2 1.4 1.5
        # 2000-01-05 1.3 1.6 1.7
        # 2000-01-06 1.3 1.6 1.7

Then the master text file *precip.txt* will be:

.. admonition:: precip.txt

    ::
        data/A.txt
        data/B.txt

Note that dates are consitent between the two data files.

Other data
----------

For the other input data files (Observed river flow or groundwater level,
pumping data, etc.), the column numbering starting from 1 in the file. 
The column number is the same as the row order in the tree configuration
file. 

Considering the previous tree configuration file example, the column 1 time
series corresponds to the watershed with id 1, column 2 corresponds to the
watershed with id 3, and column 3 corresponds to the watershed with id 2.