from typing import Optional
import pygardenia as pg
from pydantic import BaseModel

class Files(BaseModel):
    """
    Files class.

    :param rainfall: Defaults to ''.
    :param pet: Defaults to ''.
    :param temperature: Defaults to ''.
    :param snow: Defaults to ''.
    :param riverobs: Defaults to ''.
    :param riverpumping: Defaults to ''.
    :param groundwaterobs: Defaults to ''.
    :param groundwaterpumping: Defaults to ''.
    :param tree: Defaults to ''.
    """
    rainfall: str = ''
    pet: str = ''
    temperature: str = ''
    snow: str = ''
    riverobs: str = ''
    riverpumping: str = ''
    groundwaterobs: str = ''
    groundwaterpumping: str = ''
    tree: str = ''
    