
setup_file() {
    load 'test_helper/common-setup'
    _common_setup
}

setup() {
    load 'test_helper/bats-support/load'
    load 'test_helper/bats-assert/load'

    export INSTALLER_CONFIG_URL="${TEST_SERVER_URL}/${TEST_BASENAME}/#branch#/projects.json"
    export INSTALLER_SELF_URL="${TEST_SERVER_URL}/${TEST_BASENAME}/installer.sh"
    export INSTALLER_CONFIG_SCM='plain'
}

@test "list projects from default stream" {
    run installer.sh list

    assert_output --partial "Stream branch 'main' is selected (default)"
    assert_output --partial "Available projects:"
    assert_output --partial "project1"
    assert_output --partial "project2"
    assert_output --partial "project3"
    assert_output --partial "category: test category"
    assert_output --partial "path: sub/project3"
}

@test "list projects from non default stream" {
    run installer.sh --stream feature1 list

    assert_output --partial "Stream branch 'feature1' is selected"
    assert_output --partial "Available projects:"
    assert_output --partial "project11"
    assert_output --partial "category: non default stream"
}

@test "list projects from read-only directory" {
    if [[ "$(id -u)" -eq 0 ]]; then
        skip "permission check skipped when running as root"
    fi

    mkdir -p "$TEST_FILE_TMPDIR/readonly_dir"
    chmod 555 "$TEST_FILE_TMPDIR/readonly_dir"

    run bash -c "cd '$TEST_FILE_TMPDIR/readonly_dir' && installer.sh list"
    chmod 755 "$TEST_FILE_TMPDIR/readonly_dir"

    [ "$status" -eq 0 ]
    assert_output --partial "Stream branch 'main' is selected (default)"
    assert_output --partial "Available projects:"
    assert_output --partial "project1"
    [ ! -f "$TEST_FILE_TMPDIR/readonly_dir/projects.json" ]
}

@test "list projects does not create projects.json in working directory" {
    rm -f "$TEST_FILE_TMPDIR/projects.json"

    run installer.sh list

    [ "$status" -eq 0 ]
    [ ! -f "$TEST_FILE_TMPDIR/projects.json" ]
}

teardown_file() {
    kill "$(< "$TEST_FILE_TMPDIR/.test-server.pid")"
}
