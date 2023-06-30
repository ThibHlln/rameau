import tomli_w
import datetime
import pandas as pd
import re
import pygardenia.wrappers.mod_main as main
import copy
import tempfile

def convert_param_eros_v73c(file_eros, file_toml, file_tree, encoding='latin-1'):
    par = ParseEros(file_eros, encoding)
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
    min, max = re.findall("([^=]*)=.*Opti=(.*)$", line)[0]
    return float(min.strip()), int(max.strip())

def lfloat_valoptmem(line):
    min, max, mem = re.findall("([^=]*)=.*Opti=(.*)Même_Que=(.*)$", line)[0]
    return float(min.strip()), int(max.strip()), int(mem.strip())

class ParseEros():
    def __init__(self, filename, encoding):
        self.feros = filename
        self.racine = {
            "forecast":{},
            "optimization":{},
            "input_fmt":{},
            "output_fmt":{}
        }
        self.encoding = encoding

    def parse_arbros(self):
        with open(self.farbros, 'r', encoding=self.encoding) as f:
            for line in f:
                if "Fin du texte libre" in line:
                    break
            header = f.readline().split()[1:]
            df = pd.read_csv(f, skipfooter=1, engine='python', delim_whitespace=True, header=None)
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
            f.readline() # Nom générique pour 
            self.farbros = lstr(f.readline())
            self.fros = lstr(f.readline())
            files["rainfall"] = lstr(f.readline())
            files["evapotranspiration"] = lstr(f.readline())
            files["river-observation"] = lstr(f.readline())
            files["groundwater-observation"] = lstr(f.readline())
            files["temperature"] = lstr(f.readline())
            files["snow"] = lstr(f.readline())
            forecast_files["rainfall"] = lstr(f.readline())
            forecast_files["evapotranspiration"] = lstr(f.readline())
            forecast_files["temperature"] = lstr(f.readline())
            forecast_files["snow"] = lstr(f.readline())
            files["river-pumpig"] = lstr(f.readline())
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
        self.racine["files"]= files
        self.racine["forecast"]["files"] = forecast_files

    def parse_ros(self):
        base = {
            "river":{},
            "thornthwaite":{},
            "progressive":{},
            "groundwater":{
                "storage":{},
                "1":{
                    "overflow":{}
                },
                "2":{},
            },
            "correction":{},
            "snow":{
                "correction":{},
                "degree-day":{}
            },
            "transfer":{
                "overflow":{}
            },
            "pumping":{
                "river":{},
                "groundwater":{}
            }
        }
        basins = {}
        basin_all = copy.deepcopy(base)
        with open(self.fros, 'r', encoding=self.encoding) as f:
            lines = []
            for line in f:
                if "Fin du texte libre" in line:
                    break
                else:
                    lines.append(line)
            self.racine["name"] = ''.join(lines)

            f.readline() # *** Paramètres généraux
            nyear = lint(f.readline())
            hydro = lint(f.readline())
            fyear = lint(f.readline())
            start = lint(f.readline())
            if hydro == 1:
                starting_date = datetime.datetime(fyear + start, 8, 1)
            else:
                starting_date = datetime.datetime(fyear + start, 1, 1)
            self.racine["optimization"]["starting-date"] = starting_date
            self.racine["optimization"]["starting-cycles"] = lint(f.readline())
            final = lint(f.readline())
            if (final < 0):
                if hydro == 1:
                    ending_date = datetime.datetime(-final + start, 7, 31)
                else:
                    ending_date = datetime.datetime(-final + start, 12, 31)
                self.racine["optimization"]["ending-date"] = ending_date
            else:
                if nyear == 0:
                    print("Warning: 'Nombre d'années finales à ignorer' skipped")
                else:
                    ending_date = datetime.datetime(start + nyear - final, 12, 31)
                    self.racine["optimization"]["ending-date"] = ending_date.isoformat()
            f.readline() # Dessin
            basin_all["river"]["weight"] = lint(f.readline())
            basin_all["groundwater"]["weight"] = lint(f.readline())
            f.readline() # Calcul des débits
            f.readline() # Calcul des niveaux de nappe
            f.readline() # Pas de temps des données
            f.readline() # Format des données
            f.readline() # Schéma de calcul
            basin_all["progressive"]["pet-decrease"] = llogical(f.readline())
            f.readline() # Schéma à taux de ruissellement constant
            f.readline() # Schéma d'échange souterrain extérieur
            f.readline() # Prise en compte de la neige
            f.readline() # Précipitaiton neigeuses dans un fichier
            f.readline() # Nombre d'années de données pour la prévi
            f.readline() # Date de la première année
            self.racine["forecast"]["forecast"] = llogical(f.readline())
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
                self.racine["input_fmt"]["starting-date"] = starting_date.isoformat()
                if unit == "sec":
                    self.racine["input_fmt"]["time-step"] = {'seconds':step}
                elif unit == "minu":
                    self.racine["input_fmt"]["time-step"] = {'minutes':step}
                elif unit == "heu":
                    self.racine["input_fmt"]["time-step"] = {'hours':step}
                elif unit == "jou":
                    self.racine["input-fmt"]["time-step"] = {'days':step}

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
                self.racine["optimization"]["transformation"] = "log"
            elif tran == 99:
                self.racine["optimization"]["transformation"] = "square root"
            f.readline() # minmisation du biais sur les débits
            self.racine["optimization"]["maxit"] = lint(f.readline())
            f.readline() # Nombre de cycles de calibration
            f.readline() # Schéma de calibration
            f.readline() # Sauvegarde des termes du bilan global
            f.readline() # Numéro du bassin dont on sauvegarde les termes du bilan
            f.readline() # Sauvegarde des composantes de débit
            f.readline() # Bassins versants tous indépendants
            f.readline() # Sauvegarde des débits locaux
            meteo = lint(f.readline())
            if meteo > 0:
                self.racine["input-fmt"]["multiple-meteo-files"] = True
            f.readline() # Sauvegarde de la météo pondérée
            f.readline() # Couplage avec le coupleur openpalm
            f.readline() # Restart à partir des états de réservoirs

            line = f.readline() # ** Paramètres généraux pour le transfert de Nitrates
            for _ in range(12):
                f.readline()

            f.readline() # *** Bornes des paramètres hydroclimatiques
            min, maxi = lfloat_minmax(f.readline())
            basin_all["correction"]["rainfall"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["correction"]["evapotranspiration"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["thornthwaite"]["capacity"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["progressive"]["capacity"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["transfer"]["runoff-seepage"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["transfer"]["halflife-seepage"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["groundwater"]["1"]['halflife-baseflow'] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["groundwater"]["1"]['halflife-drainage'] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["groundwater"]["1"]['overflow']["threshold"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["groundwater"]["2"]['halflife-baseflow'] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["river"]["concentration-time"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["groundwater"]["1"]['exchanges'] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["river"]["propagation-time"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["transfer"]["overflow"]["threshold"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["transfer"]["overflow"]["halflife"] = {'min':min, 'max':maxi}
            f.readline() # Temps de demi décroissance maximal du ruissellement
            min, maxi = lfloat_minmax(f.readline())
            basin_all["correction"]["area"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["groundwater"]["storage"]["coefficient"] = {'min':min, 'max':maxi}

            f.readline() # *** Bornes des paramètres de fonte de neige
            min, maxi = lfloat_minmax(f.readline())
            basin_all["snow"]["correction"]["temperature"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["snow"]["maximum-retention"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline()) # Facteur d'évaporation de la neige
            basin_all["snow"]["correction"]["evaporation"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline()) # Correction de fonte de neige par pluie
            basin_all["snow"]["correction"]["rainfall-melting"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline()) # Temperature seuil
            basin_all["snow"]["degree-day"]["temperature"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline()) # Constante de fonte par temperature
            basin_all["snow"]["degree-day"]["coefficient"] = {'min':min, 'max':maxi}
            min, maxi = lfloat_minmax(f.readline()) # Fonte de la neige au contact du sol
            basin_all["snow"]["soil-melting"] = {'min':min, 'max':maxi}

            f.readline() # ***  Bornes des paramètres de pompage
            min, maxi = lfloat_minmax(f.readline())
            basin_all["pumping"]["river"]["halflife-rise"] = {"min":min, "max":maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["pumping"]["river"]["halflife-fall"] = {"min":min, "max":maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["pumping"]["groundwater"]["halflife-rise"] = {"min":min, "max":maxi}
            min, maxi = lfloat_minmax(f.readline())
            basin_all["pumping"]["groundwater"]["halflife-fall"] = {"min":min, "max":maxi}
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
                basin["groundwater"]["groundwater-reservoir"] = lint(f.readline())
                loss = f.readline()
                if loss == 0:
                    basin["transfer"]["overflow"]["loss"] = "no"
                elif loss == 1:
                    basin["transfer"]["overflow"]["loss"] = "loss"
                elif loss == 2:
                    basin["transfer"]["overflow"]["loss"] = "groundwater"
                basin["groundwater"]["storage"]["regression"] = llogical(f.readline())
                line = f.readline() # ***  Paramètres hydroclimatique
                f.readline() # Pluie efficace
                val = lfloat(f.readline())
                basin["river"]["minmum-riverflow"] = {'value':val} 
                f.readline() # Temps de demi-vie prév débit
                f.readline() # Temps de demi-vie prév nappe
                val, opt = lfloat_valopt(f.readline())
                basin["river"]["area"] = {'value':val, 'opti':opt} 
                val, opt = lfloat_valopt(f.readline())
                basin["groundwater"]["baselevel"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["correction"]["rainfall"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["correction"]["evapotranspiration"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["thornthwaite"]["capacity"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["progressive"]["capacity"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["transfer"]["runoff-seepage"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["transfer"]["halflife-seepage"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["groundwater"]["1"]["halflife-baseflow"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                if (nres == 2):
                    basin["groundwater"]["1"]["halflife-drainage"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["groundwater"]["1"]["overflow"]["threshold"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                if (nres == 2):
                    basin["groundwater"]["2"]["halflife-baseflow"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["river"]["concentration-time"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["groundwater"]["1"]["exchanges"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["river"]["propagation-time"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["transfer"]["overflow"]["threshold"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["transfer"]["overflow"]["halflife"] = {"value":val, 'opti':opt}
                f.readline() # Temps de demi-ruissellement maximum
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["correction"]["area"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["groundwater"]["storage"]["coefficient"] = {"value":val, 'opti':opt}
                f.readline() # *** Paramètres de fonte de la neige
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["snow"]["correction"]["temperature"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["snow"]["maximum-retention"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["snow"]["correction"]["evaporation"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["snow"]["correction"]["rainfall"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["snow"]["degree-day"]["temperature"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["snow"]["degree-day"]["coefficient"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["snow"]["snow_melting"] = {"value":val, 'opti':opt}
                line = f.readline() # *** Paramètres de pompage
                val, opt = lfloat_valopt(f.readline())
                basin["pumping"]["river"]["coefficient"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["pumping"]["river"]["halflife-rise"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["pumping"]["river"]["halflife-fall"] = {"value":val, 'opti':opt}
                val, opt = lfloat_valopt(f.readline())
                basin["pumping"]["groundwater"]["coefficient"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["pumping"]["groundwater"]["halflife-rise"] = {"value":val, 'opti':opt}
                val, opt, _ = lfloat_valoptmem(f.readline())
                basin["pumping"]["groundwater"]["halflife-fall"] = {"value":val, 'opti':opt}
                for i in range(26):
                    line = f.readline()
                basins[str(ibas)]  = basin
                ibas += 1

        self.racine["basin"] = basins

    def write_to_toml(self, f):
        tomli_w.dump(self.racine, f)