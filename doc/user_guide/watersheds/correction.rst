.. _correction_parameters:
=====================
Correction parameters
=====================

Correction factor of drainage area 
----------------------------------

Factor correcting the drainage area of the watershed (-). Should be
optimized only when drainage area is poorly known (e.g. loss in karstic
watershed, multiple watershed outlets, water source supply).

.. code-block:: toml

    [watershed.1]
    correction.area = { value = 1.0, opti = false, lower = -0.9, upper = 1.1, sameas = 0 }

Correction factor of rainfall
-----------------------------

Rainfall correction factor (%) designed to compensate for any poor
representativeness of observed rainfall data obtained from scattered
meteorological stations. This correction is applied at all time steps. Should be
optimized only when rainfall is poorly known (e.g. mountainous areas).

.. code-block:: toml

    [watershed.1]
    correction.rainfall = { value = 0.0, opti = false, lower = -10.0, upper = 10.0, sameas = 0 }

Correction factor of |PET|
--------------------------

|PET| correction factor (%) designed to compensate for any poor
representativeness of observed |PET| data obtained from scattered
meteorological stations. This correction is applied at all time steps.

.. code-block:: toml

    [watershed.1]
    correction.pet = { value = 0.0, opti = false, lower = -20.0, upper = 20.0, sameas = 0 }