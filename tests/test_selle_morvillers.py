import unittest
import os
import pyavengers

#doc = {
#    "name": "simulation",
#    "optimization": {
#        "maxit": 200,
#        "starting-date": datetime(1989, 1, 1),
#    },
#    "files": {
#        "evapotranspiration":"pyavengers/tests/selle_morvillers/etp_moy_9_stat_selle_1985_2003.prn",
#        "rainfall": "pyavengers/tests/selle_morvillers/pluv_moy_9_stat_selle_1985_2003.prn",
#        "tree": "pyavengers/tests/selle_morvillers/selle_et_morvillers.csv",
#        "river-observation": "pyavengers/tests/selle_morvillers/debit_selle_plachy_1985_2003.prn",
#        "groundwater-observation": "pyavengers/tests/selle_morvillers/niv_morvillers_00608X0028_1985_2003.prn"
#    },
#    "basin": {
#        "all": {
#            "river" : {
#                "weight": 1,
#                "area": dict(value=524),
#                "minimum-riverflow":dict(value=0),
#                "concentration-time": dict(value=0, opti=0, min=0.1, max=45),
#                "propagation-time": dict(value=0, opti=0),
#            },
#            "thornthwaite" : {
#                "capacity": dict(value=0.1, opti=1, min=0.1, max=350)
#            },
#            "progressive" : {
#                "capacity": dict(value=180, opti=1, min=0.1, max=650)
#            },
#            "transfer" : {
#                "runoff-seepage": dict(value=600, opti=1, min=5, max=9999),
#                "halflife-seepage": dict(value=5, opti=1, min=0.15, max=50),
#            },
#            "groundwater" : {
#                "watertable-reservoir": 1,
#                "weight" : 1,
#                "baselevel" : dict(value=125, opti=1),
#                "storage" : {
#                    "regression": True,
#                    "coefficient": dict(value=1, opti=1, min=0.02, max=50)
#                },
#            "1": {
#                "halflife-baseflow": dict(value=20, opti=1, min=0.1, max=70),
#            }
#            }
#        }
#    }
#}

TOML_FILENAME = os.path.join(os.path.dirname(__file__), 'data/selle_morvillers/selle_morvillers.toml')

class TestSelleMorvillers(unittest.TestCase):
    def setUp(self):
        self.toml = TOML_FILENAME
        self.cwd = os.getcwd()
        os.chdir(os.path.dirname(self.toml))
    
    def test_optimize_model(self):
        model = pyavengers.create_model(TOML_FILENAME)
        model.optimize_model()
        model.run_model()
        oc = model.get_opti_control()
        for crit in oc.crit_gw:
            self.assertIs(type(crit.nash), float)
        for crit in oc.crit_riv:
            self.assertIs(type(crit.nash), float)
            self.assertIs(type(crit.kge), float)
            self.assertIs(type(crit.kge_2012), float)
            self.assertIs(type(crit.nash_sqrt), float)
            self.assertIs(type(crit.kge_sqrt), float)
            self.assertIs(type(crit.kge_2012_sqrt), float)
            self.assertIs(type(crit.ratio), float)
    
    def tearDown(self):
        os.chdir(self.cwd)