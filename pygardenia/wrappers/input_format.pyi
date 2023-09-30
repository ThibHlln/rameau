from pydantic import BaseModel
from datetime import datetime, timedelta

class InputFormat(BaseModel):
    """
    InputFormat class.
    """
    meteo_files: bool = False
    starting_date: datetime = datetime(1900, 1, 1)
    tstep: timedelta = timedelta(days=1)