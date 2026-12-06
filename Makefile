CC      = gcc
CFLAGS  = -Wall -Wextra -std=c11 $(shell pkg-config --cflags sdl2 SDL2_image)
LDFLAGS = $(shell pkg-config --libs sdl2 SDL2_image) -lm

TARGET  = panoptycus
SRCS    = main.c sdl_wrapper.c config.c items.c game.c
OBJS    = $(SRCS:.c=.o)

all: $(TARGET)

$(TARGET): $(OBJS)
	$(CC) -o $@ $^ $(LDFLAGS)

%.o: %.c FORCE
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -f $(OBJS) $(TARGET)

# Test der Zwei-Finger-Zoom-Geste (ohne Display)
test-view:
	mkdir -p tests/bin
	$(CC) $(CFLAGS) -o tests/bin/test_view tests/test_view.c sdl_wrapper.c $(LDFLAGS)
	SDL_VIDEODRIVER=dummy PANOPTYCUS_SOFTWARE=1 tests/bin/test_view

.PHONY: all clean FORCE test-view
