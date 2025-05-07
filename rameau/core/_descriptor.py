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

_doc_pattern = """{0}

Returns
-------
`{1}`
"""

class _AbstractDescriptor():
    def __init__(self, id, doc=None, type='') -> None:
        self._id = id
        if doc:
            self.__doc__ = _doc_pattern.format(doc, type)


class _BoolDescriptor(_AbstractDescriptor):
    """
    Bool descriptor.
    """
    def __init__(self, id, doc=None) -> None:
        super().__init__(id, doc=doc, type='bool')

    def __get__(self, instance, type=None) -> bool:
        return instance._m.getBool(self._id)
    
    def __set__(self, instance, value) -> None:
        instance._m.setBool(value, self._id)


class _FloatDescriptor(_AbstractDescriptor):
    """
    Float descriptor.
    """
    def __init__(self, id, doc=None) -> None:
        super().__init__(id, doc=doc, type='float')

    def __get__(self, instance, type=None) -> float:
        return instance._m.getFloat(self._id)
    
    def __set__(self, instance, value) -> None:
        instance._m.setFloat(value, self._id)

class _IntDescriptor(_AbstractDescriptor):
    """
    Integer descriptor.
    """
    def __init__(self, id, doc=None) -> None:
        super().__init__(id, doc=doc, type='int')

    def __get__(self, instance, type=None) -> int:
        return instance._m.getInt(self._id)
    
    def __set__(self, instance, value) -> None:
        instance._m.setInt(value, self._id)

class _DerivedTypeDecriptor(_AbstractDescriptor):
    """
    Derived type descriptor.
    """
    def __init__(self, id, obj, doc=None) -> None:
        self._obj = obj
        super().__init__(id, doc=doc, type=obj._doc_type)

    def __get__(self, instance, type=None):
        b = self._obj.__new__(self._obj)
        b._m = instance._m.getDerivedType(self._id)
        return b
    
    def __set__(self, instance, value):
        instance._m.setDerivedType(value._m, self._id)
