============
Optimization
============

|pygardenia| uses a modified version of the Rosenbrock method
:cite:p:`1960:rosenbrock_automatic` to optimize physical parameter values by
confonting simulated hydrological variables against observations. The Rosenbrock
method is a bound-constrained iterative numerical method used to find the minium
of an objective function in a multidimensional space. In |pygardenia|, the
global objective function :math:`F` that is minimized is written as a weighted 
average:

.. math::

    F = \sum_{i=1}^{n}{\frac{F_{q}^{i}P_{q}^{i} + F_{h}^{i}P_{h}^{i}}{P_{q}^{i} + P_{h}^{i}}

with

* :math:`F_{q}^{i}` the fit criterion between observed and simulated river flows of the
  i:sup:`th` watershed.
* :math:`P_{q}^{i}` the weight allocated to the fit criterion :math:`F_{q}^{i}`
* :math:`F_{h}^{i}` the fit criterion between observed and simulated groundwater
  levels of the i:sup:`th` watershed.
* :math:`P_{h}^{i}` the weight allocated to the fit criterion :math:`F_{h}^{i}`

In our example, the optimization is done using 40 iterations. The metrics
used in the objective function are computed from 2005-01-01 to 2010-12-31. 
The river flow metric corresponds to the |NSE| using the square root of
simulated and observed river flow values. The two watershed parameters 
are optimized at once.

.. code-block:: toml

    [optimization]
    maxit = 40
    river_objective_function = "nse"
    starting_date = 2000-01-01 00:00:00.000
    ending_date = 2010-12-31 00:00:00.000
    transformation = "square root"
    method = "all"
    selected_watersheds = [1, 2]
    verbose = false
