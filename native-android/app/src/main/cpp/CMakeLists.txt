cmake_minimum_required(VERSION 3.22.1)
project(calculator_engine)

add_library(
    calculator_engine
    SHARED
    calculator_engine.cpp
)

find_library(log-lib log)
target_link_libraries(calculator_engine ${log-lib})
