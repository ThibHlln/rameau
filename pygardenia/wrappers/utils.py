#import pygardenia as pg

def _construct_type(var, Partype):
    if isinstance(var, dict):
        svar = Partype(**var)
    elif isinstance(var, Partype):
        svar = var
    return svar

def _check_kwargs(kwargs_in, kwargs_ref):
    kwargs_ref.append("alloc")
    for key in kwargs_in:
        if key not in kwargs_ref:
            raise KeyError("Key {0} doesn't exists.".format(key))


#def convert_cytopy_overflow(cython_obj):
#    python_obj = pg.Overflow(
#        threshold=cython_obj.threshold,
#        halflife=cython_obj.halflife,
#        loss=cython_obj.loss
#    )
#    return python_obj
#
#def convert_cytopy_gw_res(cython_obj):
#    python_obj = pg.GroundwaterReservoir(
#        exchanges=cython_obj.exchanges,
#        halflife_baseflow=cython_obj.halflife_baseflow,
#        halflife_drainage=cython_obj.halflife_drainage,
#        overflow=cython_obj.overflow
#    )
#    return python_obj
#
#def convert_cytopy_storage(cython_obj):
#    python_obj = pg.Storage(
#        coefficient=cython_obj.coefficient,
#        regression=cython_obj.regression
#    )
#    return python_obj
#
#def convert_cytopy_snow_correction(cython_obj):
#    python_obj = pg.SnowCorrection(
#        temperature=cython_obj.temperature,
#        pet=cython_obj.pet,
#        rainfall=cython_obj.rainfall,
#    )
#    return python_obj
#
#def convert_cytopy_degree_day(cython_obj):
#    python_obj = pg.Degreeday(
#        coefficient=cython_obj.coefficient,
#        temperature=cython_obj.temperature
#    )
#    return python_obj
#
#def convert_cytopy_pumping_res(cython_obj):
#    python_obj = pg.PumpingReservoir(
#        coefficient=cython_obj.coefficient,
#        halflife_fall=cython_obj.halflife_fall,
#        halflife_rise=cython_obj.halflife_rise,
#    )
#    return python_obj
#
#def convert_cytopy_river(cython_obj):
#    python_obj = pg.River(
#        area=cython_obj.area,
#        minimum_riverflow=cython_obj.minimum_riverflow,
#        concentration=cython_obj.concentration,
#        propagation=cython_obj.propagation,
#        weight=cython_obj.weight
#    )
#    return python_obj
#
#def convert_cytopy_correction(cython_obj):
#    python_obj = pg.Correction(
#        area=cython_obj.area,
#        rainfall=cython_obj.rainfall,
#        pet=cython_obj.pet,
#    )
#    return python_obj
#
#def convert_cytopy_thornthwaite_reservoir(cython_obj):
#    python_obj = pg.ThornthwaiteReservoir(
#        capacity=cython_obj.capacity,
#    )
#    return python_obj
#
#def convert_cytopy_progressive_reservoir(cython_obj):
#    python_obj = pg.ProgressiveReservoir(
#        capacity=cython_obj.capacity,
#        pet_decrease=cython_obj.pet_decrease
#    )
#    return python_obj
#
#def convert_cytopy_transfer_reservoir(cython_obj):
#    python_obj = pg.TransferReservoir(
#        runsee=cython_obj.runsee,
#        halflife=cython_obj.halflife,
#        overflow=cython_obj.overflow
#    )
#    return python_obj
#
#def convert_cytopy_snow_reservoir(cython_obj):
#    python_obj = pg.SnowReservoir(
#        retention=cython_obj.retention,
#        melting=cython_obj.melting,
#        degreeday=cython_obj.degreeday,
#        correction=cython_obj.correction
#    )
#    return python_obj
#
#def convert_cytopy_pumping(cython_obj):
#    python_obj = pg.Pumping(
#        river=cython_obj.river,
#        groundwater=cython_obj.groundwater
#    )
#    return python_obj
#
#def convert_cytopy_groundwater(cython_obj):
#    python_obj = pg.Groundwater(
#        weight=cython_obj.weight,
#        reservoir=cython_obj.reservoir,
#        baselevel=cython_obj.baselevel,
#        watertable=cython_obj.watertable,
#        storage=cython_obj.storage
#    )
#    return python_obj
#
#def convert_cytopy_meteo(cython_obj):
#    python_obj = pg.Meteo(
#        zones=cython_obj.zones,
#        weights=cython_obj.weights
#    )
#    return python_obj
#
#def convert_cytopy_basin(cython_obj):
#    python_obj = pg.Basin(
#        name=cython_obj.name,
#        is_confluence=cython_obj.is_confluence,
#        river=cython_obj.river,
#        correction=cython_obj.correction,
#        thornthwaite_reservoir=cython_obj.thornthwaite_reservoir,
#        progressive_reservoir=cython_obj.progressive_reservoir,
#        transfer_reservoir=cython_obj.transfer_reservoir,
#        snow_reservoir=cython_obj.snow_reservoir,
#        pumping=cython_obj.pumping,
#        groundwater=cython_obj.groundwater,
#        meteo=cython_obj.meteo
#    )
#    python_obj.ibasin = cython_obj.ibasin
#    python_obj.id_basin = cython_obj.id_basin
#    python_obj.id_downstream = cython_obj.id_downstream
#    python_obj.strahler_order = cython_obj.strahler_order
#    return python_obj
