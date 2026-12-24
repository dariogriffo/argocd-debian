argocd_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$argocd_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <argocd_version> <build_version> [architecture]"
    echo "Example: $0 3.6.7 1 arm64"
    echo "Example: $0 3.6.7 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, ppc64el, s390x, all"
    exit 1
fi

# Upstream tags carry a "v" prefix (e.g. v3.6.7). The CLI is published as bare
# binaries named argocd-linux-<arch>, listed in cli_checksums.txt.
UPSTREAM_URL="https://github.com/argoproj/argo-cd/releases/download/v${argocd_VERSION}"

# Map a Debian architecture to upstream's asset spelling. Every Linux binary is
# a statically linked Go binary, so it runs on every suite we target and needs
# no library dependencies.
get_argocd_release() {
    local arch=$1
    case "$arch" in
        "amd64")   echo "argocd-linux-amd64" ;;
        "arm64")   echo "argocd-linux-arm64" ;;
        "ppc64el") echo "argocd-linux-ppc64le" ;;
        "s390x")   echo "argocd-linux-s390x" ;;
        *)         echo "" ;;
    esac
}

# The asset is the binary itself (no archive). It is downloaded into a
# directory named after the asset as "argocd" and checked against upstream's
# checksums file.
download_release() {
    local release=$1

    rm -rf "$release" || true
    mkdir -p "$release"

    if ! wget -q -O "$release/$release" "${UPSTREAM_URL}/${release}"; then
        echo "❌ Failed to download ${release}"
        return 1
    fi

    if ! wget -q -O "${release}.sha256" "${UPSTREAM_URL}/cli_checksums.txt" \
        || ! grep "  ${release}\$" "${release}.sha256" | (cd "$release" && sha256sum -c --quiet -); then
        echo "❌ Checksum verification failed for ${release}"
        rm -f "${release}.sha256"
        return 1
    fi
    rm -f "${release}.sha256"

    mv "$release/$release" "$release/argocd"
    chmod +x "$release/argocd"
}

# Shell completions come from running argocd, and they are the same for every
# architecture, so they are generated once with the binary that runs on this
# machine (the other architectures' binaries can't run in the amd64 build image).
generate_completions() {
    local native_arch native_release

    case "$(uname -m)" in
        x86_64)        native_arch=amd64 ;;
        aarch64|arm64) native_arch=arm64 ;;
        ppc64le)       native_arch=ppc64el ;;
        s390x)         native_arch=s390x ;;
        *) echo "❌ No argocd binary runs on $(uname -m) to generate completions"; return 1 ;;
    esac
    native_release=$(get_argocd_release "$native_arch")

    if ! download_release "$native_release"; then
        echo "❌ Failed to download argocd to generate completions"
        return 1
    fi

    rm -rf completions
    if ! sh debian/gen-completions.sh "$native_release/argocd" completions; then
        echo "❌ Failed to generate shell completions"
        return 1
    fi
    rm -rf "$native_release"
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local argocd_release

    argocd_release=$(get_argocd_release "$build_arch")
    if [ -z "$argocd_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64, ppc64el, s390x"
        return 1
    fi

    echo "Building for architecture: $build_arch using $argocd_release"

    if ! download_release "$argocd_release"; then
        echo "❌ Failed to prepare argocd binary for $build_arch"
        return 1
    fi

    # One package for every suite: upstream ships one binary per architecture,
    # so only the old ~<suite> version suffix ever differed. The fixed ~griffo
    # keeps it below the distro's own build of the same version.
    FULL_VERSION="$argocd_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "argocd-$build_arch" \
        --build-arg argocd_VERSION="$argocd_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg argocd_RELEASE="$argocd_release"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "argocd-$build_arch")"
    if ! docker cp "$id:/argocd_$FULL_VERSION.deb" - > "./argocd_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./argocd_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up the downloaded binary
    rm -rf "$argocd_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

if ! generate_completions; then
    exit 1
fi

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building argocd $argocd_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # Every Linux architecture upstream publishes
    ARCHITECTURES=("amd64" "arm64" "ppc64el" "s390x")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la argocd_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi

rm -rf completions
