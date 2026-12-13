
#ifdef _WIN32
    #define cfunction extern "C" __declspec(dllexport)
#else
    #define cfunction extern "C"
#endif

#if defined(_WIN32)
#define func extern "C" __declspec(dllexport)
#else
#define func extern "C"
#endif

#include <iostream>

func double cli_write_cout(char* str) { std::cout << str; return 0; }
func double cli_write_cerr(char* str) { std::cerr << str; return 0; }
func double cli_write_clog(char* str) { std::clog << str; return 0; }
