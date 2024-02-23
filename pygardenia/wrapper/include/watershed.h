#include "forecast_correction.h"
#include "river.h"
#include "correction.h"
#include "thornthwaite_reservoir.h"
#include "progressive_reservoir.h"
#include "transfer_reservoir.h"
#include "snow_reservoir.h"
#include "pumping.h"
#include "groundwater.h"
#include "meteo.h"
#include <nanobind/stl/string.h>

class CWatershed {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CWatershed(bool alloc);
        ~CWatershed();
        void setForecastCorrection(CForecastCorrection &v);
        CForecastCorrection getForecastCorrection();
        void setRiver(CRiver &v);
        CRiver getRiver();
        void setCorrection(CCorrection &v);
        CCorrection getCorrection();
        void setThornthwaiteReservoir(CThornthwaiteReservoir &v);
        CThornthwaiteReservoir getThornthwaiteReservoir();
        void setProgressiveReservoir(CProgressiveReservoir &v);
        CProgressiveReservoir getProgressiveReservoir();
        void setTransferReservoir(CTransferReservoir &v);
        CTransferReservoir getTransferReservoir();
        void setSnowReservoir(CSnowReservoir &v);
        CSnowReservoir getSnowReservoir();
        void setPumping(CPumping &v);
        CPumping getPumping();
        void setGroundwater(CGroundwater &v);
        CGroundwater getGroundwater();
        void setMeteo(CMeteo &v);
        CMeteo getMeteo();
        void setName(std::string &s);
        std::string getName();
        void setIsConfluence(bool &v);
        bool getIsConfluence();
        void setStrahlerOrder(int &v);
        int getStrahlerOrder();
        int getId();
};