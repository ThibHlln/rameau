#include "parameter.h"

class CStorage {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CStorage(bool alloc);
        ~CStorage();
        void setCoefficient(CParameter &v);
        CParameter getCoefficient();
        void setRegression(bool &v);
        bool getRegression();
};