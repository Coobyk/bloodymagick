BLOOD ?= blood
PREFIX ?= /usr/local
DESTDIR ?=
BIN := bin/bloodymagick

.PHONY: check test lint build install clean byte-parity upstream-tests

check:
	$(BLOOD) check

test:
	$(BLOOD) test --show-output

lint:
	$(BLOOD) lint

byte-parity: build
	scripts/byte_parity.sh

upstream-tests: build
	scripts/run_upstream_tests.sh

build:
	$(BLOOD) build app.main --release -o $(BIN)

install: build
	mkdir -p "$(DESTDIR)$(PREFIX)/bin"
	install -m 0755 $(BIN) "$(DESTDIR)$(PREFIX)/bin/bloodymagick"
	for name in magick convert identify mogrify composite compare; do \
		ln -sf bloodymagick "$(DESTDIR)$(PREFIX)/bin/$$name"; \
	done

clean:
	rm -rf bin
