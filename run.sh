set -euo pipefail
test "$(uname -sm)" = "Darwin arm64"
export LC_ALL=C LANG=C
java=${RIG:?set RIG to the benchmark toolchain directory}/jdk/Contents/Home/bin/java
dir=$(mktemp -d ./run.XXXXXX)
echo "$dir"
node -v
"$java" -version
sysctl -n machdep.cpu.brand_string
shasum -a 256 *.txt *.rt bench.mjs bench.scala
command_for(){
 case "$1" in
 js) cmd=(node bench.mjs);;
 scala) cmd=("$java" -Xms512m -Xmx512m -XX:+UseG1GC -jar bench.jar);;
 rt) cmd=(./bench);;
 esac
}
for task in votes day flow; do
 for lang in js scala rt; do
  command_for "$lang"
  "${cmd[@]}" "$task.txt" > "$dir/$task.$lang"
  cmp "$dir/$task.js" "$dir/$task.$lang"
 done
 echo "$task matched"
done
cmp oracle.txt "$dir/flow.js"
awk 'NF!=1002 || $1001!=10100 || $1002!=10201 {exit 1}' "$dir/votes.js"
awk 'NF!=84 || $84!=401280800 {exit 1}' "$dir/day.js"
echo "all checks passed"
for task in votes day flow; do
 for lang in js scala rt; do
  command_for "$lang"
  p="$dir/$task.$lang"
  uptime
  /usr/bin/time -l "${cmd[@]}" "$task.txt" time > "$p.out" 2> "$p.time"
  head -1 "$p.out" | cmp "$p" -
  echo "$task $lang $(tail -1 "$p.out") $(awk '/maximum resident/{print $1}' "$p.time")"
  uptime
 done
done
