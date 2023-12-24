"""This module contains the FilePaths class in Pygardenia.

.. codeauthor:: J.P. Vergnes, BRGM French Geological Survey.
"""

from pygardenia.wrapper import CFiles

from pygardenia.core._abstract_wrapper import AbstractWrapper
from pygardenia.core._utils import _check_str

class FilePaths(AbstractWrapper):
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
        self._m = CFiles()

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
    
    @property
    def rainfall(self):
        return self._m.rainfall
    
    @rainfall.setter
    def rainfall(self, v: str):
        self._m.rainfall = v

    @property
    def pet(self):
        return self._m.pet
    
    @pet.setter
    def pet(self, v: str):
        self._m.pet = v

    @property
    def snow(self):
        return self._m.snow
    
    @snow.setter
    def snow(self, v: str):
        self._m.snow = v

    @property
    def temperature(self):
        return self._m.temperature
    
    @temperature.setter
    def temperature(self, v: str):
        self._m.temperature = v

    @property
    def riverobs(self):
        return self._m.riverobs
    
    @riverobs.setter
    def riverobs(self, v: str):
        self._m.riverobs = v

    @property
    def riverpumping(self):
        return self._m.riverpumping
    
    @riverpumping.setter
    def riverpumping(self, v: str):
        self._m.riverpumping = v

    @property
    def groundwaterobs(self):
        return self._m.groundwaterobs
    
    @groundwaterobs.setter
    def groundwaterobs(self, v: str):
        self._m.groundwaterobs = v

    @property
    def groundwaterpumping(self):
        return self._m.groundwaterpumping
    
    @groundwaterpumping.setter
    def groundwaterpumping(self, v: str):
        self._m.groundwaterpumping = v

    @property
    def tree(self):
        return self._m.tree
    
    @tree.setter
    def tree(self, v: str):
        self._m.tree = v

    @property
    def states(self):
        return self._m.states
    
    @states.setter
    def states(self, v: str):
        self._m.states = v