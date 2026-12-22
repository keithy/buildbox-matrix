# The C build.
#
# The compiler is gcc, which the build host has from build-essential.
CC ?= gcc
CFLAGS ?= -O2 -Wall -Wextra

TARGET := hello-c

SRC := src/main.c src/greeting.c
OBJ := $(SRC:.c=.o)

all: $(TARGET)

$(TARGET): $(OBJ)
	$(CC) $(CFLAGS) -o $@ $^

%.o: %.c src/greeting.h
	$(CC) $(CFLAGS) -c -o $@ $<

clean:
	rm -f $(OBJ) $(TARGET)

.PHONY: all clean
