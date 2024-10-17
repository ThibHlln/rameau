.. currentmodule:: pygardenia.core
.. default-role:: obj

==============
Soil reservoir
==============

Thornthwaite model
------------------

The Thornthwaite model takes as input rainfall :math:`R` (mm) and |PET|
:math:`E_p` (mm) to calculate effective rainfall :math:`R_e` (mm),
|AET| :math:`E_a` (mm) and |UPET| :math:`E_u` (mm).

Let be :math:`S` (mm) the water level reservoir (soil moisture storage).
:math:`A` (mm) is the soil water holding capacity corresponding to the
maximum water level allowed in the reservoir.

First we consider :math:`R > E_p`. Then

.. math::

    E_a & = E_p \\
    E_u & = 0 \\
      S & = S + R - E_p.

If :math:`S > A` then

.. math::

    R_e & = S - A \\
      S & = A

else :math:`R_e = 0`.

Conversely, if :math:`E_p > R` then

.. math::

    E_a & = min(R + S, E_p) \\
      S & = max(0, S - R + E_p) \\
    E_u & = max(0, E_p - E_a) \\
    R_e & = 0.

Using a configuration TOML file
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

The following key have to be filled in for setting up a thornthwaite 
reservoir

.. code-block:: toml

    [watershed.1]
    thornthwaite.capacity = { value = 150.0, opti= true, lower = 0, upper = 500 } 

Using the API
^^^^^^^^^^^^^

In the API, soil reservoir using thornthwaite mode are created as follows:

>>> sw = pg.ThornthwaiteReservoir(capacity=150.0, h=100)
>>> sw.h
100.0

Now we introduce 150 mm of rainfall and 10 mm of |PET| and we produce
effective rainfall and |AET|:
>>> sw.production(150, 10)
{'effective_rainfall':90.0, 'aet':10.0, 'unsatisfied_pet':0.0}

Look how the reservoir level h has changed:
>>> sw.h
150.0

See `ThornthwaiteReservoir` for more details.

GR3 model
---------

The GR3 model takes as input rainfall :math:`R` (mm) and |PET|
:math:`E_p` (mm). The soil water holding capacity :math:`A` (mm)
is the maximum water level allowed in the reservoir and
:math:`S` (mm) is the water level of the reservoir.

If :math:`R \gt E_p`, the amount of water that effectively feeds the
soil reservoir over a time step is equal to :math:`R'=R - E_p`. Then,
the effective rainfall :math:`R_e` (mm) is computed as follows:

.. math::

    R_e = \left ( \frac{S}{A} \right )^2 R'

and the complement to 1 of this fraction :math:`(1 - \left (
\frac{S}{A})^2 \right )R'` will contribute to varying :math:`S`. For an
elementary amount of rainfall :math:`dR'`
:cite:p:`1995:makhlouf_relation`:

.. math::

    dS = \left ( 1 - \left ( \frac{S}{A} \right )^2 \right )dR'.

By integrating this equation over the time step:

.. math::

    S_2 = \frac{
            S_1 + A\tanh \left ( \frac{R'}{A} \right )
        }{
            1 + \frac{S_1}{A}\tanh \left (\frac{R'}{A} \right )
        }.

with :math:`S_1` and :math:`S_2` the water level before and after the
time step respectively. |AET| :math:`E_a` (mm) and |UPET| :math:`E_u`
(mm) are calculated as follows:

.. math::

    E_a & = E_p \\
    E_u & = 0.
    
Conversely, if :math:`R < E_p`, the soil reservoir is subject to the
|PET| :math:`E'=R-E_p` and 

.. math::

    E_a = \frac{S}{A} \left (2 - \frac{S}{A} \right )E'.

For an elementary change of |PET| :math:`dE` the reduction of :math:`S`
is expressed as follows :cite:p:`1995:makhlouf_relation`:

.. math::

    dS = -\frac{S}{A} \left (2 - \frac{S}{A} \right )dE.

By integrating this equation over the time step:

.. math::
    :label: eq_s2

    S_2 = S_1\frac{
        1 - \tanh \left ( \frac{E'}{A} \right )
        } {
            1 + \left (1 - \frac{S}{A} \right )
                \tanh \left (\frac{E'}{A} \right )
        }

and then, to be sure that the reservoir level is always positive:

.. math::

    S_2 = max(0, S_2)
    E_a = R - (S_2 - S_1)
    E_u = E_p - E_a.

In |pygardenia|, it is possible to tigger the |AET| decrease depending on 
the reservoir saturation only when this latter is lower than 50% of 
his capacity. In this case, we have:

.. math:: 

    A_{lim} = 0.5A

If :math:`S_1 > A_{lim}`, |PET| is fully satisfied similarly to the Thornthwaite
model:

    S_2 = S_1 - E'

Else, :math:`S_2` is computed using Equation :eq:`eq_s2` replacing :math:`A` by
:math:`A_{lim}`

Using a configuration TOML file
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

The following key have to be filled in for setting up a GR3
reservoir:

.. code-block:: toml

    [watershed.1]
    progressive.capacity = { value = 150.0, opti= true, lower = 0, upper = 500 } 
    progressive.pet_decrease = False

If ``pet_decrease`` is ``True``, the GR3 formulation to compute |AET| is
triggered only if the reservoir saturation is lower than 50% of his capacity.

Using the API
^^^^^^^^^^^^^

In the API, soil reservoir using GR3 model are created as follows:

>>> sw = pg.ProgressiveReservoir(capacity=150.0, h=100)
>>> sw.h
100.0

Now we introduce 150 mm of rainfall and 10 mm of |PET| and we produce
effective rainfall and |AET|:
>>> sw.production(150, 10)
{'effective_rainfall':30.178375244140625, 'aet':10.0, 'unsatisfied_pet':0.0}

Look how the reservoir level h has changed:
>>> sw.h
109.82162475585938

For more details, see `ProgressiveReservoir` for more details.
