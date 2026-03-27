default:
    @just --list

root := justfile_directory()

# Regenerate FRB Dart bindings + patch + freezed
frb:
    #!/usr/bin/env bash
    set -euo pipefail
    cd "{{ root }}"
    flutter_rust_bridge_codegen generate
    # FRB 2.11.1 bug: remove unsupported wasmBindgenName parameter
    sed -i'' 's/.*wasmBindgenName.*//' lib/src/rust/frb_generated.dart
    dart run build_runner build --delete-conflicting-outputs

# Build WASM for web
build-web:
    cd "{{ root }}" && flutter_rust_bridge_codegen build-web --dart-root . --rust-root rust

# Build WASM for web (release)
build-web-release:
    cd "{{ root }}" && flutter_rust_bridge_codegen build-web --dart-root . --rust-root rust --release

# Run Flutter analysis
analyze:
    cd "{{ root }}" && flutter analyze

# Run example app on macOS
run:
    cd "{{ root }}/example" && flutter run -d macos

# Run example app on web (requires build-web first)
run-web:
    #!/usr/bin/env bash
    set -euo pipefail
    ln -sfn "{{ root }}/web/pkg" "{{ root }}/example/web/pkg"
    cd "{{ root }}/example" && flutter run -d chrome \
        --web-header=Cross-Origin-Opener-Policy=same-origin \
        --web-header=Cross-Origin-Embedder-Policy=require-corp

# Run example app on a specific device
run-device device:
    cd "{{ root }}/example" && flutter run -d {{ device }}

# Clean build artifacts
clean:
    cargo clean
    cd "{{ root }}" && flutter clean
    cd "{{ root }}/example" && flutter clean
    rm -rf "{{ root }}/web/pkg"
