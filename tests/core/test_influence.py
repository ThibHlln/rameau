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
import unittest

from rameau import Influence, Parameter
from rameau.core.pumping import PumpingReservoir


class TestInfluence(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        ref = Parameter(value=0.3, lower=0.1, upper=0.5, opti=True, sameas=1)
        ref2 = PumpingReservoir(
            halflife_rise=ref, coefficient=ref
        )
        ref3 = PumpingReservoir(
            halflife_fall=ref, halflife_rise=ref, coefficient=ref
        )
        cls.refs = dict(groundwater=[ref2, ref3])

    def test_is_instance(self):
        foo = Influence()
        self.assertIsInstance(foo, Influence)

    def test_properties_instances(self):
        foo = Influence(**self.refs)
        toto = foo.groundwater
        self.assertIsInstance(toto, list)
        self.assertIsInstance(toto[0], PumpingReservoir)
    
    def test_properties_values(self):
        foo = Influence(**self.refs)
        self.assertEqual(foo["groundwater"], self.refs["groundwater"])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        with self.assertRaises(TypeError):
            Influence(**{"groundwater":DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = Influence(**self.refs)
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)