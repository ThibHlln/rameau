import unittest

from pygardenia.core import Parameter, OverflowParameters, TransferReservoir

class TestTransferReservoir(unittest.TestCase):
    def setUp(self):
        ref = Parameter(value=0.3, lower=0.1, upper=0.5, opti=True, sameas=1)
        overflow = OverflowParameters(threshold=ref, halflife=ref)
        self.refs = {
            "halflife":ref, 
            "runsee": ref,
            "overflow":overflow
        }

    def test_is_instance(self):
        foo = TransferReservoir()
        self.assertIsInstance(foo, TransferReservoir)

    def test_properties_instances(self):
        instances = {
            "halflife":Parameter, 
            "runsee": Parameter,
            "overflow": OverflowParameters
        }
        for key in TransferReservoir._computed_attributes:
            with self.subTest(key):
                foo = TransferReservoir(**{key:self.refs[key]})
                self.assertIsInstance(getattr(foo, key), instances[key])
    
    def test_properties_values(self):
        foo = TransferReservoir(**self.refs)
        for key in TransferReservoir._computed_attributes:
            self.assertEqual(foo[key], self.refs[key])
    
    def test_init_type_error(self):
        class DummyType:
            pass
        for key in TransferReservoir._computed_attributes:
            with self.subTest(key):
                with self.assertRaises(TypeError):
                    TransferReservoir(**{key:DummyType()})
    
    def test_pickle(self):
        import pickle
        foo = TransferReservoir(**self.refs)
        foo_data = pickle.dumps(foo)
        foo_new = pickle.loads(foo_data)
        self.assertEqual(foo, foo_new)