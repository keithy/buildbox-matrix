# The C++ build.
#
# The compiler is g++, which the build host has from build-essential.
CXX ?= g++
CXXFLAGS ?= -O2 -Wall -Wextra -std=c++17

TARGET := hello-cpp

SRC := src/main.cpp src/greeting.cpp
OBJ := $(SRC:.cpp=.o)

all: $(TARGET)

$(TARGET): $(OBJ)
	$(CXX) $(CXXFLAGS) -o $@ $^

%.o: %.cpp src/greeting.hpp
	$(CXX) $(CXXFLAGS) -c -o $@ $<

clean:
	rm -f $(OBJ) $(TARGET)

.PHONY: all clean
