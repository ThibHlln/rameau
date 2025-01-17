=====================
Parameters estimation
=====================

Bound-constrained method
========================

|rameau| uses a modified version of the Rosenbrock method
:cite:p:`1960:rosenbrock_automatic` to optimize physical parameter values by
confonting simulated hydrological variables against observations. The Rosenbrock
method is a bound-constrained iterative numerical method used to find the minium
of an objective function in a multidimensional space. In |rameau|, the global
objective function :math:`F` that is minimized is written as a weighted average:

.. math::

    F = \sum_{i=1}^{n}{\frac{F_{q}^{i}P_{q}^{i} + F_{h}^{i}P_{h}^{i}}{P_{q}^{i} + P_{h}^{i}}

with

* :math:`F_{q}^{i}` the fit criterion between observed and simulated river flows of the
    i:sup:`th` watershed.
* :math:`P_{q}^{i}` the weight allocated to the fit criterion :math:`F_{q}^{i}`
* :math:`F_{h}^{i}` the fit criterion between observed and simulated groundwater
    levels of the i:sup:`th` watershed.
* :math:`P_{h}^{i}` the weight allocated to the fit criterion :math:`F_{h}^{i}`

Regression
==========

Some parameters are estimated through linear or multiple regressions
depending on the parameter optimization settings.

Regression for riverflow
------------------------

During an optimization procedure, one can estimate at most three parameters 
using a regression procedure: the drainage area, the minimum river flow, and the
pumping river coefficient. This procedure is a ridge regression solved using a
cholesky decomposition and a k-fold cross validation.

The regression procedure try to explain the relationship between the observed
river flow time series :math:`Q_o`(in :math:`\mathrm{m^3.s^{-1}}`) with the
simulated flow directly at model reservoir outlets (:math:`Q_w` in
:math:`\mathrm{mm}`) and, eventually, with the river pumping time series.

During an optimization iteration run, once the calculation of :math:`Q_w` is
done, the following equation is solved through an iterative ridge 
regression procedure:

.. math::
  :label: eq:reg_rivflow

  Q_o = Aq_w + C_p^rQ_p + Q_{min}

If no pumping data are provided, :ref:`reg_rivflow` is solve by linear
regression. The result of the regression gives access to :math:`A`, :math:`C_p^r`
and :math:`Q_{min}`. To enable the estimation of these variables by regression,
the user needs to turn set the key ``otpi`` to true for theses parameters:

.. code-block:: toml

    [watershed.1]
    river.area = { value = 100.0, opti = true }
    river.minimum_riverflow = { value = 0.00000, opti = true }
    pumping.river.coefficient = { value = 1.00000, opti = true }

If :math:`A` is determined by regression, the correction factor for the drainage area is
automatically set to zero and not optimized in the model.

Regression for groundwater level
--------------------------------

Similarly, storage coefficient :math:`S`, base level :math:`H_b` and the
pumping groundwater coefficient :math:`C_p^g` can be estimated using 
a similar ridge regression procedure:

.. math::
  :label: eq:reg_hground

  H_o = \frac{10}{S}h_w + C_p^hQ_p^g + H_b

If no pumping data are provided, :ref:`reg_hground` is solved by linear
regression.

To enable the estimation of these variables by regression,
the user needs to turn set the key ``otpi`` to true for theses parameters:

.. code-block:: toml

    [watershed.1]
    groundwater.base_level = { value = 100.0, opti = true }
    groundwater.storage.coefficient = { value = 100.0, lower = 0.10000, upper = 80.00000, opti = true, sameas = 0 }
    pumping.groundwater.coefficient = { value = 1.00000, opti = true }

.. _optimization_settings:
Optimization settings
=====================

Maximum iteration number
------------------------

.. code-block:: toml

    [optimization]
    maxit = 40

Starting and ending dates of optimization
----------------------------------------

Parameters can be optimized only an a specific period.

.. code-block:: toml

    [optimization]
    starting_date = 2000-01-01 00:00:00.000
    ending_date = 2010-12-31 00:00:00.000

River flow objective function
-----------------------------

Possible criterion for river flows are |NSE|, |KGE| and |KGE2012|, while for
groundwater levels, the only criterion available is |NSE|.

.. code-block:: toml

    [optimization]
    river_objective_function = "nse" # "kge" or "kge_2012"

River flow transformation
-------------------------

River flows can be transformed before computing the criterion. The available
transformations are "no", "square root", "inverse", "log" and "fifth root".


.. code-block:: toml

    [optimization]
    transformation = "square root" # "no", "inverse", "log" or "fifth root"

Optimization method
-------------------

All watersheds can be optimized at once, independently or by Strahler order.
One can also select specific watersheds for the optimization. 

.. code-block:: toml

    [optimization]
    method = "all" # "independent" or "strahler"

Selected watersheds for optimization
------------------------------------

.. code-block:: toml

    [optimization]
    selected_watersheds = [1, 2]

Verbosity of output
-------------------

.. code-block:: toml

    [optimization]
    verbose = false


In the example below, the optimization is done using 40 iterations. The metrics
used in the objective function are computed from 2005-01-01 to 2010-12-31.  The
river flow metric corresponds to the |NSE| using the square root of simulated
and observed river flow values. The two watershed parameters are optimized at
once.

.. code-block:: toml

    [optimization]
    selected_watersheds = [1, 2]
    verbose = false

.. _optimization_parameters:
Wateshed optimization parameters 
================================

Weights
-------

Weights allocated to the terms of the objective function are assigned per
watersheds and per type of variables:

.. code-block:: toml

    [watershed.1]
    river.weight = 1
    groundwater.weight = 0.5
    [watershed.2]
    river.weight = 2
    groundwater.weight = 1

Bounded observation values
--------------------------

Observations can be bounded in order to focus on a specific
range of observed values during the optimization procedure.

.. code-block:: toml

    [watershed.1]
    groundwater.obslim = [ 250.00000, 500.00000 ]
    river.obslim = [ 1.00000, 500.00000 ]

Observed groundwater reservoir
------------------------------

.. code-block:: toml

    [watershed.1]
    groundwater.observed_reservoir = 1

Storage coefficient optimization method
---------------------------------------

.. code-block:: toml

    [watershed.1]
    groundwater.storage.regression = true

