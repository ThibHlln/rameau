#ifndef COUTPUT
#define COUTPUT
#include "custom_type.h"

class COutput {
    private:
        bool _alloc;

    public:
        void *_ptr;
        COutput(bool alloc);
        ~COutput();
        GetFloatNDArray2 getData();
};
#endif