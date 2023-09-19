import warnings
import datetime
import pandas as pd
import re
import pygardenia.wrappers.mod_main as main
import copy
import tempfile
from pygardenia.wrappers._keywords import get_keywords

def convert_v73c(file_eros, file_toml, file_tree, encoding='latin-1'):
    par = ParseEros73c(file_eros, encoding)
    par.parse_eros()
    df = par.parse_arbros()
    df.to_csv(file_tree, index=False, sep=' ')
    par.racine['files']["tree"] = file_tree
    par.parse_ros()
    with tempfile.NamedTemporaryFile('w', delete=False) as fp:
        par.write_to_toml(fp)
        main.update_to_toml(fp.name, file_toml)

def lint(line):
    return int(line.split("=")[0])

def lfloat(line):
    return float(line.split("=")[0])

def lstr(line):
    return str(line.split("=")[0].strip())

def llogical(line):
    n = int(line.split("=")[0])
    if n == 0:
        return False
    else:
        return True

def lfloat_minmax(line):
    min, max = re.findall("(.*)=Min.*Max =(.*)$", line)[0]
    return float(min.strip()), float(max.strip())

def lfloat_valopt(line):
    min, opt = re.findall("([^=]*)=.*Opti=(.*)$", line)[0]
    if int(opt.strip()) == 0:
        opt = False
    else:
        opt = True
    return float(min.strip()), opt

def lfloat_valoptmem(line):
    min, opt, mem = re.findall("([^=]*)=.*Opti=(.*)Même_Que=(.*)$", line)[0]
    if int(opt.strip()) == 0:
        opt = False
    else:
        opt = True
    return float(min.strip()), opt, int(mem.strip())

class ParseEros73c():
    def __init__(self, filename, encoding):
        self._keys = get_keywords()
        self.feros = filename
        self.racine = {
            self._n[47]:{},
            self._n[48]:{},
            self._n[45]:{},
            self._n[46]:{}
        }
        self.encoding = encoding

    def parse_arbros(self):
        with open(self.farbros, 'r', encoding=self.encoding) as f:
            for line in f:
                if "Fin du texte libre" in line:
                    break
            header = f.readline().split()[1:]
            df = pd.read_csv(
                f,
                skipfooter=1,
                engine='python',
                delim_whitespace=True,
                header=None
            )
            df.columns = header
        df = df.loc[:, ["Num_Ord", "Num_Aval", "Jonction", "Nom_Bassin"]]
        df.columns = ["Watershed", "Downstream", "Confluence", "Name"]
        return df

    def parse_eros(self):
        files = {}
        forecast_files = {}
        with open(self.feros, 'r', encoding=self.encoding) as f:
            for line in f:
                if "Fin du texte libre" in line:
                    break
            f.readline() # Nom générique 
            self.farbros = lstr(f.readline())
            self.fros = lstr(f.readline())
            files[self._keys["yrainfall"]] = lstr(f.readline())
            files[self._keys["ypet"]] = lstr(f.readline())
            files[self._keys["yriverobs"]] = lstr(f.readline())
            files[self._keys["ygwobs"]] = lstr(f.readline())
            files[self._keys["ytemperature"]] = lstr(f.readline())
            files[self._keys["ysnow"]] = lstr(f.readline())
            forecast_files[self._keys["yrainfall"]] = lstr(f.readline())
            forecast_files[self._keys["ypet"]] = lstr(f.readline())
            forecast_files[self._keys[k["ytemperature"]]] = lstr(f.readline())
            forecast_files[self._keys[k["ysnow"]]] = lstr(f.readline())
            files[self._keys["yriverpumping"]] = lstr(f.readline())
            files[self._keys["ygwpumping"]] = files[self._keys["yriverpumping"]]
            f.readline() # Etat du réservoir sol progressif
            f.readline() # Applications d'engrais
            f.readline() # Besoins en NO3 des cultures
            f.readline() # Résidus en NO3 après récolte
            f.readline() # Minéralisation du sol
            f.readline() # Concentration en NO3 dans les rivières
            f.readline() # Concentration en NO3 dans les nappes
            mailles = f.readline() # Mailles mmétéo
            f.readline() # Etats initiaux
            f.readline() # Pourcentages de Cultures
        self.racine[self._keys["yfiles"]]= files
        self.racine[self._keys["forecast"]][self._keys["yfiles"]] = forecast_files

    def parse_ros(self):
        k = self._keys
        base = {
            k["yriver"]:{},
            k["ythornthwaite"]:{},
            k["yprogressive"]:{},
            k["ygroundwater"]:{
                k["ystorage"]:{},
                "1":{
                    k["yoverflow"]:{}
                },
                "2":{},
            },
            k["ycorrection"]:{},
            k["ysnow"]:{
                k["ycorrection"]:{},
                k["ydegreeday"]:{}
            },
            k["ytransfer"]:{
                k["yoverflow"]:{}
            },
            k["ypumping"]:{
                k["yriver"]:{},
                k["ygroundwater"]:{}
            }
        }
        basins = {}
        basin_all = copy.deepcopy(base)
        with open(self.fros, 'r', encoding=self.encoding) as f:
            for line in f:
                if "Fin du texte libre" in line:
                    break

            f.readline() # *** Paramètres généraux
            nyear = lint(f.readline())
            hydro = lint(f.readline())
            fyear = lint(f.readline())
            start = lint(f.readline())
            if hydro == 1:
                starting_date = datetime.datetime(fyear + start, 8, 1)
            else:
                starting_date = datetime.datetime(fyear + start, 1, 1)
            self.racine[k["yoptimization"]][k["ystarting_date"]] = starting_date
            self.racine[k["yoptimization"]][k["ycycles"]] = lint(f.readline())
            final = lint(f.readline())
            if (final < 0):
                if hydro == 1:
                    ending_date = datetime.datetime(-final + start, 7, 31)
                else:
                    ending_date = datetime.datetime(-final + start, 12, 31)
                self.racine[k["yoptimization"]][k["yending_date"]] = ending_date
            else:
                if nyear == 0:
                    warnings.warn("Nombre d'années finales à ignorer' skipped", Warning)
                else:
                    ending_date = datetime.datetime(start + nyear - final, 12, 31)
                    self.racine[k["yoptimization"]][k["yending_date"]] = ending_date.isoformat()
            f.readline() # Dessin
            basin_all[k["yriver"]][k["yweight"]] = lint(f.readline())
            basin_all[k["ygroundwater"]][k["yweight"]] = lint(f.readline())
            f.readline() # Calcul des débits
            f.readline() # Calcul des niveaux de nappe
            f.readline() # Pas de temps des données
            f.readline() # Format des données
            f.readline() # Schéma de calcul
            basin_all[k["yprogressive"]][k["ypet_decrease"]] = llogical(f.readline())
            f.readline() # Schéma à taux de ruissellement constant
            f.readline() # Schéma d'échange souterrain extérieur
            f.readline() # Prise en compte de la neige
            f.readline() # Précipitaiton neigeuses dans un fichier
            f.readline() # Nombre d'années de données pour la prévi
            print("Warning: 'Nombre d'années finales à ignorer' skipped")
            f.readline() # Date de la première année
            self.racine[k["yforecast"]][k["yforecast"]] = llogical(f.readline())
            if self.racine[k["yforecast"]][k["yforecast"]]:
                warnings.warn("All parameteres related to forecast are skipped", Warning)
            f.readline() # Méthode de correction des écarts de prévi
            f.readline() # Jour de prévi
            f.readline() # Mois (ou pdt) de prévi
            f.readline() # Portée de prévi
            f.readline() # Taux de réajustement

            f.readline() # *** Durée du pas de temps
            unit = lstr(f.readline())
            step = lfloat(f.readline())
            day = lint(f.readline())
            month = lint(f.readline())
            hour = lint(f.readline())
            minute = lint(f.readline())
            if unit != 'Standard' and fyear != 0 and month != 0 and day !=0:
                starting_date = datetime.datetime(fyear, month, day, hour, minute)
                self.racine[k["yinput_format"]][k["starting_date"]] = starting_date.isoformat()
                if unit.startswith("sec"):
                    self.racine[k["yinput_format"]][k["ystep"]] = {k['yseconds']:step}
                elif unit.startswith("minu"):
                    self.racine[k["yinput_format"]][k["ystep"]] = {k['yminutes']:step}
                elif unit.startswith("heu"):
                    self.racine[k["yinput_format"]][k["ystep"]] = {k['yhours']:step}
                elif unit.startswith("jou"):
                    self.racine[k["yinput_format"]][k["ystep"]] = {k['ydays']:step}

            f.readline() # *** Paramètres généraux de la simulation
            f.readline() # Sauvegarde de la pluie efficace
            f.readline() # Sauvegarde des débits
            f.readline() # Sauvegarde des débits
            f.readline() # Ecriture sur listing
            f.readline() # Dessin
            f.readline() # Ecriture de contrôle
            f.readline() # Génération d'un listing
            tran = lint(f.readline()) # Transformation du débit
            if tran == 97:
                self.racine[k["yoptimization"]][k["ytransformation"]] = "log"
            elif tran == 99:
                self.racine[k["yoptimization"]][k["ytransformation"]] = "square root"
            f.readline() # minmisation du biais sur les débits
            self.racine[k["yoptimization"]][k["ymaxit"]] = lint(f.readline())
            f.readline() # Nombre de cycles de calibration
            f.readline() # Schéma de calibration
            f.readline() # Sauvegarde des termes du bilan global
            f.readline() # Numéro du bassin dont on sauvegarde les termes du bilan
            f.readline() # Sauvegarde des composantes de débit
            f.readline() # Bassins versants tous indépendants
            f.readline() # Sauvegarde des débits locaux
            meteo = lint(f.readline())
            if meteo > 0:
                self.racine[k["yinput_format"]][k["ymeteo_files"]] = True
            f.readline() # Sauvegarde de la météo pondérée
            f.readline() # Couplage avec le coupleur openpalm
            f.readline() # Restart à partir des états de réservoirs

            line = f.readline() # ** Paramètres généraux pour le transfert de Nitrates
            for _ in range(12):
                f.readline()

            f.readline() # *** Bornes des paramètres hydroclimatiques
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ycorrection"]][k["yrainfall"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ycorrection"]][k["ypet"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ythornthwaite"]][k["ycapacity"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["yprogressive"]][k["ycapacity"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ytransfer"]][k["yrunsee"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ytransfer"]][k["yhalflife"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ygroundwater"]]["1"][k['ybaseflow']] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ygroundwater"]]["1"][k['ydrainage']] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ygroundwater"]]["1"][k['yoverflow']][k["ythreshold"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ygroundwater"]]["2"][k['ybaseflow']] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["yriver"]][k["yconc"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ygroundwater"]]["1"][k['yexchanges']] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["yriver"]][k["yprop"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ytransfer"]][k["yoverflow"]][k["ythreshold"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ytransfer"]][k["yoverflow"]][k["yhalflife"]] = {k["ymin"]:min, k["ymax"]:maxi}
            f.readline() # Temps de demi décroissance maximal du ruissellement
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ycorrection"]][k["yarea"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ygroundwater"]][k["ystorage"]][k["ycoefficient"]] = {k["ymin"]:min, k["ymax"]:maxi}

            f.readline() # *** Bornes des paramètres de fonte de neige
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ysnow"]][k["ycorrection"]][k["ytemperature"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ysnow"]][k["yretention"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline()) # Facteur d'évaporation de la neige
            basin_all[k["ysnow"]][k["ycorrection"]][k["ypet"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline()) # Correction de fonte de neige par pluie
            basin_all[k["ysnow"]][k["ycorrection"]][k["yrainfall"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline()) # Temperature seuil
            basin_all[k["ysnow"]][k["ydegree_day"]][k["ytemperature"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline()) # Constante de fonte par temperature
            basin_all[k["ysnow"]][k["ydegree_day"]][k["ycoefficient"]] = {k["ymin"]:min, k["ymax"]:maxi}
            min, maxi = lfloat_minmax(f.readline()) # Fonte de la neige au contact du sol
            basin_all[k["ysnow"]][k["ymelting"]] = {k["ymin"]:min, k["ymax"]:maxi}

            f.readline() # ***  Bornes des paramètres de pompage
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ypumping"]][k["yriver"]][k["yrise"]] = {k["ymin"]:min, "max":maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ypumping"]][k["yriver"]][k["yfall"]] = {k["ymin"]:min, "max":maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ypumping"]][k["ygroundwater"]][k["yrise"]] = {k["ymin"]:min, "max":maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all[k["ypumping"]][k["ygroundwater"]][k["yfall"]] = {k["ymin"]:min, "max":maxi}
            for i in range(21): # On saute les nitrates
                f.readline()

            basins["all"] = basin_all
            ibas = 1
            while True:
                basin = copy.deepcopy(base)
                line = f.readline() # *** Options hydroclimatiques ...
                if "Fin du fichier" in line:
                    break
                nres = lint(f.readline())
                basin[k["ygroundwater"]][k["ywatertable"]] = lint(f.readline())
                loss = f.readline()
                if loss == 0:
                    basin[k["ytransfer"]][k["yoverflow"]][k["yloss"]] = "no"
                elif loss == 1:
                    basin[k["ytransfer"]][k["yoverflow"]][k["yloss"]] = "loss"
                elif loss == 2:
                    basin[k["ytransfer"]][k["yoverflow"]][k["yloss"]] = "groundwater"
                basin[k["ygroundwater"]][k["ystorage"]][k["yregression"]] = llogical(f.readline())
                line = f.readline() # ***  Paramètres hydroclimatique
                f.readline() # Pluie efficace
                val = lfloat(f.readline())
                basin[k["yriver"]][k["yminimum"]] = {'value':val} 
                f.readline() # Temps de demi-vie prév débit
                f.readline() # Temps de demi-vie prév nappe
                val, opt = lfloat_valopt(f.readline())
                basin[k["yriver"]][[k["area"]]] = {'value':val, k["opti"]:opt} 
                val, opt = lfloat_valopt(f.readline())
                basin[k["ygroundwater"]][[k["ybaselevel"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ycorrection"]][[k["yrainfall"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ycorrection"]][[k["ypet"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["thornthwaite"][[k["ycapacity"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["progressive"][[k["ycapacity"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ytransfer"]][[k["runsee"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ytransfer"]][[k["yhalflife"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ygroundwater"]]["1"][[k["ybaseflow"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                if (nres == 2):
                    basin[k["ygroundwater"]]["1"][[k["ydrainage"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ygroundwater"]]["1"][k["yoverflow"]][[k["ythreshold"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                if (nres == 2):
                    basin[k["ygroundwater"]]["2"][[k["ybaseflow"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["yriver"]][[k["yconc"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ygroundwater"]]["1"]["exchanges"] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["yriver"]][[k["yprop"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ytransfer"]][k["yoverflow"]][[k["ythreshold"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ytransfer"]][k["yoverflow"]][[k["yhalflife"]]] = {k["yvalue"]:val, k["opti"]:opt}
                f.readline() # Temps de demi-ruissellement maximum
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ycorrection"]][[k["area"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ygroundwater"]][k["ystorage"]][k["ycoefficient"]] = {k["yvalue"]:val, k["opti"]:opt}
                f.readline() # *** Paramètres de fonte de la neige
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ysnow"]][k["ycorrection"]][k["ytemperature"]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ysnow"]][k["yretention"]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ysnow"]][k["ycorrection"]][k["ypet"]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ysnow"]][k["ycorrection"]][[k["yrainfall"]]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ysnow"]][k["ydegree_day"]][k["ytemperature"]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ysnow"]][k["ydegree_day"]][k["ycoefficient"]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ysnow"]][k["ymelting"]] = {k["yvalue"]:val, k["opti"]:opt}
                line = f.readline() # *** Paramètres de pompage
                val, opt = lfloat_valopt(f.readline())
                basin[k["ypumping"]][k["yriver"]][k["ycoefficient"]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ypumping"]][k["yriver"]][k["yrise"]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ypumping"]][k["yriver"]][k["yfall"]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt = lfloat_valopt(f.readline())
                basin[k["ypumping"]][k["ygroundwater"]][k["ycoefficient"]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ypumping"]][k["ygroundwater"]][k["yrise"]] = {k["yvalue"]:val, k["opti"]:opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin[k["ypumping"]][k["ygroundwater"]][k["yfall"]] = {k["yvalue"]:val, k["opti"]:opt}
                for i in range(26):
                    line = f.readline()
                basins[str(ibas)]  = basin
                ibas += 1

        self.racine[k["ybasin"]] = basins