resolve_build_version() {
    local version base_version default_build_number

    version=$(sed -n 's/^version:[[:space:]]*//p' pubspec.yaml | head -n1 | tr -d "'\"[:space:]")
    if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(\+[0-9]+)?$ ]]; then
        echo "Invalid version in pubspec.yaml: $version" >&2
        return 1
    fi

    base_version=${version%%+*}
    if [[ "$version" == *+* ]]; then
        default_build_number=${version#*+}
    else
        default_build_number=1
    fi

    BUILD_NAME=${BUILD_NAME:-$base_version}
    BUILD_NUMBER=${BUILD_NUMBER:-$default_build_number}

    if [[ ! "$BUILD_NAME" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]]; then
        echo "Invalid build name: $BUILD_NAME" >&2
        return 1
    fi
    if [[ ! "$BUILD_NUMBER" =~ ^[0-9]+$ ]]; then
        echo "Invalid build number: $BUILD_NUMBER" >&2
        return 1
    fi

    export BUILD_NAME BUILD_NUMBER
}
