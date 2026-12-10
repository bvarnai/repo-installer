# installer - a configuration based repository installer

![CI badge](https://github.com/bvarnai/repo-installer/actions/workflows/ci.yml/badge.svg)

**installer** is a tool to help users to work with multiple *Git* repositories from the initial clone to getting updates.

**Where does it fit?**

I worked in a Java development team, we had about 15 repositories. I needed a simple tool which is

- Self-contained and updateable
- Configuration based
- Supports development `streams` (for example parallel tooling for java17, java21 etc.)
- *Git* only (minimal platform specific code)

and **nothing** more.

:bulb: I use the word *project* interchangeably with *repository*

## Table of contents

- [installer - a configuration based repository installer](#installer---a-configuration-based-repository-installer)
  - [Table of contents](#table-of-contents)
  - [Demo](#demo)
  - [Installation](#installation)
    - [Supported SCM types](#supported-scm-types)
      - [GitHub](#github)
        - [Token configuration](#token-configuration)
      - [Bitbucket Enterprise](#bitbucket-enterprise)
        - [Token configuration](#token-configuration-1)
      - [Plain HTTP](#plain-http)
    - [Getting started for the first time](#getting-started-for-the-first-time)
    - [Git credentials](#git-credentials)
    - [Prerequisites](#prerequisites)
  - [Configuration](#configuration)
    - [Workspace](#workspace)
    - [Configuration file](#configuration-file)
  - [Usage](#usage)
    - [Options](#options)
      - [Options for development/testing](#options-for-developmenttesting)
    - [Link mode](#link-mode)
    - [Stream explained](#stream-explained)
    - [Custom environments](#custom-environments)
      - [Dependencies](#dependencies)
      - [Link/unlink](#linkunlink)
      - [Classifier](#classifier)
    - [git-drev support](#git-drev-support)
    - [Commands](#commands)
      - [help](#help)
      - [list](#list)
      - [install](#install)
      - [update](#update)
  - [FAQ](#faq)
  - [Development notes](#development-notes)

---

## Demo

![installer demo](docs/demo.gif)

---

## Installation

For easier understanding of the initial steps, the following diagram provides an overview

![Overview](docs/overview.png)

To get started, you will need the following

- Configuration file aka `projects.json` (see [Configuration file](#configuration-file))

And these environment variables pointing to your configuration

- `INSTALLER_CONFIG_URL` - URL of the configuration `projects.json`
- `INSTALLER_CONFIG_SCM` - type of SCM (GitHub etc.) used for the configuration

If you are using GitHub, only `INSTALLER_CONFIG_URL` is needed.

:memo: For the best user experience, I recommend forking **installer** and set defaults according to your environment

### Supported SCM types

**installer** needs to know how to get the configuration file from the SCM without actually cloning it. This means assembling a URL used by `curl` to get the configuration. The following SCM types are supported:
  - github - GitHub *[default]*
  - bitbucket_server - Bitbucket Enterprise (server/data center)
  - plain - Plain HTTP

:bulb: This is only used for configuration file discovery, you can use any *Git* platform later for your projects. Authentication for *Git* commands is based on your *Git* configuration.

:warning: Bitbucket Cloud is not yet supported

#### GitHub

To get the configuration file the following URL format is used:

```text
https://#token#@raw.githubusercontent.com/<user or organization>/<repo name>/#branch#/<path to file>/<file name>
```
The following variables are used in the URL:

- `#token#` is replaced with `INSTALLER_CONFIG_TOKEN` env. variable which holds your *Personal access token* or PAT
- `#branch#` is replaced with the current branch (this done automatically)

##### Token configuration

To create token or PAT follow the official guide [Creating a personal access token (classic)](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens#creating-a-personal-access-token-classic)

Make sure you set `repo` scope (and nothing more) when creating the PAT.

![github-pat](docs/github-pat.png)

:bulb: Token is needed for private repositories only

For example, using your private repositories would need the following settings:
```bash
export INSTALLER_CONFIG_URL=https://#token#@raw.githubusercontent.com/user/repo/#branch#/projects.json
export INSTALLER_CONFIG_TOKEN=1bacnotmyrealtoken123beefbea
```

#### Bitbucket Enterprise

Since Bitbucket uses the URL's query string to specify the branch, there is no need to use special URL variables. The format is the following:

```text
https://<server url>/projects/<project name>/repos/<repo name>/raw/<path to file>/<file name>?<branch>
```

##### Token configuration

To create token or `HTTP access token` follow the official guide [HTTP access tokens](https://confluence.atlassian.com/bitbucketserver/http-access-tokens-939515499.html)

Make sure you set `Project read` and `Repository read` permissions (and nothing more) when creating the token.

![bitbucket-token](docs/bitbucket-token.png)

Token is inserted in the header using `curl`

```text
-H Authorization: Bearer ${token}
```

:bulb: Token is needed for private repositories only

For example, using your private repositories would need the following settings:
```bash
export INSTALLER_CONFIG_URL=https://contoso/projects/project/repos/repo/raw/projects.json
export INSTALLER_CONFIG_SCM=bitbucket_server
export INSTALLER_CONFIG_TOKEN=1bacnotmyrealtoken123beefbea
```

#### Plain HTTP

This type is mainly used for testing and is very similar to GitHub's format, except that token authentication is not supported.

To get the configuration file the following URL format is used:

```text
https://<server url>/<server path>/#branch#/<path to file>/<file name>
```
The following variables are used in the URL:

- `#branch#` is replaced with the current/working branch (replaced automatically by the script)

For example, using your `localhost` server for configuration:
```bash
export INSTALLER_CONFIG_URL=https://localhost:8080/folder/#branch#/projects.json
```

Branches are simply folders like `main`, `master` etc.

:memo: You can set these variables in `~/.profile` or `~/.bashrc` to make them permanent

### Getting started for the first time

Next get the **installer** with `curl` for the first time:

```bash
curl -L https://raw.githubusercontent.com/bvarnai/repo-installer/main/src/installer.sh -o installer.sh && chmod +x installer.sh
```

Finally run **installer** in the current working directory:

```bash
./installer.sh
```
:tada: Once downloaded **installer** will upgrade itself, no need to run `curl` again.

### Git credentials

:warning: **installer** doesn't manage your *Git* credentials (ssh keys etc.) in any way. You need to set up *Git* credentials to work with the repositories specified in your configuration

### Prerequisites

Following tools are required and must be installed:
  - `git`
  - `curl`
  - `jq`
  - `sed`
  - `uname`
  - `awk`
  - `grep`
  - `mktemp`
  - `readlink`
  - `find`
  - `xargs`
  - `bash` >= 4.0.0

## Configuration

### Workspace

Workspace is the directory where your repositories/projects are cloned. It's also the current working directory where **installer** runs. Projects in the configuration
are specified *relative* to this directory.

`install` and `update` require a writable working directory and save `projects.json` there. `list` (without `--use-local-config`) downloads `projects.json` to a temporary file and works from read-only directories without writing to CWD.

Example layout with `installer.sh` present:
```text
workspace-root
  project1
  project2
  subfolder/project3
  installer.sh
  projects.json
```

### Configuration file

The configuration file is called `projects.json` and it's downloaded using the `INSTALLER_CONFIG_URL` environment variable. It contains information about all your *Git* projects, including setup instructions.

```json
{
  "bootstrap": "myproject",
  "projects": [
    {
      "name": "myproject",
      "category": "development",
      "default": "true",
      "urls": {
        "fetch": "https://github.com/octocat/Hello-World.git",
        "push": "git@github.com:octocat/Hello-World.git"
      },
      "cloneOptions": "--depth 1",
      "configuration": [
        "core.autocrlf false",
        "core.safecrlf false"
      ],
      "branch": "master",
      "update": "true",
      "rebase": "false",
      "submodules": "true",
      "doLast": [
        "./do_something.sh"
      ]
    }
  ]
}
```

| Elements       |                          |       | Description |
| -------------- | ------------------------ | ----  | ----------- |
| bootstrap      |                          |       | Bootstrap project is always added implicitly. Referenced by `name` in `projects`          |
| projects       |                          |       | Array of projects |
|                | name                     |       | Project name |
|                | path                     |       | Project path. Relative to workspace root. If not specified `name` will be used as path *[optional]* |
|                | category                 |       | Project category. Informal tagging of projects. Displayed during project listing *[optional]* |
|                | default                  |       | Whether to install the project if no project set is specified |
|                | urls                     |       | *Git* repository URLs |
|                |                          | fetch | URL used for `fetch` |
|                |                          | push  | URL used for `push`. If not specified `fetch` URL will be used *[optional]* |
|                | cloneOptions             |       | Options passed to `git clone` (for example `--depth 1` for a shallow clone) *[optional]* |
|                | configuration            |       | Array of repository-scoped `git config --local` key-value pairs *[optional]* |
|                | branch                   |       | Default branch |
|                | update                   |       | Whether to force the repository update and reset to latest on the default branch |
|                | rebase                   |       | Pass `--rebase=true` or `--rebase=false` to `git pull` when `update` is `true` (defaults to `false`) *[optional]* |
|                | use_classifier           |       | Whether to dynamically add platform/classifier suffix/placeholder to git URL *[optional]* |
|                | submodules               |       | Whether to recursively initialize and update Git submodules *[optional]* |
|                | doLast                   |       | Array of shell commands to execute after repository update *[optional]* |



:memo: Additional notes
- A bootstrap project is simply a project that is always installed
- :warning: A bootstrap project must be set to default `default==true` as well
- Different `fetch` and `push` URLs can be used to reduce load in *Git* hosting server, for example use `https` for `fetch` and `ssh` for `push`
- Setting `update==false` means repositories are fetched but not updated. This is desirable for development projects, so working branches are left unchanged
- :warning: Setting `update==true` means repositories are fetched, reset and updated. This also means the branch will be switched to the default branch
- Setting `submodules==true` will recursively initialize submodules on the initial clone. During updates, submodules are only updated if `update==true` is also enabled. If `update==false`, submodules are left unchanged to prevent overwriting active developer work.

:bulb: You can use a bootstrap project to host your DevOps scripts etc. for example doLast scripts

## Usage

Command syntax is the following:
```bash
./installer.sh [options] [<command>] [arguments]
```

Optional elements are shown in brackets []. For example, command may take a list of projects as an argument.

### Options

- `-y, --yes` - skip user prompts
- `--link` - use symlinks to target directory
- `--branch` - overrides `branch` setting in configuration
- `--stream` - specifies the `stream` of the configuration
- `--clone-options` - overrides `cloneOptions` in configuration
- `--fetch-all` - fetches all remotes, branches
- `--prune` - prune during fetch
- `--git-quiet` - pass `--quiet` to git commands (not everything is suppressed)
- `--skip-dolast` - do not run `doLast` commands (useful in CI environments where some setup is not wanted)
- `--skip-git-drev` - do not synchronize `git-drev` repositories (useful in CI environments where `git-drev` assets are not needed)

#### Options for development/testing

- `--skip-self-update` - skip the script update step
- `--use-local-config` - use a local configuration file

### Link mode

In some cases, you don't want to have a fresh clone of a project to save some time. For example *Jenkins* multibranch  pipeline would create a new workspace and make a fresh clone using **installer**. This is where `link` mode can help.

Example *Jenkinsfile*:

```groovy
pipeline {

    environment {

        // installer configuration
        INSTALLER_SELF_URL = 'https://raw.githubusercontent.com/bvarnai/repo-installer/#branch#/src/installer.sh'
        INSTALLER_CONFIG_URL = 'https://raw.githubusercontent.com/bvarnai/repo-installer/#branch#/src/projects.json'

        // use a directory outside of job's workspace
        SHARED_WORKSPACE = "${WORKSPACE}/../shared_workspace"
    }

    stages {
        stage('Prepare workspace') {
            steps {
                // install dependencies
                sh '''
                mkdir -p ${SHARED_WORKSPACE}

                curl -s -o installer.sh -L ${INSTALLER_SELF_URL} && chmod +x installer.sh
                ./installer.sh --yes --link ${SHARED_WORKSPACE} myproject1 myproject2
                '''
            }
        }
        stage ('Next') {
            steps {
              ...
            }
        }
    }
}
```

This will create symlinks `myproject1` and `myproject2` in the job's workspace, pointing to `../shared_workspace/myproject1` and `../shared_workspace/myproject2` directories respectively.

:warning: If you have multiple executors, parallel jobs might be running on the same shared workspace directory. This can be prevented by using the `EXECUTOR_NUMBER` variable

```groovy
SHARED_WORKSPACE = "${WORKSPACE}/../shared_workspace/${EXECUTOR_NUMBER}"
```

### Stream explained

Suppose a team is migrating from Java 8 to Java 17 on a `java17` branch while `main` stays on Java 8. Each branch keeps its own `projects.json` with its matching JDK, tools, and default repository branches—forming two parallel `stream`s.

To switch tooling to the `java17` stream, pass `--stream`:
```bash
./installer.sh --stream java17 update
```

Developers staying on `main` run `update` as usual:
```bash
./installer.sh --stream main update
```

### Custom environments

#### Dependencies

In some cases you want/need to manage your dependencies independently from the environment. For example *Git for Windows* does not include `jq` by default.
You can add custom code to **installer** to bootstrap `jq` and download it on the fly.

```bash
function user_get_dependencies()
{
  # put your code here
  :
}
```

This function could override the following globals with the location of these executables:
- `INSTALLER_JQ`
- `INSTALLER_CURL`
- `INSTALLER_GIT_DREV`

An example implementation for `jq` for *Linux/Git Bash*

```bash
function user_get_dependencies()
{
  if jq --version > /dev/null 2>&1; then
    # jq is available in PATH
    INSTALLER_JQ='jq'
  elif .installer/jq --version > /dev/null 2>&1; then
    # jq is available in local temp
    INSTALLER_JQ='.installer/jq'
  else
    # jq will be downloaded
    local system
    system=$(uname -s)
    local JQSourceURL
    if [[ "${system}" == "Linux" ]]; then
      JQSourceURL='https://github.com/jqlang/jq/releases/download/jq-1.7.1/jq-linux-amd64'
    elif [[ "${system}" =~ ^(MINGW64_NT|MSYS_NT) ]]; then
      JQSourceURL='https://github.com/jqlang/jq/releases/download/jq-1.7.1/jq-windows-amd64.exe'
    else
      err "Unsupported system ${system}"
      exit 1
    fi
    INSTALLER_JQ='.installer/jq'
  fi

  if [[ -n ${JQSourceURL} ]]; then
    log "Getting jq..."
    local httpCode
    httpCode=$(curl_get "${JQSourceURL}" '' "${INSTALLER_JQ}")
    if [[ ${httpCode} -ne 200 ]] ; then
      err "Failed to download jq binary"
      exit 1
    fi

    # set executable permission
    chmod +x "${INSTALLER_JQ}" > /dev/null 2>&1;
  fi
}
```

:memo: I recommend to use `.installer` directory as a "temp" directory used to store dependencies

#### Link/unlink

Creating symbolic links might be platform specific. It's definitely the case for *Windows* clients.

There are user functions `user_link` and `user_unlink` to handle symbolic links.

The default implementation is tested on the following platforms:
- Linux amd64 - Ubuntu
- Windows amd64 - Git for Windows 64 bit
  - 2.41.0+

#### Classifier

This hook dynamically modifies Git URLs using a platform or variant name. By default, it resolves to `linux` or `windows` based on `uname -s`.

```bash
function user_classifier()
{
  # put your code here
  :
}
```

This hook is called with the project name as the first argument (`$1`). You can override this hook with an external script or custom function by setting the `INSTALLER_CLASSIFIER` environment variable:

```bash
export INSTALLER_CLASSIFIER="/path/to/my_custom_classifier.sh"
```

### git-drev support

**installer** has automated support for [git-drev](https://github.com/bvarnai/git-drev) metadata repositories.

If a repository being installed or updated contains a `git-drev` repository configuration file (`.git-drev.yaml`, `.git-drev.yml`, `.git-drev/config.yaml`, or `.git-drev/config.yml`), the installer will automatically execute `git-drev get` to download or update the directory revision contents (e.g. `data/` folder) associated with the current commit metadata.

By default, the installer looks up `git-drev` on your `PATH`, or you can override its location using `INSTALLER_GIT_DREV` in `user_get_dependencies`. You can skip `git-drev` synchronization by passing `--skip-git-drev`.

### Commands

The following commands are available. For options see [Options](#options)

---
#### help

```bash
./installer.sh help
```

Displays the help.

---
#### list

```bash
./installer.sh list
```

Lists available projects. Downloads the stream configuration to a temporary file (unless `--use-local-config` is passed) and works from read-only directories.

---
#### install

```bash
./installer.sh install [project...]
```

Installs a project(s). This is the default command, if nothing else is specified.

Arguments:

- `project` - the list of projects to install separated by a whitespace

:memo: If you run `install` without any arguments, all projects marked `default==true` will be installed

---
#### update

```bash
./installer.sh update
```

Updates existing projects in the current directory.

---

## FAQ

To be added. If you have any questions, just create an issue and I will respond.

## Development notes

- I used Google's [Shell Style Guide](https://google.github.io/styleguide/shellguide.html) with the help of [ShellCheck](https://www.shellcheck.net/)
- Tests written in [Bats-core: Bash Automated Testing System](https://github.com/bats-core/bats-core)
