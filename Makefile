LANGC ?= ../errand-lang/build/langc
WARRANTC ?= ../warrant-lang/build/langc
GATE = gate.lang registry.lang extract.lang io.lang verify.lang
TESTS = tests.lang mutations.lang cli-tests.lang
BIN = build/warrant-gate

.PHONY: all build check check-format check-types test verify

all: build

build: $(BIN)

$(BIN): $(GATE) $(LANGC) Makefile
	$(LANGC) check --json gate.lang
	mkdir -p build
	$(LANGC) build gate.lang main -o $@

check-types:
	$(LANGC) check --json gate.lang
	$(LANGC) check --json tests.lang

check-format: $(addprefix fmt-,$(GATE) $(TESTS))
	$(WARRANTC) fmt --check laws/deadline.lang

fmt-%.lang: %.lang
	$(LANGC) fmt --check $<

verify: $(BIN)
	$(BIN) check --all

test: $(BIN) check-types
	$(LANGC) run tests.lang main
	$(LANGC) run tests.lang integration

check: check-format test verify
