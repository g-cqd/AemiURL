#!/bin/bash
# The shipped `URLBuilder` product carries no unsafe build flags, so a downstream package can depend on it by URL (source
# control) and resolve the graph. A throwaway consumer pins this repository by `file://` URL at the commit under test and runs
# `swift package resolve`. URLBuilder is pinned by revision (itself unversioned), so its branch-pinned AemiJSON dependency
# resolves cleanly; switch the consumer to `from:` once both URLBuilder and AemiJSON publish versioned tags. Run by swift-ci as
# the `downstream-resolution` command.
set -euo pipefail

repo="$PWD"
sha="$(git rev-parse HEAD)"
consumer="$(mktemp -d)/Consumer"
mkdir -p "$consumer/Sources/Consumer"
cat > "$consumer/Package.swift" << PACKAGE
// swift-tools-version: 6.3
import PackageDescription
let package = Package(
  name: "Consumer",
  dependencies: [.package(url: "file://$repo", revision: "$sha")],
  targets: [
    .executableTarget(
      name: "Consumer",
      dependencies: [.product(name: "URLBuilder", package: "URLBuilder")])
  ]
)
PACKAGE
printf 'import URLBuilder\n@main struct Consumer { static func main() {} }\n' > "$consumer/Sources/Consumer/main.swift"
cd "$consumer"
swift package resolve
echo "URLBuilder resolves as a URL-based dependency."
