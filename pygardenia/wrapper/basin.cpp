#include <nanobind/nanobind.h>
#include "basin.h"

namespace nb = nanobind;
using namespace nb::literals;

extern "C" void basin_alloc(void *ptr);
extern "C" void basin_dealloc(void *ptr);
extern "C" void basin_get_halflife_correction(void *ptr, void *ptr1);
extern "C" void basin_set_halflife_correction(void *ptr, void *ptr1);
extern "C" void basin_get_river(void *ptr, void *ptr1);
extern "C" void basin_set_river(void *ptr, void *ptr1);
extern "C" void basin_get_correction(void *ptr, void *ptr1);
extern "C" void basin_set_correction(void *ptr, void *ptr1);
extern "C" void basin_get_thornthwaite_reservoir(void *ptr, void *ptr1);
extern "C" void basin_set_thornthwaite_reservoir(void *ptr, void *ptr1);
extern "C" void basin_get_progressive_reservoir(void *ptr, void *ptr1);
extern "C" void basin_set_progressive_reservoir(void *ptr, void *ptr1);
extern "C" void basin_get_transfer_reservoir(void *ptr, void *ptr1);
extern "C" void basin_set_transfer_reservoir(void *ptr, void *ptr1);
extern "C" void basin_get_snow_reservoir(void *ptr, void *ptr1);
extern "C" void basin_set_snow_reservoir(void *ptr, void *ptr1);
extern "C" void basin_get_pumping(void *ptr, void *ptr1);
extern "C" void basin_set_pumping(void *ptr, void *ptr1);
extern "C" void basin_get_groundwater(void *ptr, void *ptr1);
extern "C" void basin_set_groundwater(void *ptr, void *ptr1);
extern "C" void basin_get_meteo(void *ptr, void *ptr1);
extern "C" void basin_set_meteo(void *ptr, void *ptr1);
extern "C" void basin_get_name_size(void *ptr, int *d);
extern "C" void basin_get_name(void *ptr, char *var, int *d);
extern "C" void basin_set_name(void *ptr, char *var, int *d);
extern "C" void basin_get_is_confluence(void *ptr, bool *val);
extern "C" void basin_set_is_confluence(void *ptr, bool *val);
//extern "C" void basin_get_is_source(void *ptr, bint *val);
//extern "C" void basin_set_is_source(void *ptr, bint *val);
extern "C" void basin_get_strahler_order(void *ptr, int *val);
extern "C" void basin_set_strahler_order(void *ptr, int *val);
//extern "C" void basin_get_ibasin(void *ptr, int *val);
//extern "C" void basin_set_ibasin(void *ptr, int *val);
//extern "C" void basin_get_id_basin(void *ptr, int *val);
//extern "C" void basin_set_id_basin(void *ptr, int *val);
//extern "C" void basin_get_id_downstream(void *ptr, int *val);
//extern "C" void basin_set_id_downstream(void *ptr, int *val);
//extern "C" void basin_get_iupstream_size(void *ptr, int *d, bint *alloc);
//extern "C" void basin_get_iupstream(void *ptr, int *val, int *d);
//extern "C" void basin_set_iupstream(void *ptr, int *val, int *d);


CBasin::CBasin(bool alloc) : _alloc {alloc} {
    if (_alloc) {
        basin_alloc(&_ptr);
    }
}

CBasin::~CBasin() {
    if (_alloc) {
        basin_dealloc(&_ptr);
    }
}

void CBasin::setHalflifeCorrection(CHalflifeCorrection &v) {
    basin_set_halflife_correction(&_ptr, &v._ptr);
}

CHalflifeCorrection CBasin::getHalflifeCorrection() {
    CHalflifeCorrection v(false);
    basin_get_halflife_correction(&_ptr, &v._ptr);
    return v;
}

void CBasin::setRiver(CRiver &v) {
    basin_set_river(&_ptr, &v._ptr);
}

CRiver CBasin::getRiver() {
    CRiver v(false);
    basin_get_river(&_ptr, &v._ptr);
    return v;
}

void CBasin::setCorrection(CCorrection &v) {
    basin_set_correction(&_ptr, &v._ptr);
}

CCorrection CBasin::getCorrection() {
    CCorrection v(false);
    basin_get_correction(&_ptr, &v._ptr);
    return v;
}

void CBasin::setThornthwaiteReservoir(CThornthwaiteReservoir &v) {
    basin_set_thornthwaite_reservoir(&_ptr, &v._ptr);
}

CThornthwaiteReservoir CBasin::getThornthwaiteReservoir() {
    CThornthwaiteReservoir v(false);
    basin_get_thornthwaite_reservoir(&_ptr, &v._ptr);
    return v;
}

void CBasin::setProgressiveReservoir(CProgressiveReservoir &v) {
    basin_set_progressive_reservoir(&_ptr, &v._ptr);
}

CProgressiveReservoir CBasin::getProgressiveReservoir() {
    CProgressiveReservoir v(false);
    basin_get_progressive_reservoir(&_ptr, &v._ptr);
    return v;
}

void CBasin::setTransferReservoir(CTransferReservoir &v) {
    basin_set_transfer_reservoir(&_ptr, &v._ptr);
}

CTransferReservoir CBasin::getTransferReservoir() {
    CTransferReservoir v(false);
    basin_get_transfer_reservoir(&_ptr, &v._ptr);
    return v;
}

void CBasin::setSnowReservoir(CSnowReservoir &v) {
    basin_set_snow_reservoir(&_ptr, &v._ptr);
}

CSnowReservoir CBasin::getSnowReservoir() {
    CSnowReservoir v(false);
    basin_get_snow_reservoir(&_ptr, &v._ptr);
    return v;
}

void CBasin::setPumping(CPumping &v) {
    basin_set_pumping(&_ptr, &v._ptr);
}

CPumping CBasin::getPumping() {
    CPumping v(false);
    basin_get_pumping(&_ptr, &v._ptr);
    return v;
}

void CBasin::setGroundwater(CGroundwater &v) {
    basin_set_groundwater(&_ptr, &v._ptr);
}

CGroundwater CBasin::getGroundwater() {
    CGroundwater v(false);
    basin_get_groundwater(&_ptr, &v._ptr);
    return v;
}

void CBasin::setMeteo(CMeteo &v) {
    basin_set_meteo(&_ptr, &v._ptr);
}

CMeteo CBasin::getMeteo() {
    CMeteo v(false);
    basin_get_meteo(&_ptr, &v._ptr);
    return v;
}

void CBasin::setIsConfluence(bool &v) {
    basin_set_is_confluence(&_ptr, &v);
}

bool CBasin::getIsConfluence() {
    bool v;
    basin_get_is_confluence(&_ptr, &v);
    return v;
}

void CBasin::setStrahlerOrder(int &v) {
    basin_set_strahler_order(&_ptr, &v);
}

int CBasin::getStrahlerOrder() {
    int v;
    basin_get_strahler_order(&_ptr, &v);
    return v;
}

void CBasin::setName(std::string &s) {
    char* v = s.data();
    int d = s.size();
    basin_set_name(&_ptr, v, &d);
}

std::string CBasin::getName() {
    int d;
    basin_get_name_size(&_ptr, &d);
    char v[d + 1]; // Array of character
    std::string s; // C++ nanobind string
    basin_get_name(&_ptr, v, &d);
    s = v;
    return s;
}

void init_basin(nb::module_ &m) {
    nb::class_<CBasin>(m, "CBasin")
        .def(nb::init<bool>(), "alloc"_a = true)
        .def("getRiver", &CBasin::getRiver)
        .def("setRiver", &CBasin::setRiver)
        .def("getHalflifeCorrection", &CBasin::getHalflifeCorrection)
        .def("setHalflifeCorrection", &CBasin::setHalflifeCorrection)
        .def("getCorrection", &CBasin::getCorrection)
        .def("setCorrection", &CBasin::setCorrection)
        .def("getThornthwaiteReservoir", &CBasin::getThornthwaiteReservoir)
        .def("setThornthwaiteReservoir", &CBasin::setThornthwaiteReservoir)
        .def("getProgressiveReservoir", &CBasin::getProgressiveReservoir)
        .def("setProgressiveReservoir", &CBasin::setProgressiveReservoir)
        .def("getTransferReservoir", &CBasin::getTransferReservoir)
        .def("setTransferReservoir", &CBasin::setTransferReservoir)
        .def("getSnowReservoir", &CBasin::getSnowReservoir)
        .def("setSnowReservoir", &CBasin::setSnowReservoir)
        .def("getPumping", &CBasin::getPumping)
        .def("setPumping", &CBasin::setPumping)
        .def("getGroundwater", &CBasin::getGroundwater)
        .def("setGroundwater", &CBasin::setGroundwater)
        .def("getMeteo", &CBasin::getMeteo)
        .def("setMeteo", &CBasin::setMeteo)
        .def("getName", &CBasin::getName)
        .def("setName", &CBasin::setName)
        .def("getIsConfluence", &CBasin::getIsConfluence)
        .def("setIsConfluence", &CBasin::setIsConfluence)
        .def("getStrahlerOrder", &CBasin::getStrahlerOrder);
}