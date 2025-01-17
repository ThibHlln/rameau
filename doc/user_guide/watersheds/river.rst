=====
River
=====

Calculation of the river flow
=============================

:math:`Q_w` corresponds to the rainfall reaching the sub-watershed. For
computing the total river flow :math:`Q` at the outlet of the sub-watershed, one
needs to sum :math:`Q_w` with the sum of the river flow coming from the upstream
watersheds connected to the present watershed

.. math::
    :label: eq:Q

    Q = Q_w + \sum_{i=1}^{m}Q_{i} + Q_p

:math:`Q_p` corresponds to the withdrawal/injections applied to the 
outlet of the watershed.

.. _river_parameters:
Physical parameters
===================

Drainage area
-------------

For each sub-watershed characterized by a drainage area :math:`A` (km²), at each
time step :math:`\Delta t` (s), the local river flow :math:`Q_w`
(:math:`\mathrm{m^{3}.s^{-1}`) is computed from the reservoirs outputs
:math:`q_w` (mm):

.. math::
    :label: eq:Q_w

    Q_w = A(Q_{r} + \sum_{i=1}^{n}Q_{b}^{i})

with :math:`Q_r` the surface runoff from the transfer reservoir and 
:math:`Q_{b}^{n}` the base flow from the groundwater reservoir i. n 
is the total number of groundwater reservoirs.

.. code-block:: toml

    [watershed.1]
    river.area = { opti = false }

Minimum river flow
------------------

This minimum possible flow (m3/s) is the minimum value of the total flow
calculated at the sub-watershed outlet. This (constant) minimum flow may correspond
to an instream flow introduced into the watercourse by dam releases, or
guaranteed by a reduction in river pumping.

.. math::

    Q(t) = \max(Q, Q_{min})


.. code-block:: toml

    [watershed.1]
    river.minimum_riverflow = { value = 0.00000, opti = false }

Concentration time
------------------

It is the time required for an effective rain pulse to propagate to the
sub-watershed outlet.

A time concentration :math:`t_c`can be applied to :math:`Q_w` in
order to delay the flow. In this case, :ref:`eq:Q_w` becomes:

.. math::

    Q_w(t) = A(Q_{r}(t-t_c) + \sum_{i=1}^{n}Q_{b}^{i}(t-t_c))

.. code-block:: toml

    [watershed.1]
    river.concentration_time = { lower = 0.00000, upper = 10.00000, opti = true, sameas = 0 }

Propagation time
----------------

The propagation time :math:`t_p` corresponds to the time required to the
upstream river flows to reach the outlet of the current watershed. In this
case, :ref:`eq:Q` becomes:

.. math::

    Q(t) = Q_w(t) + \sum_{i=1}^{m}Q_{i}(t-t_p) + Q_p(t)

.. code-block:: toml

    [watershed.1]
    river.propagation_time = { lower = 0.00000, upper = 15.00000, sameas = 0 }

River optimization settings
===========================

See `_optimization_parameters` for more informations.

.. code-block:: toml

    [watershed.1]
    river.weight = 5.00000
    river.obslim = [ 0.00000, 0.00000 ]