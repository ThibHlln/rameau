#ifndef CCOUTPUTCOLLECTION
#define CCOUTPUTCOLLECTION
#include "custom_type.h"
#include "states.h"
#include "error_type.h"

using StatesVector = std::vector<CStates *>;

class CStatesCollection {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CStatesCollection(bool alloc);
        ~CStatesCollection();
        void setStates(StatesVector &v);
        StatesVector getStates();
        CErrorType from_file(std::string &v);
        void to_file(std::string &v, IntVector &ids);
};
#endif