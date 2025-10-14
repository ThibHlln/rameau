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

from rameau.core import FilePaths

class TestFilePaths(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        txt = 'foé'
        cls.refs = {
            "rainfall":txt,
            "pet":txt,
            "temperature":txt,
            "snow":txt,
            "riverobs":txt,
            "riverpumping":txt,
            "groundwaterobs":txt,
            "groundwaterpumping":txt,
            "tree":txt,
            "states":txt,
            "groundwaterinfluences":[txt, txt]
        }

    def test_properties_instances(self):
        insts = {
            "rainfall":str,
            "pet":str,
            "temperature":str,
            "snow":str,
            "riverobs":str,
            "riverpumping":str,
            "groundwaterobs":str,
            "groundwaterpumping":str,
            "tree":str,
            "states":str,
            "groundwaterinfluences":list
        }
        foo = FilePaths(**self.refs)
        for key in FilePaths._computed_attributes:
            with self.subTest(key):
                self.assertIsInstance(getattr(foo, key), insts[key])
    
    def test_properties_values(self):
        foo = FilePaths(**self.refs)
        for key in FilePaths._computed_attributes:
            with self.subTest(key):
                self.assertEqual(foo[key], self.refs[key])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in FilePaths._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    FilePaths(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = FilePaths(**self.refs)
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)

    def test_empty_gwinfluences(self):
        foo = FilePaths()
        self.assertEqual(foo.groundwaterinfluences, [])