#!/usr/bin/env bats
# Unit tests for the GCR ssh-agent user preset shipped by this image.
#
# The preset makes gcr-ssh-agent.socket start at user-manager startup so that
# SSH_AUTH_SOCK is in the systemd user environment before cosmic-comp spawns.
# Without it, terminals launched by the comp keybind (Super+T) inherit comp's
# environment snapshot and have no agent, while app-list launches (systemd
# activated) do. See custom/system-files/.../95-cosmic-ssh-agent.preset.
#
# These tests read files only; no image build. Run with:
#   bats tests/unit/ssh-agent-preset_test.bats

PRESET_FILE="${BATS_TEST_DIRNAME}/../../custom/system-files/usr/lib/systemd/user-preset/95-cosmic-ssh-agent.preset"
BUILD_SCRIPT="${BATS_TEST_DIRNAME}/../../build/15-system-optimizations.sh"

@test "user preset file exists at its system-files location" {
    [ -f "${PRESET_FILE}" ]
}

@test "preset enables the gcr ssh-agent socket" {
    run grep -E '^enable[[:space:]]+gcr-ssh-agent\.socket$' "${PRESET_FILE}"
    [ "${status}" -eq 0 ]
}

@test "preset disables nothing else unexpectedly" {
    # The preset file must not turn on or off any other unit, so future edits
    # keep the change to the single agent socket.
    run grep -Ec '^(enable|disable)' "${PRESET_FILE}"
    [ "${status}" -eq 0 ]
    [ "${output}" -eq 1 ]
}

@test "build script installs the preset into the image" {
    run grep -F 'cp -v "${SYSTEM_FILES_DIR}"/usr/lib/systemd/user-preset/*.preset' "${BUILD_SCRIPT}"
    [ "${status}" -eq 0 ]
    # The target directory must exist before the copy.
    run grep -F 'mkdir -p /usr/lib/systemd/user-preset/' "${BUILD_SCRIPT}"
    [ "${status}" -eq 0 ]
}

@test "build script is shellcheck clean" {
    run shellcheck -x "${BUILD_SCRIPT}"
    [ "${status}" -eq 0 ]
}
