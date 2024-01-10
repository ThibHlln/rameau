#include "parameter.h"

class CDegreeDay {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CDegreeDay(bool alloc);
        ~CDegreeDay();
        void setTemperature(CParameter &v);
        CParameter getTemperature();
        void setCoefficient(CParameter &v);
        CParameter getCoefficient();
};