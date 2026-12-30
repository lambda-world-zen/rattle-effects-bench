set -euo pipefail
test "$(uname -sm)" = "Darwin arm64"
w=$PWD
RIG=${RIG:?set RIG to the benchmark toolchain directory}
export JAVA_HOME="$RIG/jdk/Contents/Home" COURSIER_CACHE="$RIG/coursier" COURSIER_ARCHIVE_CACHE="$RIG/coursier-arc" HOME="$RIG/home"
export SCALA_CLI_HOME="$RIG/home" PATH="$JAVA_HOME/bin:$RIG/bin:$PATH"
libs=(); deps=
for c in core os access global alloc heap std; do libs+=("$c=library/$c/src/lib.rt$deps"); deps="$deps,$c"; done
(cd "$RIG/rattle"; ./rattle build --unproved -O3 --target aarch64-macos --crate-name bench --output "$w/bench" --library-crates core,os,access,global,alloc,heap,std "${libs[@]}" "effects=$w/lib.rt,core,std" "bench=$w/bench.rt,core,std,effects")
scala-cli --power package --server=false --jvm system bench.scala --assembly --preamble=false -o bench.jar -f
