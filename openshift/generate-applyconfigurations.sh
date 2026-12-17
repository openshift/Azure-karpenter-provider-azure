#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

module=github.com/Azure/karpenter-provider-azure
output_dir=pkg/client/applyconfiguration
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT
generated_dir="$tmp_dir/applyconfiguration"

# Match the client-go version in go.mod.
code_generator_version=$(go list -m -f '{{.Version}}' k8s.io/client-go)
go run "k8s.io/code-generator/cmd/applyconfiguration-gen@$code_generator_version" \
    --go-header-file hack/boilerplate.go.txt \
    --output-dir "$generated_dir" \
    --output-pkg "$module/$output_dir" \
    --external-applyconfigurations=k8s.io/api/core/v1.NodeSelectorRequirement:k8s.io/client-go/applyconfigurations/core/v1 \
    "$module/pkg/apis/v1beta1"

# Replace the generated tree so types removed from the API don't leave stale files.
rm -rf "$output_dir"
mkdir -p "$(dirname "$output_dir")"
mv "$generated_dir" "$output_dir"
