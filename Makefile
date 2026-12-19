LANGC ?= ../errand-lang/build/langc
WARRANTC ?= ../warrant-lang/build/langc
COMMON = registry.lang extract.lang io.lang
GATE = gate.lang $(COMMON) verify.lang
REQUIRED = selection.lang required.lang
TESTS = tests.lang mutations.lang cli-tests.lang advisory-tests.lang required-tests.lang required-fixtures.lang
BIN = build/warrant-gate
ADVISORY = build/warrant-advisory

.PHONY: all build check check-format check-types test verify check-required

all: build

build: $(BIN) $(ADVISORY)

$(BIN): $(GATE) $(LANGC) Makefile
	$(LANGC) check --json gate.lang
	mkdir -p build
	$(LANGC) build gate.lang main -o $@

$(ADVISORY): advisory.lang $(COMMON) $(LANGC) Makefile
	$(LANGC) check --json advisory.lang
	mkdir -p build
	$(LANGC) build advisory.lang advisory -o $@

check-types:
	$(LANGC) check --json gate.lang
	$(LANGC) check --json tests.lang
	$(LANGC) check --json advisory-tests.lang
	$(LANGC) check --json required-tests.lang

check-format: $(addprefix fmt-,$(GATE) advisory.lang $(REQUIRED) $(TESTS))
	$(WARRANTC) fmt --check laws/deadline.lang

fmt-%.lang: %.lang
	$(LANGC) fmt --check $<

verify: $(BIN)
	$(BIN) check --all

check-required:
	@../errand-lang/build/langc run required.lang enforce

test: build check-types
	$(LANGC) run tests.lang main
	$(LANGC) run tests.lang integration
	$(LANGC) run advisory-tests.lang consumerTests
	$(LANGC) run required-tests.lang requiredTests

check: check-format test verify
