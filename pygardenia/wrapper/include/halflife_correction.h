#include "halflife_parameter.h"

class CHalflifeCorrection {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CHalflifeCorrection(bool alloc);
        ~CHalflifeCorrection();
        void setRiver(CHalflifeParameter &v);
        CHalflifeParameter getRiver();
        void setGroundwater(CHalflifeParameter &v);
        CHalflifeParameter getGroundwater();
};