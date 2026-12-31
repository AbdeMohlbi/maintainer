# Maintainer

requires zig [0.17.1](https://ziglang.org/documentation/0.17.1/)

inspired by [posix_utilities](https://github.com/AbdeMohlbi/posix_utilities)

### Build command

```zig
zig build-exe src/main.zig --name Maintainer
```

### To build and deploy to other machines

```sh
zig build-exe src/main.zig --name Maintainer
mkdir dist
cp Maintainer dist/
chmod +x dist/Maintainer
ditto -c -k --sequesterRsrc dist Maintainer.zip
```

### To run all tests

```sh
zig build test  --summary all
```

### supported commands with their options

new:
- without arguments: create a new empty changelog file
- "-r" description PR_LINK: create a new empty changelog file with the description and PR_LINK as content
- --help: displays help of the new command
- --version: displays the version of the new command

list
- without arguments: lists all available commands
- --help: displays help of the list command
- --version: displays the version of the list command

release
- without arguments: iterates therough all the changelog files (.yaml) under `pending_changelogs` dir and inserts their contents as changelog entries in `CHANGELOG.md`
- -d: iterates therough all the changelog files (.yaml) under `pending_changelogs` dir and inserts their contents as changelog entries in `CHANGELOG.md`, those entries differ from the `without arguments` option that they do not have the PR link in each entry (which may be usable for external readers)
- -t TAG: tags the head of `CHANGELOG.md` with TAG
- --help: displays help of the release command
- --version: displays the version of the release command

count
- EXTENSION: counts the number of files with the provided EXTENSION in the current tree
- --help: displays help of the release command
- --version: displays the version of the release command