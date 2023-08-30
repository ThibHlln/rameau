import pygardenia as pg

def convert_cytopy_param(cython_obj):
    python_obj = pg.Parameter(
        value=cython_obj.value,
        min=cython_obj.min,
        max=cython_obj.max,
        opti=cython_obj.opti,
        sameas=cython_obj.sameas
    )
    return python_obj

def convert_cytopy_overflow(cython_obj):
    python_obj = pg.Overflow(
        threshold=cython_obj.threshold,
        halflife=cython_obj.halflife,
        loss=cython_obj.loss
    )
    return python_obj

def convert_cytopy_gw_res(cython_obj):
    python_obj = pg.GroundwaterReservoir(
        exchanges=cython_obj.exchanges,
        halflife_baseflow=cython_obj.halflife_baseflow,
        halflife_drainage=cython_obj.halflife_drainage,
        overflow=cython_obj.overflow
    )
    return python_obj

def convert_cytopy_storage(cython_obj):
    python_obj = pg.Storage(
        coefficient=cython_obj.coefficient,
        regression=cython_obj.regression
    )
    return python_obj

def convert_cytopy_snow_correction(cython_obj):
    python_obj = pg.SnowCorrection(
        temperature=cython_obj.temperature,
        pet=cython_obj.pet,
        rainfall=cython_obj.rainfall,
    )
    return python_obj

def convert_cytopy_degree_day(cython_obj):
    python_obj = pg.Degreeday(
        coefficient=cython_obj.coefficient,
        temperature=cython_obj.temperature
    )
    return python_obj

def convert_cytopy_pumping_res(cython_obj):
    python_obj = pg.PumpingReservoir(
        coefficient=cython_obj.coefficient,
        halflife_fall=cython_obj.halflife_fall,
        halflife_rise=cython_obj.halflife_rise,
    )
    return python_obj