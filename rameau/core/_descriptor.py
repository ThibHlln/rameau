# Copyright 2025, BRGM
# 
# This file is part of Rameau.
# 
# Rameau is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License as published by the Free Software
# Foundation, either version 3 of the License, or (at your option) any later
# version.
# 
# Rameau is distributed in the hope that it will be useful, but WITHOUT ANY
# WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
# PARTICULAR PURPOSE. See the GNU General Public License for more details.
# 
# You should have received a copy of the GNU General Public License along with
# Rameau. If not, see <https://www.gnu.org/licenses/>.
#

class _BoolDescriptor():
    """
    Bool descriptor.
    """
    def __init__(self, id):
        self._id = id

    def __get__(self, instance, type=None) -> bool:
        return instance._m.getBool(self._id)
    
    def __set__(self, instance, value) -> None:
        instance._m.setBool(value, self._id)


class _FloatDescriptor():
    """
    Float descriptor.
    """
    def __init__(self, id):
        self._id = id

    def __get__(self, instance, type=None) -> float:
        return instance._m.getFloat(self._id)
    
    def __set__(self, instance, value) -> None:
        instance._m.setFloat(value, self._id)

class _IntDescriptor():
    """
    Integer descriptor.
    """
    def __init__(self, id):
        self._id = id

    def __get__(self, instance, type=None) -> int:
        return instance._m.getInt(self._id)
    
    def __set__(self, instance, value) -> None:
        instance._m.setInt(value, self._id)
