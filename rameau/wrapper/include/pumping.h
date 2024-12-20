#include "pumping_reservoir.h"

class CPumping {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CPumping(bool alloc);
        ~CPumping();
        void setGroundwater(CPumpingReservoir &v);
        CPumpingReservoir getGroundwater();
        void setRiver(CPumpingReservoir &v);
        CPumpingReservoir getRiver();
};