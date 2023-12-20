"""This module contains the FilePaths class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from pygardenia.wrapper import CFiles

from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia._utils import _check_str

class FilePaths(CFiles, AbstractWrapper):
    """Class that initiates a set of file paths.
    
    Parameters
    ----------
    rainfall: str, optional
    pet: str, optional
    temperature: str, optional
    snow: str, optional
    riverobs: str, optional
    groundwaterobs: str, optional
    riverpumping: str, optional
    groundwaterpumping: str, optional
    tree: str, optional
    states: str, optional
    """

    _computed_attributes = (
        "rainfall", "pet", "temperature",
        "snow", "riverobs", "riverpumping",
        "groundwaterobs", "groundwaterpumping",
        "tree", "states"
    )

    def __init__(
            self,
            rainfall: str = '',
            pet: str = '',
            temperature: str = '',
            snow: str = '',
            riverobs: str = '',
            riverpumping: str = '',
            groundwaterobs: str ='',
            groundwaterpumping: str = '',
            tree: str = '',
            states: str =''
        ) -> None: 
        super().__init__()

        _check_str(rainfall)
        self.rainfall = rainfall
        _check_str(pet)
        self.pet = pet
        _check_str(snow)
        self.snow = snow
        _check_str(temperature)
        self.temperature = temperature
        _check_str(tree)
        self.tree = tree
        _check_str(riverobs)
        self.riverobs = riverobs
        _check_str(riverpumping)
        self.riverpumping = riverpumping
        _check_str(groundwaterobs)
        self.groundwaterobs = groundwaterobs
        _check_str(groundwaterpumping)
        self.groundwaterpumping = groundwaterpumping
        _check_str(states)
        self.states = states