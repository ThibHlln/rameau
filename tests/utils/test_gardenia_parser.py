import tomlkit
import unittest
import filecmp
import os
import shutil
import pygardenia.utils as pgu


class TestGardeniaParser(unittest.TestCase):

    _versions = ('8.8.1',)
    _piezometers = (
        'buclay',
        'savigne',
        'chateauneuf',
    )

    def test_reading_legacy_gardenia_files(self):
        for vn in self._versions:
            tg = ''.join(vn.split('.'))

            for pz in self._piezometers:
                with self.subTest(version=vn, piezometer=pz):
                    # generate TOML+CSV files from RGA+GAR files
                    pgu.convert_rga_gar_to_toml(
                        rga_file=os.path.join(
                            os.path.dirname(__file__),
                            f"data/gardenia_{pz}_v{tg}.rga"
                        ),
                        gar_file=os.path.join(
                            os.path.dirname(__file__),
                            f"data/gardenia_{pz}_v{tg}.gar"
                        ),
                        toml_file=os.path.join(
                            os.path.dirname(__file__),
                            f"tmp/gardenia_{pz}_v{tg}.toml"
                        ),
                        csv_file=os.path.join(
                            os.path.dirname(__file__),
                            f"tmp/gardenia_{pz}_v{tg}.csv"
                        ),
                        gardenia_version=vn
                    )

                    # check content of TOML file
                    # (skipping comparison of paths to tree files)
                    tml1 = tomlkit.load(
                        open(os.path.join(
                            os.path.dirname(__file__),
                            f"tmp/gardenia_{pz}_v{tg}.toml"
                        ))
                    )
                    tml2 = tomlkit.load(
                        open(os.path.join(
                            os.path.dirname(__file__),
                            f"data/gardenia_{pz}_v{tg}.toml"
                        ))
                    )

                    tml1['files']['tree'] = ''
                    tml2['files']['tree'] = ''

                    self.assertEqual(tml1, tml2)

                    # check content of CSV file
                    self.assertTrue(
                        filecmp.cmp(
                            os.path.join(
                                os.path.dirname(__file__),
                                f"tmp/gardenia_{pz}_v{tg}.csv"
                            ),
                            os.path.join(
                                os.path.dirname(__file__),
                                f"data/gardenia_{pz}_v{tg}.csv"
                            )
                        )
                    )

    def test_creating_model_from_legacy_gardenia_files(self):
        for vn in self._versions:
            tg = ''.join(vn.split('.'))

            for pz in self._piezometers:
                with self.subTest(version=vn, piezometer=pz):
                    root = os.path.dirname(__file__)

                    os.chdir(os.path.join(root, 'data'))

                    pgu.create_model_from_rga_gar(
                        rga_file=f"gardenia_{pz}_v{tg}.rga",
                        gar_file=f"gardenia_{pz}_v{tg}.gar",
                        gardenia_version=vn
                    )

                    os.chdir(root)
    
    def tearDown(self):
        path = os.path.join(os.path.dirname(__file__), "tmp")
        if os.path.exists(path):
            shutil.rmtree(path)
