#include "forecast_parameter.h"

class CForecastCorrection {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CForecastCorrection(bool alloc);
        ~CForecastCorrection();
        void setRiver(CForecastParameter &v);
        CForecastParameter getRiver();
        void setGroundwater(CForecastParameter &v);
        CForecastParameter getGroundwater();
};