#include <iostream>
#include <unistd.h>

int main() {
    char hostname[256];

    if (gethostname(hostname, sizeof(hostname)) == 0) {
        std::cout << "Hello world!!!" << std::endl;
        std::cout << "Running on host: " << hostname << std::endl;
    } else {
        std::cerr << "Error in finding hostname" << std::endl;
        return 1;
    }

    return 0;
}
