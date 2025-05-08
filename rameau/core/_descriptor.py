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
    def __init__(self, id, obj, doc=None) -> None:
        self._id = id
        if doc:
            self.__doc__ = _doc_pattern.format(doc, obj.__name__)


class _BoolDescriptor(_AbstractDescriptor):
    """
    Bool descriptor.
    """
    def __init__(self, id, doc=None) -> None:
        super().__init__(id, bool, doc=doc)

    def __get__(self, instance, type=None) -> bool:
        return instance._m.getBool(self._id)
    
    def __set__(self, instance, value) -> None:
        instance._m.setBool(value, self._id)


class _FloatDescriptor(_AbstractDescriptor):
    """
    Float descriptor.
    """
    def __init__(self, id, doc=None) -> None:
        super().__init__(id, float, doc=doc)

    def __get__(self, instance, type=None) -> float:
        return instance._m.getFloat(self._id)
    
    def __set__(self, instance, value) -> None:
        instance._m.setFloat(value, self._id)

class _IntDescriptor(_AbstractDescriptor):
    """
    Integer descriptor.
    """
    def __init__(self, id, doc=None) -> None:
        super().__init__(id, int, doc=doc)

    def __get__(self, instance, type=None) -> int:
        return instance._m.getInt(self._id)
    
    def __set__(self, instance, value) -> None:
        instance._m.setInt(value, self._id)

class _DerivedTypeDecriptor(_AbstractDescriptor):
    """
    Derived type descriptor.
    """
    def __init__(self, id, obj, doc=None) -> None:
        super().__init__(id, obj, doc=doc)
        self._obj = obj

    def __get__(self, instance, type=None):
        b = self._obj.__new__(self._obj)
        meth = getattr(instance._m, f"get{self._obj.__name__}")
        b._m = meth(self._id)
        return b
    
    def __set__(self, instance, value):
        meth = getattr(instance._m, f"set{self._obj.__name__}")
        meth(value._m, self._id)

class _StrDescriptor(_AbstractDescriptor):
    """
    Str descriptor.
    """
    def __init__(self, id, doc=None) -> None:
        super().__init__(id, str, doc=doc)

    def __get__(self, instance, type=None) -> str:
        return instance._m.getString(self._id)
    
    def __set__(self, instance, value) -> None:
        instance._m.setString(value, self._id)

class _VectorDescriptor(_AbstractDescriptor):
    """
    Vector descriptor.
    """
    def __init__(self, id, obj, doc=None) -> None:
        super().__init__(id, list, doc=doc)
        self._obj = obj

    def __get__(self, instance, type=None):
        if self._obj == int:
            return instance._m.getVectorInt(self._id)
        elif self._obj == float:
            return instance._m.getVectorFloat(self._id)
    
    def __set__(self, instance, value) -> None:
        if self._obj == int:
            instance._m.setVectorInt(value, self._id)
        elif self._obj == float:
            instance._m.setVectorFloat(value, self._id)
