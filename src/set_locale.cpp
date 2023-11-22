#include <clocale>
#include <iomanip>

extern "C" void c_setlocale() {
    std::setlocale(LC_NUMERIC, "C");
    return;
}