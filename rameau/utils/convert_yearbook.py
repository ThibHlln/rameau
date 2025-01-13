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
import numpy as np
import pandas as pd
import re
from calendar import monthrange

def read_yearbook(file, frequency, nodata=-2):
    if frequency == 'daily':
        yb = YearBookDaily(file, frequency, nodata)
    else:
        yb = YearBook(file, frequency, nodata)
    df = yb.read()
    return df

def write_yearbook(df, newfile, header=None):
    df.to_csv(newfile, sep="\t", header=header, date_format="%d/%m/%Y")

class AbstractFormat:
    def __init__(self, file, frequency, nodata=-2):
        self.file = file
        self.frequency = frequency
        self.nodata = nodata

    def _setup_dates(self, year1, year2):
        if self.frequency == "monthly":
            date_range = pd.date_range(
                "{0}-1-1".format(year1),
                "{0}-12-31".format(year2),
                freq="MS"
            )
        elif self.frequency == "daily":
            date_range = pd.date_range(
                "{0}-1-1".format(year1),
                "{0}-12-31".format(year2),
            )
        elif self.frequency == "decadal":
            date_range = []
            for year in range(year1, year2 + 1):
                for month in range(1, 13):
                    tmp = pd.date_range(
                        "{0}-{1}-1".format(year, month),
                        "{0}-{1}-22".format(year, month),
                        freq="10D"
                    )
                    date_range.extend(tmp.to_list())
            date_range = pd.DatetimeIndex(date_range)
        return date_range


class YearBook(AbstractFormat):
    def get_watersheds(self):
        with open(self.file) as f:
            txt = f.read()
        txt = txt.lower().split("unite")
        nwatersheds = len(txt) - 1
        step = len(txt[-1].splitlines()) - 1
        return nwatersheds, step

    def read(self):
        nwatersheds, step = self.get_watersheds()
        df2 = []
        for i in range(nwatersheds):
            df = pd.read_csv(
                self.file,
                skiprows=1 + i*(step + 1),
                header=None,
                index_col =-1,
                encoding="latin-1",
                sep='\s+',
                usecols=range(13),
                nrows=step
            )
            date_range = self._setup_dates(
                df.index[0],
                df.index[-1]
            )
            df = df.stack()
            df = df.where(df != self.nodata, np.nan)
            df.index = date_range
            df = df.dropna()
            df2.append(df)
        df2 = pd.concat(df2, axis=1)
        return df2


class YearBookDaily(AbstractFormat):
    def read(self):
        with open(self.file) as f:
            txt = f.read()
        years = re.findall("annee=([0-9]*)", txt.lower())
        years = list(map(int, years))
        df = []
        for year in years:
            step = 31
            tmp = pd.read_csv(
                self.file,
                skiprows=1 + (1 + step) *(year - years[0]),
                usecols=range(13),
                encoding="latin-1",
                sep='\s+',
                header=None,
                index_col=-1,
                nrows=step
            )
            df.append(tmp)
        df2 = []
        for iyear, year in enumerate(years):
            for imonth in range(12):
                _, m = monthrange(year, imonth + 1)
                df2.append(df[iyear].iloc[:m, imonth])
        df = pd.concat(df2)
        date_range = self._setup_dates(
            years[0],
            years[-1]
        )
        df = df.where(df != self.nodata, np.nan)
        df.index = date_range
        df = df.dropna()
        return df


if __name__ == "__main__":
    debfile = "../../Avengers/tests/cailly/Caillyriv5_Pomp4_Riv_Sim.deb"
    plufile = "../../Avengers/tests/cailly/Buchy.plu"
    etpfile = "../../Avengers/tests/cailly/Buchy.etp"
    pompfile = "../../Avengers/tests/cailly/Caillyriv5_Pomp4.pom"
    
    df = read_yearbook(plufile, "monthly")
    date_range = pd.date_range(df.index[0], df.index[-1], freq="MS")
    df = df.loc[date_range, :]
    write_yearbook(df, "pluie_buchy.prn", header=["Pluie Buchy"])
    
    df = read_yearbook(debfile, "monthly")
    df = df.reindex(date_range, fill_value=-2)
    write_yearbook(df, "debit_cailly.prn", header=["Débit Cailly"])
    
    df = read_yearbook(etpfile, "monthly")
    df = df.loc[date_range, :]
    write_yearbook(df, "etp_buchy.prn", header=["ETP Buchy"])
    
    df = read_yearbook(pompfile, "monthly")
    df = df.reindex(date_range, fill_value=0)
    write_yearbook(df, "pomp_cailly.prn", header=["Pompage Cailly"])