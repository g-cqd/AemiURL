#!/bin/bash
# `Sources/URLBuilder/PublicSuffix.swift` is generated at build time from the vendored IANA and Mozilla inputs and is not
# committed. Generation must be deterministic: regenerating from the same inputs gives a byte-identical file. Run by swift-ci
# as the `generator-reproducibility` command.
set -euo pipefail

swift build --product public-suffix-generator
bin="$(swift build --product public-suffix-generator --show-bin-path)/public-suffix-generator"
iana="docs/References/TLDs/tlds-alpha-by-domain.txt"
psl="docs/References/TLDs/public_suffix_list.dat"
work="$(mktemp -d)"
"$bin" "$iana" "$psl" "$work/PublicSuffix.1.swift"
"$bin" "$iana" "$psl" "$work/PublicSuffix.2.swift"
diff -u "$work/PublicSuffix.1.swift" "$work/PublicSuffix.2.swift"
echo "Generator output is reproducible."
