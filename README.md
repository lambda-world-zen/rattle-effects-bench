# Rattle Effects benchmarks

Compare JavaScript, Scala with Cats Effect and Rattle with Rattle Effects on three synthetic workloads. No room logs or private inputs are needed. Regenerate the bundled inputs with `python3 generate.py`.

* A ballot with 1,001 voters reaches a majority on the last vote.
* An 84-event task simulation leaves one pending task, 28 completions and eight decisions.
* Two elections with three and five voters change the leader. The expected states are in oracle.txt.

On Apple silicon set RIG to an absolute directory containing jdk/Contents/Home (JDK 21), bin/scala-cli, and rattle/ with the ARM64 compiler executable named rattle and its library directory. Install Node on PATH. Run `bash build.sh && bash run.sh` here. Rattle uses -O3 and --unproved. See NOTICE for compiler and library sources. Use the supplied inputs only. These reducers assume valid operations and bounded indices.
These are matching in-memory reducers in current JavaScript, Scala and Rattle.
They measure the projected decisions, not the complete server or the bridge.
One operation builds a fresh trace synchronously, using a direct JS call,
Cats Effect IO.delay with unsafeRunSync, or Effect.defer with run. The JVM
includes a scheduler crossing per replay. The results cannot isolate language
speed from runtime and allocation costs.

All traces must match before any timing. Each process warms for at least
5 seconds and 10,000 operations, samples 30,000 single calls, then counts
operations in five 10-second windows. The last fields per result are p50,
p99 and maximum nanoseconds, five rates per second, a consumed result and
peak process RSS in bytes. Timers are hrtime.bigint, nanoTime and Instant.
The run directory holds traces and Darwin time logs. Load averages are
printed around each process. Compare repeated runs on this shared machine.
