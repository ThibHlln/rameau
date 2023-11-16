#include <clocale>
#include <iomanip>

extern "C" char* c_setlocale() {
    std::setlocale(LC_NUMERIC, "C");
    return 0;
}