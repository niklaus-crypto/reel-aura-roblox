#!/bin/sh
set -eu
cd "$(dirname "$0")"
lune run tests/compile
lune run build
for suite in loop balance models network persistence phone assets
do
    lune run "tests/$suite"
done
lune run camera-test
lune run tests/exports
lune run home-view models
