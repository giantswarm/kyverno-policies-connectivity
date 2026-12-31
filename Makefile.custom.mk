SHELL:=/usr/bin/env bash

# Until the devctl chart-dir fix lands, Makefile.gen.chainsaw.mk installs the `kyverno-policies`
# chart, and its `dabs` target builds helm/kyverno-policies, which this override cannot fix. Drop this
# once the generated file takes the chart from helm/. Cluster name, Kubernetes and Kyverno versions
# come from the generated defaults so local runs match CI.
KYVERNO_POLICIES_APP_NAME ?= kyverno-policies-connectivity

##@ Generate

.PHONY: generate
generate: ## Replace variables on Helm manifests.
	./hack/template.sh

.PHONY: verify
verify:
	@$(MAKE) generate
	git diff --exit-code

##@ Test (CEL policies)

# Owned here, as devctl dropped the target from Makefile.gen.chainsaw.mk and
# .github/workflows/test-kyverno-cel-policies-with-chainsaw.yaml still calls it.
.PHONY: install-cel-policies
install-cel-policies: check-kyverno-policies-chart ## Install the chart with the CEL test values.
	touch tests/cel/chainsaw/values.yaml
	helm upgrade --install $(KYVERNO_POLICIES_APP_NAME) $(KYVERNO_POLICIES_CHART_DIR) --values ./tests/cel/chainsaw/values.yaml
