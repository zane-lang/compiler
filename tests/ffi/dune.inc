; Written by tests/gen/gen_rules.ml. Promote a change with `dune promote`.

(subdir
 fixtures/archives/one
 (rule
  (targets tally.a)
  (deps (glob_files tally.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} tally.a tally.archive))))

(subdir
 fixtures/archives/two
 (rule
  (targets tally.a)
  (deps (glob_files tally.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} tally.a tally.archive))))

(subdir
 fixtures/pluginExported/clip
 (rule
  (targets level.a)
  (deps (glob_files level.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} level.a level.archive))))

(subdir
 fixtures/reject/archiveDirective
 (rule
  (targets linked.a)
  (deps (glob_files linked.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} linked.a linked.archive))))

(subdir
 fixtures/reject/archiveExport
 (rule
  (targets exported.a)
  (deps (glob_files exported.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} exported.a exported.archive))))

(subdir
 fixtures/reject/archiveLabel
 (rule
  (targets labelled.a)
  (deps (glob_files labelled.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} labelled.a labelled.archive))))

(subdir
 fixtures/reject/archiveTarget
 (rule
  (targets other.a)
  (deps (glob_files other.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} other.a other.archive))))

(subdir
 fixtures/reject/archivedConstant
 (rule
  (targets token.a)
  (deps (glob_files token.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} token.a token.archive))))

(subdir
 fixtures/reject/archivedConstructor
 (rule
  (targets started.a)
  (deps (glob_files started.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} started.a started.archive))))

(subdir
 fixtures/reject/archivedExternalConstructor
 (rule
  (targets started.a)
  (deps (glob_files started.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} started.a started.archive))))

(subdir
 fixtures/reject/archivedFunction
 (rule
  (targets token.a)
  (deps (glob_files token.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} token.a token.archive))))

(subdir
 fixtures/reject/archivedHeaderConstructor
 (rule
  (targets counted.a)
  (deps (glob_files counted.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} counted.a counted.archive))))

(subdir
 fixtures/reject/archivedLibraryConstructor
 (rule
  (targets unbuffered.a)
  (deps (glob_files unbuffered.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} unbuffered.a unbuffered.archive))))

(subdir
 fixtures/reject/archivedSplitState
 (rule
  (targets split.a)
  (deps (glob_files split.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} split.a split.archive))))

(subdir
 fixtures/reject/archivedState
 (rule
  (targets counter.a)
  (deps (glob_files counter.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} counter.a counter.archive))))

(subdir
 fixtures/reject/archivedStrippedState
 (rule
  (targets stripped.a)
  (deps (glob_files stripped.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} stripped.a stripped.archive))))

(subdir
 fixtures/reject/objectLinkerSet
 (rule
  (targets hooks.a)
  (deps (glob_files hooks.archive/*) (env_var ZANE_CC) (env_var AR) (env_var STRIP))
  (action
   (run sh %{dep:../../../archive} hooks.a hooks.archive))))

(rule
 (deps (source_tree fixtures/allocated))
 (action
  (with-stdout-to
   allocated.optimized.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --optimize --package fixtures/allocated))))

(rule
 (alias runtest)
 (action
  (diff golden/allocated.optimized.cgt allocated.optimized.cgt.actual)))

(rule
 (deps (source_tree fixtures/allocated))
 (targets allocated.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build allocated.exe --package fixtures/allocated)))

(rule
 (deps (source_tree fixtures/allocated))
 (targets allocated.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build allocated.optimized.exe --optimize --package fixtures/allocated)))

(rule
 (deps (source_tree fixtures/allocated))
 (targets allocated.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build allocated.tiered.exe --tiered --package fixtures/allocated)))

(rule
 (deps (source_tree fixtures/allocated))
 (targets allocated.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up allocated.tier1 --package fixtures/allocated)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    allocated.checked.out.actual
    (run ./allocated.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/allocated.out allocated.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    allocated.unchecked.out.actual
    (run ./allocated.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/allocated.out allocated.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    allocated.optimized.checked.out.actual
    (run ./allocated.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/allocated.out allocated.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    allocated.optimized.unchecked.out.actual
    (run ./allocated.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/allocated.out allocated.optimized.unchecked.out.actual)))

(rule
 (deps allocated.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./allocated.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    allocated.tiered.checked.out.actual
    (run ./allocated.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/allocated.out allocated.tiered.checked.out.actual)))

(rule
 (deps allocated.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./allocated.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    allocated.tiered.unchecked.out.actual
    (run ./allocated.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/allocated.out allocated.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/archives) fixtures/archives/one/tally.a fixtures/archives/two/tally.a)
 (targets archives.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build archives.exe --package fixtures/archives/app --package fixtures/archives/one --package fixtures/archives/two)))

(rule
 (deps (source_tree fixtures/archives) fixtures/archives/one/tally.a fixtures/archives/two/tally.a)
 (targets archives.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build archives.optimized.exe --optimize --package fixtures/archives/app --package fixtures/archives/one --package fixtures/archives/two)))

(rule
 (deps (source_tree fixtures/archives) fixtures/archives/one/tally.a fixtures/archives/two/tally.a)
 (targets archives.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build archives.tiered.exe --tiered --package fixtures/archives/app --package fixtures/archives/one --package fixtures/archives/two)))

(rule
 (deps (source_tree fixtures/archives) fixtures/archives/one/tally.a fixtures/archives/two/tally.a)
 (targets archives.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up archives.tier1 --package fixtures/archives/app --package fixtures/archives/one --package fixtures/archives/two)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    archives.checked.out.actual
    (run ./archives.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/archives.out archives.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    archives.unchecked.out.actual
    (run ./archives.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/archives.out archives.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    archives.optimized.checked.out.actual
    (run ./archives.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/archives.out archives.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    archives.optimized.unchecked.out.actual
    (run ./archives.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/archives.out archives.optimized.unchecked.out.actual)))

(rule
 (deps archives.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./archives.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    archives.tiered.checked.out.actual
    (run ./archives.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/archives.out archives.tiered.checked.out.actual)))

(rule
 (deps archives.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./archives.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    archives.tiered.unchecked.out.actual
    (run ./archives.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/archives.out archives.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/argumentHomes))
 (targets argumentHomes.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build argumentHomes.exe --package fixtures/argumentHomes/app --package fixtures/argumentHomes/feed --package fixtures/argumentHomes/grid --package fixtures/argumentHomes/json --package fixtures/argumentHomes/maps --package fixtures/argumentHomes/printing --package fixtures/argumentHomes/shapes --package fixtures/argumentHomes/words)))

(rule
 (deps (source_tree fixtures/argumentHomes))
 (targets argumentHomes.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build argumentHomes.optimized.exe --optimize --package fixtures/argumentHomes/app --package fixtures/argumentHomes/feed --package fixtures/argumentHomes/grid --package fixtures/argumentHomes/json --package fixtures/argumentHomes/maps --package fixtures/argumentHomes/printing --package fixtures/argumentHomes/shapes --package fixtures/argumentHomes/words)))

(rule
 (deps (source_tree fixtures/argumentHomes))
 (targets argumentHomes.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build argumentHomes.tiered.exe --tiered --package fixtures/argumentHomes/app --package fixtures/argumentHomes/feed --package fixtures/argumentHomes/grid --package fixtures/argumentHomes/json --package fixtures/argumentHomes/maps --package fixtures/argumentHomes/printing --package fixtures/argumentHomes/shapes --package fixtures/argumentHomes/words)))

(rule
 (deps (source_tree fixtures/argumentHomes))
 (targets argumentHomes.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up argumentHomes.tier1 --package fixtures/argumentHomes/app --package fixtures/argumentHomes/feed --package fixtures/argumentHomes/grid --package fixtures/argumentHomes/json --package fixtures/argumentHomes/maps --package fixtures/argumentHomes/printing --package fixtures/argumentHomes/shapes --package fixtures/argumentHomes/words)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    argumentHomes.checked.out.actual
    (run ./argumentHomes.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/argumentHomes.out argumentHomes.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    argumentHomes.unchecked.out.actual
    (run ./argumentHomes.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/argumentHomes.out argumentHomes.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    argumentHomes.optimized.checked.out.actual
    (run ./argumentHomes.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/argumentHomes.out argumentHomes.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    argumentHomes.optimized.unchecked.out.actual
    (run ./argumentHomes.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/argumentHomes.out argumentHomes.optimized.unchecked.out.actual)))

(rule
 (deps argumentHomes.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./argumentHomes.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    argumentHomes.tiered.checked.out.actual
    (run ./argumentHomes.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/argumentHomes.out argumentHomes.tiered.checked.out.actual)))

(rule
 (deps argumentHomes.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./argumentHomes.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    argumentHomes.tiered.unchecked.out.actual
    (run ./argumentHomes.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/argumentHomes.out argumentHomes.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/assembly))
 (targets assembly.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build assembly.exe --package fixtures/assembly)))

(rule
 (deps (source_tree fixtures/assembly))
 (targets assembly.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build assembly.optimized.exe --optimize --package fixtures/assembly)))

(rule
 (deps (source_tree fixtures/assembly))
 (targets assembly.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build assembly.tiered.exe --tiered --package fixtures/assembly)))

(rule
 (deps (source_tree fixtures/assembly))
 (targets assembly.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up assembly.tier1 --package fixtures/assembly)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    assembly.checked.out.actual
    (run ./assembly.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/assembly.out assembly.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    assembly.unchecked.out.actual
    (run ./assembly.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/assembly.out assembly.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    assembly.optimized.checked.out.actual
    (run ./assembly.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/assembly.out assembly.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    assembly.optimized.unchecked.out.actual
    (run ./assembly.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/assembly.out assembly.optimized.unchecked.out.actual)))

(rule
 (deps assembly.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./assembly.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    assembly.tiered.checked.out.actual
    (run ./assembly.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/assembly.out assembly.tiered.checked.out.actual)))

(rule
 (deps assembly.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./assembly.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    assembly.tiered.unchecked.out.actual
    (run ./assembly.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/assembly.out assembly.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/bytes))
 (action
  (with-stdout-to
   bytes.optimized.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --optimize --package fixtures/bytes))))

(rule
 (alias runtest)
 (action
  (diff golden/bytes.optimized.cgt bytes.optimized.cgt.actual)))

(rule
 (deps (source_tree fixtures/bytes))
 (targets bytes.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build bytes.exe --package fixtures/bytes)))

(rule
 (deps (source_tree fixtures/bytes))
 (targets bytes.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build bytes.optimized.exe --optimize --package fixtures/bytes)))

(rule
 (deps (source_tree fixtures/bytes))
 (targets bytes.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build bytes.tiered.exe --tiered --package fixtures/bytes)))

(rule
 (deps (source_tree fixtures/bytes))
 (targets bytes.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up bytes.tier1 --package fixtures/bytes)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    bytes.checked.out.actual
    (run ./bytes.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/bytes.out bytes.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    bytes.unchecked.out.actual
    (run ./bytes.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/bytes.out bytes.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    bytes.optimized.checked.out.actual
    (run ./bytes.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/bytes.out bytes.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    bytes.optimized.unchecked.out.actual
    (run ./bytes.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/bytes.out bytes.optimized.unchecked.out.actual)))

(rule
 (deps bytes.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./bytes.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    bytes.tiered.checked.out.actual
    (run ./bytes.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/bytes.out bytes.tiered.checked.out.actual)))

(rule
 (deps bytes.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./bytes.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    bytes.tiered.unchecked.out.actual
    (run ./bytes.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/bytes.out bytes.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/cStrings))
 (targets cStrings.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build cStrings.exe --package fixtures/cStrings)))

(rule
 (deps (source_tree fixtures/cStrings))
 (targets cStrings.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build cStrings.optimized.exe --optimize --package fixtures/cStrings)))

(rule
 (deps (source_tree fixtures/cStrings))
 (targets cStrings.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build cStrings.tiered.exe --tiered --package fixtures/cStrings)))

(rule
 (deps (source_tree fixtures/cStrings))
 (targets cStrings.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up cStrings.tier1 --package fixtures/cStrings)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    cStrings.checked.out.actual
    (run ./cStrings.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/cStrings.out cStrings.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    cStrings.unchecked.out.actual
    (run ./cStrings.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/cStrings.out cStrings.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    cStrings.optimized.checked.out.actual
    (run ./cStrings.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/cStrings.out cStrings.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    cStrings.optimized.unchecked.out.actual
    (run ./cStrings.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/cStrings.out cStrings.optimized.unchecked.out.actual)))

(rule
 (deps cStrings.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./cStrings.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    cStrings.tiered.checked.out.actual
    (run ./cStrings.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/cStrings.out cStrings.tiered.checked.out.actual)))

(rule
 (deps cStrings.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./cStrings.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    cStrings.tiered.unchecked.out.actual
    (run ./cStrings.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/cStrings.out cStrings.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/callbackNull))
 (targets callbackNull.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build callbackNull.exe --package fixtures/callbackNull)))

(rule
 (deps (source_tree fixtures/callbackNull))
 (targets callbackNull.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build callbackNull.optimized.exe --optimize --package fixtures/callbackNull)))

(rule
 (deps (source_tree fixtures/callbackNull))
 (targets callbackNull.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build callbackNull.tiered.exe --tiered --package fixtures/callbackNull)))

(rule
 (deps (source_tree fixtures/callbackNull))
 (targets callbackNull.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up callbackNull.tier1 --package fixtures/callbackNull)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    callbackNull.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./callbackNull.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/callbackNull.out callbackNull.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    callbackNull.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./callbackNull.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/callbackNull.out callbackNull.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    callbackNull.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./callbackNull.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/callbackNull.out callbackNull.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    callbackNull.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./callbackNull.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/callbackNull.out callbackNull.optimized.unchecked.out.actual)))

(rule
 (deps callbackNull.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./callbackNull.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    callbackNull.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./callbackNull.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/callbackNull.out callbackNull.tiered.checked.out.actual)))

(rule
 (deps callbackNull.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./callbackNull.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    callbackNull.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./callbackNull.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/callbackNull.out callbackNull.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/callbackValues))
 (action
  (with-stdout-to
   callbackValues.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/callbackValues))))

(rule
 (alias runtest)
 (action
  (diff golden/callbackValues.cgt callbackValues.cgt.actual)))

(rule
 (deps (source_tree fixtures/callbackValues))
 (targets callbackValues.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build callbackValues.exe --package fixtures/callbackValues)))

(rule
 (deps (source_tree fixtures/callbackValues))
 (targets callbackValues.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build callbackValues.optimized.exe --optimize --package fixtures/callbackValues)))

(rule
 (deps (source_tree fixtures/callbackValues))
 (targets callbackValues.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build callbackValues.tiered.exe --tiered --package fixtures/callbackValues)))

(rule
 (deps (source_tree fixtures/callbackValues))
 (targets callbackValues.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up callbackValues.tier1 --package fixtures/callbackValues)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    callbackValues.checked.out.actual
    (run ./callbackValues.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/callbackValues.out callbackValues.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    callbackValues.unchecked.out.actual
    (run ./callbackValues.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/callbackValues.out callbackValues.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    callbackValues.optimized.checked.out.actual
    (run ./callbackValues.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/callbackValues.out callbackValues.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    callbackValues.optimized.unchecked.out.actual
    (run ./callbackValues.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/callbackValues.out callbackValues.optimized.unchecked.out.actual)))

(rule
 (deps callbackValues.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./callbackValues.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    callbackValues.tiered.checked.out.actual
    (run ./callbackValues.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/callbackValues.out callbackValues.tiered.checked.out.actual)))

(rule
 (deps callbackValues.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./callbackValues.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    callbackValues.tiered.unchecked.out.actual
    (run ./callbackValues.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/callbackValues.out callbackValues.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/calls))
 (action
  (with-stdout-to
   calls.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/calls/app --package fixtures/calls/lib))))

(rule
 (alias runtest)
 (action
  (diff golden/calls.cgt calls.cgt.actual)))

(rule
 (deps (source_tree fixtures/calls))
 (action
  (with-stdout-to
   calls.optimized.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --optimize --package fixtures/calls/app --package fixtures/calls/lib))))

(rule
 (alias runtest)
 (action
  (diff golden/calls.optimized.cgt calls.optimized.cgt.actual)))

(rule
 (deps (source_tree fixtures/calls))
 (targets calls.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build calls.exe --package fixtures/calls/app --package fixtures/calls/lib)))

(rule
 (deps (source_tree fixtures/calls))
 (targets calls.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build calls.optimized.exe --optimize --package fixtures/calls/app --package fixtures/calls/lib)))

(rule
 (deps (source_tree fixtures/calls))
 (targets calls.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build calls.tiered.exe --tiered --package fixtures/calls/app --package fixtures/calls/lib)))

(rule
 (deps (source_tree fixtures/calls))
 (targets calls.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up calls.tier1 --package fixtures/calls/app --package fixtures/calls/lib)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    calls.checked.out.actual
    (run ./calls.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/calls.out calls.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    calls.unchecked.out.actual
    (run ./calls.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/calls.out calls.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    calls.optimized.checked.out.actual
    (run ./calls.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/calls.out calls.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    calls.optimized.unchecked.out.actual
    (run ./calls.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/calls.out calls.optimized.unchecked.out.actual)))

(rule
 (deps calls.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./calls.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    calls.tiered.checked.out.actual
    (run ./calls.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/calls.out calls.tiered.checked.out.actual)))

(rule
 (deps calls.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./calls.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    calls.tiered.unchecked.out.actual
    (run ./calls.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/calls.out calls.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/capabilityWrappers))
 (targets capabilityWrappers.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build capabilityWrappers.exe --package fixtures/capabilityWrappers/app --package fixtures/capabilityWrappers/meters --package fixtures/capabilityWrappers/wraps)))

(rule
 (deps (source_tree fixtures/capabilityWrappers))
 (targets capabilityWrappers.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build capabilityWrappers.optimized.exe --optimize --package fixtures/capabilityWrappers/app --package fixtures/capabilityWrappers/meters --package fixtures/capabilityWrappers/wraps)))

(rule
 (deps (source_tree fixtures/capabilityWrappers))
 (targets capabilityWrappers.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build capabilityWrappers.tiered.exe --tiered --package fixtures/capabilityWrappers/app --package fixtures/capabilityWrappers/meters --package fixtures/capabilityWrappers/wraps)))

(rule
 (deps (source_tree fixtures/capabilityWrappers))
 (targets capabilityWrappers.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up capabilityWrappers.tier1 --package fixtures/capabilityWrappers/app --package fixtures/capabilityWrappers/meters --package fixtures/capabilityWrappers/wraps)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    capabilityWrappers.checked.out.actual
    (run ./capabilityWrappers.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/capabilityWrappers.out capabilityWrappers.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    capabilityWrappers.unchecked.out.actual
    (run ./capabilityWrappers.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/capabilityWrappers.out capabilityWrappers.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    capabilityWrappers.optimized.checked.out.actual
    (run ./capabilityWrappers.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/capabilityWrappers.out capabilityWrappers.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    capabilityWrappers.optimized.unchecked.out.actual
    (run ./capabilityWrappers.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/capabilityWrappers.out capabilityWrappers.optimized.unchecked.out.actual)))

(rule
 (deps capabilityWrappers.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./capabilityWrappers.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    capabilityWrappers.tiered.checked.out.actual
    (run ./capabilityWrappers.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/capabilityWrappers.out capabilityWrappers.tiered.checked.out.actual)))

(rule
 (deps capabilityWrappers.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./capabilityWrappers.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    capabilityWrappers.tiered.unchecked.out.actual
    (run ./capabilityWrappers.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/capabilityWrappers.out capabilityWrappers.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/comptimeC))
 (action
  (with-stdout-to
   comptimeC.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/comptimeC))))

(rule
 (alias runtest)
 (action
  (diff golden/comptimeC.cgt comptimeC.cgt.actual)))

(rule
 (deps (source_tree fixtures/comptimeC))
 (targets comptimeC.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build comptimeC.exe --package fixtures/comptimeC)))

(rule
 (deps (source_tree fixtures/comptimeC))
 (targets comptimeC.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build comptimeC.optimized.exe --optimize --package fixtures/comptimeC)))

(rule
 (deps (source_tree fixtures/comptimeC))
 (targets comptimeC.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build comptimeC.tiered.exe --tiered --package fixtures/comptimeC)))

(rule
 (deps (source_tree fixtures/comptimeC))
 (targets comptimeC.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up comptimeC.tier1 --package fixtures/comptimeC)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    comptimeC.checked.out.actual
    (run ./comptimeC.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/comptimeC.out comptimeC.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    comptimeC.unchecked.out.actual
    (run ./comptimeC.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/comptimeC.out comptimeC.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    comptimeC.optimized.checked.out.actual
    (run ./comptimeC.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/comptimeC.out comptimeC.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    comptimeC.optimized.unchecked.out.actual
    (run ./comptimeC.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/comptimeC.out comptimeC.optimized.unchecked.out.actual)))

(rule
 (deps comptimeC.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./comptimeC.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    comptimeC.tiered.checked.out.actual
    (run ./comptimeC.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/comptimeC.out comptimeC.tiered.checked.out.actual)))

(rule
 (deps comptimeC.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./comptimeC.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    comptimeC.tiered.unchecked.out.actual
    (run ./comptimeC.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/comptimeC.out comptimeC.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/comptimeLibrary))
 (action
  (with-stdout-to
   comptimeLibrary.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt "--no-root" --package fixtures/comptimeLibrary))))

(rule
 (alias runtest)
 (action
  (diff golden/comptimeLibrary.cgt comptimeLibrary.cgt.actual)))

(rule
 (deps (source_tree fixtures/contextCapability))
 (action
  (with-stdout-to
   contextCapability.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/contextCapability))))

(rule
 (alias runtest)
 (action
  (diff golden/contextCapability.cgt contextCapability.cgt.actual)))

(rule
 (deps (source_tree fixtures/contextCapability))
 (targets contextCapability.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build contextCapability.exe --package fixtures/contextCapability)))

(rule
 (deps (source_tree fixtures/contextCapability))
 (targets contextCapability.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build contextCapability.optimized.exe --optimize --package fixtures/contextCapability)))

(rule
 (deps (source_tree fixtures/contextCapability))
 (targets contextCapability.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build contextCapability.tiered.exe --tiered --package fixtures/contextCapability)))

(rule
 (deps (source_tree fixtures/contextCapability))
 (targets contextCapability.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up contextCapability.tier1 --package fixtures/contextCapability)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    contextCapability.checked.out.actual
    (run ./contextCapability.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/contextCapability.out contextCapability.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    contextCapability.unchecked.out.actual
    (run ./contextCapability.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/contextCapability.out contextCapability.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    contextCapability.optimized.checked.out.actual
    (run ./contextCapability.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/contextCapability.out contextCapability.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    contextCapability.optimized.unchecked.out.actual
    (run ./contextCapability.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/contextCapability.out contextCapability.optimized.unchecked.out.actual)))

(rule
 (deps contextCapability.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./contextCapability.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    contextCapability.tiered.checked.out.actual
    (run ./contextCapability.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/contextCapability.out contextCapability.tiered.checked.out.actual)))

(rule
 (deps contextCapability.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./contextCapability.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    contextCapability.tiered.unchecked.out.actual
    (run ./contextCapability.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/contextCapability.out contextCapability.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/contexts))
 (targets contexts.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build contexts.exe --package fixtures/contexts)))

(rule
 (deps (source_tree fixtures/contexts))
 (targets contexts.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build contexts.optimized.exe --optimize --package fixtures/contexts)))

(rule
 (deps (source_tree fixtures/contexts))
 (targets contexts.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build contexts.tiered.exe --tiered --package fixtures/contexts)))

(rule
 (deps (source_tree fixtures/contexts))
 (targets contexts.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up contexts.tier1 --package fixtures/contexts)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    contexts.checked.out.actual
    (run ./contexts.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/contexts.out contexts.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    contexts.unchecked.out.actual
    (run ./contexts.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/contexts.out contexts.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    contexts.optimized.checked.out.actual
    (run ./contexts.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/contexts.out contexts.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    contexts.optimized.unchecked.out.actual
    (run ./contexts.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/contexts.out contexts.optimized.unchecked.out.actual)))

(rule
 (deps contexts.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./contexts.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    contexts.tiered.checked.out.actual
    (run ./contexts.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/contexts.out contexts.tiered.checked.out.actual)))

(rule
 (deps contexts.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./contexts.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    contexts.tiered.unchecked.out.actual
    (run ./contexts.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/contexts.out contexts.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/crowded))
 (targets crowded.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build crowded.exe --package fixtures/crowded)))

(rule
 (deps (source_tree fixtures/crowded))
 (targets crowded.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build crowded.optimized.exe --optimize --package fixtures/crowded)))

(rule
 (deps (source_tree fixtures/crowded))
 (targets crowded.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build crowded.tiered.exe --tiered --package fixtures/crowded)))

(rule
 (deps (source_tree fixtures/crowded))
 (targets crowded.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up crowded.tier1 --package fixtures/crowded)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    crowded.checked.out.actual
    (run ./crowded.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/crowded.out crowded.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    crowded.unchecked.out.actual
    (run ./crowded.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/crowded.out crowded.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    crowded.optimized.checked.out.actual
    (run ./crowded.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/crowded.out crowded.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    crowded.optimized.unchecked.out.actual
    (run ./crowded.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/crowded.out crowded.optimized.unchecked.out.actual)))

(rule
 (deps crowded.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./crowded.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    crowded.tiered.checked.out.actual
    (run ./crowded.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/crowded.out crowded.tiered.checked.out.actual)))

(rule
 (deps crowded.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./crowded.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    crowded.tiered.unchecked.out.actual
    (run ./crowded.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/crowded.out crowded.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/foldedExports))
 (action
  (with-stdout-to
   foldedExports.optimized.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --optimize --package fixtures/foldedExports))))

(rule
 (alias runtest)
 (action
  (diff golden/foldedExports.optimized.cgt foldedExports.optimized.cgt.actual)))

(rule
 (deps (source_tree fixtures/foldedExports))
 (targets foldedExports.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build foldedExports.exe --package fixtures/foldedExports)))

(rule
 (deps (source_tree fixtures/foldedExports))
 (targets foldedExports.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build foldedExports.optimized.exe --optimize --package fixtures/foldedExports)))

(rule
 (deps (source_tree fixtures/foldedExports))
 (targets foldedExports.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build foldedExports.tiered.exe --tiered --package fixtures/foldedExports)))

(rule
 (deps (source_tree fixtures/foldedExports))
 (targets foldedExports.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up foldedExports.tier1 --package fixtures/foldedExports)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    foldedExports.checked.out.actual
    (run ./foldedExports.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/foldedExports.out foldedExports.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    foldedExports.unchecked.out.actual
    (run ./foldedExports.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/foldedExports.out foldedExports.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    foldedExports.optimized.checked.out.actual
    (run ./foldedExports.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/foldedExports.out foldedExports.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    foldedExports.optimized.unchecked.out.actual
    (run ./foldedExports.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/foldedExports.out foldedExports.optimized.unchecked.out.actual)))

(rule
 (deps foldedExports.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./foldedExports.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    foldedExports.tiered.checked.out.actual
    (run ./foldedExports.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/foldedExports.out foldedExports.tiered.checked.out.actual)))

(rule
 (deps foldedExports.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./foldedExports.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    foldedExports.tiered.unchecked.out.actual
    (run ./foldedExports.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/foldedExports.out foldedExports.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/folding))
 (action
  (with-stdout-to
   folding.optimized.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --optimize --package fixtures/folding))))

(rule
 (alias runtest)
 (action
  (diff golden/folding.optimized.cgt folding.optimized.cgt.actual)))

(rule
 (deps (source_tree fixtures/folding))
 (targets folding.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build folding.exe --package fixtures/folding)))

(rule
 (deps (source_tree fixtures/folding))
 (targets folding.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build folding.optimized.exe --optimize --package fixtures/folding)))

(rule
 (deps (source_tree fixtures/folding))
 (targets folding.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build folding.tiered.exe --tiered --package fixtures/folding)))

(rule
 (deps (source_tree fixtures/folding))
 (targets folding.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up folding.tier1 --package fixtures/folding)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    folding.checked.out.actual
    (run ./folding.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/folding.out folding.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    folding.unchecked.out.actual
    (run ./folding.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/folding.out folding.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    folding.optimized.checked.out.actual
    (run ./folding.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/folding.out folding.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    folding.optimized.unchecked.out.actual
    (run ./folding.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/folding.out folding.optimized.unchecked.out.actual)))

(rule
 (deps folding.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./folding.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    folding.tiered.checked.out.actual
    (run ./folding.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/folding.out folding.tiered.checked.out.actual)))

(rule
 (deps folding.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./folding.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    folding.tiered.unchecked.out.actual
    (run ./folding.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/folding.out folding.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/functions))
 (action
  (with-stdout-to
   functions.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/functions))))

(rule
 (alias runtest)
 (action
  (diff golden/functions.cgt functions.cgt.actual)))

(rule
 (deps (source_tree fixtures/functions))
 (targets functions.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build functions.exe --package fixtures/functions)))

(rule
 (deps (source_tree fixtures/functions))
 (targets functions.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build functions.optimized.exe --optimize --package fixtures/functions)))

(rule
 (deps (source_tree fixtures/functions))
 (targets functions.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build functions.tiered.exe --tiered --package fixtures/functions)))

(rule
 (deps (source_tree fixtures/functions))
 (targets functions.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up functions.tier1 --package fixtures/functions)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    functions.checked.out.actual
    (run ./functions.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/functions.out functions.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    functions.unchecked.out.actual
    (run ./functions.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/functions.out functions.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    functions.optimized.checked.out.actual
    (run ./functions.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/functions.out functions.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    functions.optimized.unchecked.out.actual
    (run ./functions.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/functions.out functions.optimized.unchecked.out.actual)))

(rule
 (deps functions.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./functions.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    functions.tiered.checked.out.actual
    (run ./functions.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/functions.out functions.tiered.checked.out.actual)))

(rule
 (deps functions.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./functions.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    functions.tiered.unchecked.out.actual
    (run ./functions.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/functions.out functions.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/genericContexts))
 (targets genericContexts.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build genericContexts.exe --package fixtures/genericContexts/app --package fixtures/genericContexts/ticks)))

(rule
 (deps (source_tree fixtures/genericContexts))
 (targets genericContexts.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build genericContexts.optimized.exe --optimize --package fixtures/genericContexts/app --package fixtures/genericContexts/ticks)))

(rule
 (deps (source_tree fixtures/genericContexts))
 (targets genericContexts.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build genericContexts.tiered.exe --tiered --package fixtures/genericContexts/app --package fixtures/genericContexts/ticks)))

(rule
 (deps (source_tree fixtures/genericContexts))
 (targets genericContexts.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up genericContexts.tier1 --package fixtures/genericContexts/app --package fixtures/genericContexts/ticks)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    genericContexts.checked.out.actual
    (run ./genericContexts.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/genericContexts.out genericContexts.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    genericContexts.unchecked.out.actual
    (run ./genericContexts.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/genericContexts.out genericContexts.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    genericContexts.optimized.checked.out.actual
    (run ./genericContexts.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/genericContexts.out genericContexts.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    genericContexts.optimized.unchecked.out.actual
    (run ./genericContexts.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/genericContexts.out genericContexts.optimized.unchecked.out.actual)))

(rule
 (deps genericContexts.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./genericContexts.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    genericContexts.tiered.checked.out.actual
    (run ./genericContexts.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/genericContexts.out genericContexts.tiered.checked.out.actual)))

(rule
 (deps genericContexts.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./genericContexts.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    genericContexts.tiered.unchecked.out.actual
    (run ./genericContexts.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/genericContexts.out genericContexts.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/handles))
 (action
  (with-stdout-to
   handles.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/handles))))

(rule
 (alias runtest)
 (action
  (diff golden/handles.cgt handles.cgt.actual)))

(rule
 (deps (source_tree fixtures/handles))
 (targets handles.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build handles.exe --package fixtures/handles)))

(rule
 (deps (source_tree fixtures/handles))
 (targets handles.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build handles.optimized.exe --optimize --package fixtures/handles)))

(rule
 (deps (source_tree fixtures/handles))
 (targets handles.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build handles.tiered.exe --tiered --package fixtures/handles)))

(rule
 (deps (source_tree fixtures/handles))
 (targets handles.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up handles.tier1 --package fixtures/handles)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    handles.checked.out.actual
    (run ./handles.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/handles.out handles.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    handles.unchecked.out.actual
    (run ./handles.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/handles.out handles.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    handles.optimized.checked.out.actual
    (run ./handles.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/handles.out handles.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    handles.optimized.unchecked.out.actual
    (run ./handles.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/handles.out handles.optimized.unchecked.out.actual)))

(rule
 (deps handles.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./handles.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    handles.tiered.checked.out.actual
    (run ./handles.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/handles.out handles.tiered.checked.out.actual)))

(rule
 (deps handles.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./handles.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    handles.tiered.unchecked.out.actual
    (run ./handles.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/handles.out handles.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/hazard))
 (targets hazard.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build hazard.exe --package fixtures/hazard)))

(rule
 (deps (source_tree fixtures/hazard))
 (targets hazard.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build hazard.optimized.exe --optimize --package fixtures/hazard)))

(rule
 (deps (source_tree fixtures/hazard))
 (targets hazard.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build hazard.tiered.exe --tiered --package fixtures/hazard)))

(rule
 (deps (source_tree fixtures/hazard))
 (targets hazard.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up hazard.tier1 --package fixtures/hazard)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    hazard.checked.out.actual
    (run ./hazard.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/hazard.out hazard.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    hazard.unchecked.out.actual
    (run ./hazard.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/hazard.out hazard.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    hazard.optimized.checked.out.actual
    (run ./hazard.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/hazard.optimized.out hazard.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    hazard.optimized.unchecked.out.actual
    (run ./hazard.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/hazard.optimized.out hazard.optimized.unchecked.out.actual)))

(rule
 (deps hazard.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./hazard.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    hazard.tiered.checked.out.actual
    (run ./hazard.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/hazard.out hazard.tiered.checked.out.actual)))

(rule
 (deps hazard.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./hazard.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    hazard.tiered.unchecked.out.actual
    (run ./hazard.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/hazard.out hazard.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/heldSnapshot))
 (action
  (with-stdout-to
   heldSnapshot.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/heldSnapshot))))

(rule
 (alias runtest)
 (action
  (diff golden/heldSnapshot.cgt heldSnapshot.cgt.actual)))

(rule
 (deps (source_tree fixtures/keptStrings))
 (targets keptStrings.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build keptStrings.exe --package fixtures/keptStrings)))

(rule
 (deps (source_tree fixtures/keptStrings))
 (targets keptStrings.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build keptStrings.optimized.exe --optimize --package fixtures/keptStrings)))

(rule
 (deps (source_tree fixtures/keptStrings))
 (targets keptStrings.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build keptStrings.tiered.exe --tiered --package fixtures/keptStrings)))

(rule
 (deps (source_tree fixtures/keptStrings))
 (targets keptStrings.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up keptStrings.tier1 --package fixtures/keptStrings)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    keptStrings.checked.out.actual
    (run ./keptStrings.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/keptStrings.out keptStrings.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    keptStrings.unchecked.out.actual
    (run ./keptStrings.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/keptStrings.out keptStrings.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    keptStrings.optimized.checked.out.actual
    (run ./keptStrings.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/keptStrings.out keptStrings.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    keptStrings.optimized.unchecked.out.actual
    (run ./keptStrings.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/keptStrings.out keptStrings.optimized.unchecked.out.actual)))

(rule
 (deps keptStrings.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./keptStrings.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    keptStrings.tiered.checked.out.actual
    (run ./keptStrings.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/keptStrings.out keptStrings.tiered.checked.out.actual)))

(rule
 (deps keptStrings.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./keptStrings.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    keptStrings.tiered.unchecked.out.actual
    (run ./keptStrings.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/keptStrings.out keptStrings.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/lentStrings))
 (action
  (with-stdout-to
   lentStrings.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/lentStrings))))

(rule
 (alias runtest)
 (action
  (diff golden/lentStrings.cgt lentStrings.cgt.actual)))

(rule
 (deps (source_tree fixtures/lentStrings))
 (targets lentStrings.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lentStrings.exe --package fixtures/lentStrings)))

(rule
 (deps (source_tree fixtures/lentStrings))
 (targets lentStrings.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lentStrings.optimized.exe --optimize --package fixtures/lentStrings)))

(rule
 (deps (source_tree fixtures/lentStrings))
 (targets lentStrings.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lentStrings.tiered.exe --tiered --package fixtures/lentStrings)))

(rule
 (deps (source_tree fixtures/lentStrings))
 (targets lentStrings.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up lentStrings.tier1 --package fixtures/lentStrings)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lentStrings.checked.out.actual
    (run ./lentStrings.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentStrings.out lentStrings.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lentStrings.unchecked.out.actual
    (run ./lentStrings.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentStrings.out lentStrings.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lentStrings.optimized.checked.out.actual
    (run ./lentStrings.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentStrings.out lentStrings.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lentStrings.optimized.unchecked.out.actual
    (run ./lentStrings.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentStrings.out lentStrings.optimized.unchecked.out.actual)))

(rule
 (deps lentStrings.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lentStrings.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lentStrings.tiered.checked.out.actual
    (run ./lentStrings.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lentStrings.out lentStrings.tiered.checked.out.actual)))

(rule
 (deps lentStrings.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lentStrings.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lentStrings.tiered.unchecked.out.actual
    (run ./lentStrings.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lentStrings.out lentStrings.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/lentToSubjects))
 (action
  (with-stdout-to
   lentToSubjects.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/lentToSubjects))))

(rule
 (alias runtest)
 (action
  (diff golden/lentToSubjects.cgt lentToSubjects.cgt.actual)))

(rule
 (deps (source_tree fixtures/lentToSubjects))
 (targets lentToSubjects.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lentToSubjects.exe --package fixtures/lentToSubjects)))

(rule
 (deps (source_tree fixtures/lentToSubjects))
 (targets lentToSubjects.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lentToSubjects.optimized.exe --optimize --package fixtures/lentToSubjects)))

(rule
 (deps (source_tree fixtures/lentToSubjects))
 (targets lentToSubjects.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lentToSubjects.tiered.exe --tiered --package fixtures/lentToSubjects)))

(rule
 (deps (source_tree fixtures/lentToSubjects))
 (targets lentToSubjects.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up lentToSubjects.tier1 --package fixtures/lentToSubjects)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lentToSubjects.checked.out.actual
    (run ./lentToSubjects.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentToSubjects.out lentToSubjects.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lentToSubjects.unchecked.out.actual
    (run ./lentToSubjects.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentToSubjects.out lentToSubjects.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lentToSubjects.optimized.checked.out.actual
    (run ./lentToSubjects.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentToSubjects.out lentToSubjects.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lentToSubjects.optimized.unchecked.out.actual
    (run ./lentToSubjects.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentToSubjects.out lentToSubjects.optimized.unchecked.out.actual)))

(rule
 (deps lentToSubjects.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lentToSubjects.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lentToSubjects.tiered.checked.out.actual
    (run ./lentToSubjects.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lentToSubjects.out lentToSubjects.tiered.checked.out.actual)))

(rule
 (deps lentToSubjects.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lentToSubjects.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lentToSubjects.tiered.unchecked.out.actual
    (run ./lentToSubjects.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lentToSubjects.out lentToSubjects.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/longSpan))
 (targets longSpan.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build longSpan.exe --package fixtures/longSpan)))

(rule
 (deps (source_tree fixtures/longSpan))
 (targets longSpan.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build longSpan.optimized.exe --optimize --package fixtures/longSpan)))

(rule
 (deps (source_tree fixtures/longSpan))
 (targets longSpan.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build longSpan.tiered.exe --tiered --package fixtures/longSpan)))

(rule
 (deps (source_tree fixtures/longSpan))
 (targets longSpan.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up longSpan.tier1 --package fixtures/longSpan)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    longSpan.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./longSpan.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/longSpan.out longSpan.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    longSpan.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./longSpan.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/longSpan.out longSpan.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    longSpan.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./longSpan.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/longSpan.out longSpan.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    longSpan.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./longSpan.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/longSpan.out longSpan.optimized.unchecked.out.actual)))

(rule
 (deps longSpan.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./longSpan.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    longSpan.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./longSpan.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/longSpan.out longSpan.tiered.checked.out.actual)))

(rule
 (deps longSpan.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./longSpan.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    longSpan.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./longSpan.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/longSpan.out longSpan.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/longSpanField))
 (targets longSpanField.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build longSpanField.exe --package fixtures/longSpanField)))

(rule
 (deps (source_tree fixtures/longSpanField))
 (targets longSpanField.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build longSpanField.optimized.exe --optimize --package fixtures/longSpanField)))

(rule
 (deps (source_tree fixtures/longSpanField))
 (targets longSpanField.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build longSpanField.tiered.exe --tiered --package fixtures/longSpanField)))

(rule
 (deps (source_tree fixtures/longSpanField))
 (targets longSpanField.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up longSpanField.tier1 --package fixtures/longSpanField)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    longSpanField.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./longSpanField.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/longSpanField.out longSpanField.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    longSpanField.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./longSpanField.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/longSpanField.out longSpanField.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    longSpanField.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./longSpanField.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/longSpanField.out longSpanField.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    longSpanField.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./longSpanField.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/longSpanField.out longSpanField.optimized.unchecked.out.actual)))

(rule
 (deps longSpanField.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./longSpanField.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    longSpanField.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./longSpanField.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/longSpanField.out longSpanField.tiered.checked.out.actual)))

(rule
 (deps longSpanField.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./longSpanField.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    longSpanField.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./longSpanField.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/longSpanField.out longSpanField.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/noObject))
 (targets noObject.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build noObject.exe --package fixtures/noObject)))

(rule
 (deps (source_tree fixtures/noObject))
 (targets noObject.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build noObject.optimized.exe --optimize --package fixtures/noObject)))

(rule
 (deps (source_tree fixtures/noObject))
 (targets noObject.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build noObject.tiered.exe --tiered --package fixtures/noObject)))

(rule
 (deps (source_tree fixtures/noObject))
 (targets noObject.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up noObject.tier1 --package fixtures/noObject)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    noObject.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./noObject.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/noObject.out noObject.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    noObject.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./noObject.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/noObject.out noObject.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    noObject.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./noObject.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/noObject.out noObject.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    noObject.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./noObject.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/noObject.out noObject.optimized.unchecked.out.actual)))

(rule
 (deps noObject.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./noObject.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    noObject.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./noObject.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/noObject.out noObject.tiered.checked.out.actual)))

(rule
 (deps noObject.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./noObject.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    noObject.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./noObject.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/noObject.out noObject.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/ownBytes))
 (targets ownBytes.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build ownBytes.exe --package fixtures/ownBytes)))

(rule
 (deps (source_tree fixtures/ownBytes))
 (targets ownBytes.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build ownBytes.optimized.exe --optimize --package fixtures/ownBytes)))

(rule
 (deps (source_tree fixtures/ownBytes))
 (targets ownBytes.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build ownBytes.tiered.exe --tiered --package fixtures/ownBytes)))

(rule
 (deps (source_tree fixtures/ownBytes))
 (targets ownBytes.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up ownBytes.tier1 --package fixtures/ownBytes)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    ownBytes.checked.out.actual
    (run ./ownBytes.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/ownBytes.out ownBytes.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    ownBytes.unchecked.out.actual
    (run ./ownBytes.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/ownBytes.out ownBytes.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    ownBytes.optimized.checked.out.actual
    (run ./ownBytes.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/ownBytes.out ownBytes.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    ownBytes.optimized.unchecked.out.actual
    (run ./ownBytes.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/ownBytes.out ownBytes.optimized.unchecked.out.actual)))

(rule
 (deps ownBytes.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./ownBytes.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    ownBytes.tiered.checked.out.actual
    (run ./ownBytes.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/ownBytes.out ownBytes.tiered.checked.out.actual)))

(rule
 (deps ownBytes.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./ownBytes.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    ownBytes.tiered.unchecked.out.actual
    (run ./ownBytes.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/ownBytes.out ownBytes.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/packageForeign))
 (targets packageForeign.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build packageForeign.exe --package fixtures/packageForeign/app --package fixtures/packageForeign/celled --package fixtures/packageForeign/scaled --package fixtures/packageForeign/tagged)))

(rule
 (deps (source_tree fixtures/packageForeign))
 (targets packageForeign.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build packageForeign.optimized.exe --optimize --package fixtures/packageForeign/app --package fixtures/packageForeign/celled --package fixtures/packageForeign/scaled --package fixtures/packageForeign/tagged)))

(rule
 (deps (source_tree fixtures/packageForeign))
 (targets packageForeign.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build packageForeign.tiered.exe --tiered --package fixtures/packageForeign/app --package fixtures/packageForeign/celled --package fixtures/packageForeign/scaled --package fixtures/packageForeign/tagged)))

(rule
 (deps (source_tree fixtures/packageForeign))
 (targets packageForeign.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up packageForeign.tier1 --package fixtures/packageForeign/app --package fixtures/packageForeign/celled --package fixtures/packageForeign/scaled --package fixtures/packageForeign/tagged)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    packageForeign.checked.out.actual
    (run ./packageForeign.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/packageForeign.out packageForeign.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    packageForeign.unchecked.out.actual
    (run ./packageForeign.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/packageForeign.out packageForeign.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    packageForeign.optimized.checked.out.actual
    (run ./packageForeign.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/packageForeign.out packageForeign.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    packageForeign.optimized.unchecked.out.actual
    (run ./packageForeign.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/packageForeign.out packageForeign.optimized.unchecked.out.actual)))

(rule
 (deps packageForeign.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./packageForeign.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    packageForeign.tiered.checked.out.actual
    (run ./packageForeign.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/packageForeign.out packageForeign.tiered.checked.out.actual)))

(rule
 (deps packageForeign.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./packageForeign.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    packageForeign.tiered.unchecked.out.actual
    (run ./packageForeign.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/packageForeign.out packageForeign.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/packageInstances))
 (targets packageInstances.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build packageInstances.exe --package fixtures/packageInstances/app --package fixtures/packageInstances/clap --package fixtures/packageInstances/drum --package fixtures/packageInstances/gui --package fixtures/packageInstances/store --package fixtures/packageInstances/synth)))

(rule
 (deps (source_tree fixtures/packageInstances))
 (targets packageInstances.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build packageInstances.optimized.exe --optimize --package fixtures/packageInstances/app --package fixtures/packageInstances/clap --package fixtures/packageInstances/drum --package fixtures/packageInstances/gui --package fixtures/packageInstances/store --package fixtures/packageInstances/synth)))

(rule
 (deps (source_tree fixtures/packageInstances))
 (targets packageInstances.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build packageInstances.tiered.exe --tiered --package fixtures/packageInstances/app --package fixtures/packageInstances/clap --package fixtures/packageInstances/drum --package fixtures/packageInstances/gui --package fixtures/packageInstances/store --package fixtures/packageInstances/synth)))

(rule
 (deps (source_tree fixtures/packageInstances))
 (targets packageInstances.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up packageInstances.tier1 --package fixtures/packageInstances/app --package fixtures/packageInstances/clap --package fixtures/packageInstances/drum --package fixtures/packageInstances/gui --package fixtures/packageInstances/store --package fixtures/packageInstances/synth)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    packageInstances.checked.out.actual
    (run ./packageInstances.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/packageInstances.out packageInstances.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    packageInstances.unchecked.out.actual
    (run ./packageInstances.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/packageInstances.out packageInstances.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    packageInstances.optimized.checked.out.actual
    (run ./packageInstances.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/packageInstances.out packageInstances.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    packageInstances.optimized.unchecked.out.actual
    (run ./packageInstances.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/packageInstances.out packageInstances.optimized.unchecked.out.actual)))

(rule
 (deps packageInstances.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./packageInstances.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    packageInstances.tiered.checked.out.actual
    (run ./packageInstances.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/packageInstances.out packageInstances.tiered.checked.out.actual)))

(rule
 (deps packageInstances.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./packageInstances.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    packageInstances.tiered.unchecked.out.actual
    (run ./packageInstances.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/packageInstances.out packageInstances.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/packedArrays))
 (targets packedArrays.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build packedArrays.exe --package fixtures/packedArrays)))

(rule
 (deps (source_tree fixtures/packedArrays))
 (targets packedArrays.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build packedArrays.optimized.exe --optimize --package fixtures/packedArrays)))

(rule
 (deps (source_tree fixtures/packedArrays))
 (targets packedArrays.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build packedArrays.tiered.exe --tiered --package fixtures/packedArrays)))

(rule
 (deps (source_tree fixtures/packedArrays))
 (targets packedArrays.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up packedArrays.tier1 --package fixtures/packedArrays)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    packedArrays.checked.out.actual
    (run ./packedArrays.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/packedArrays.out packedArrays.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    packedArrays.unchecked.out.actual
    (run ./packedArrays.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/packedArrays.out packedArrays.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    packedArrays.optimized.checked.out.actual
    (run ./packedArrays.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/packedArrays.out packedArrays.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    packedArrays.optimized.unchecked.out.actual
    (run ./packedArrays.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/packedArrays.out packedArrays.optimized.unchecked.out.actual)))

(rule
 (deps packedArrays.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./packedArrays.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    packedArrays.tiered.checked.out.actual
    (run ./packedArrays.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/packedArrays.out packedArrays.tiered.checked.out.actual)))

(rule
 (deps packedArrays.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./packedArrays.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    packedArrays.tiered.unchecked.out.actual
    (run ./packedArrays.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/packedArrays.out packedArrays.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/retained))
 (targets retained.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build retained.exe --package fixtures/retained/app --package fixtures/retained/lib)))

(rule
 (deps (source_tree fixtures/retained))
 (targets retained.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build retained.optimized.exe --optimize --package fixtures/retained/app --package fixtures/retained/lib)))

(rule
 (deps (source_tree fixtures/retained))
 (targets retained.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build retained.tiered.exe --tiered --package fixtures/retained/app --package fixtures/retained/lib)))

(rule
 (deps (source_tree fixtures/retained))
 (targets retained.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up retained.tier1 --package fixtures/retained/app --package fixtures/retained/lib)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    retained.checked.out.actual
    (run ./retained.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/retained.out retained.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    retained.unchecked.out.actual
    (run ./retained.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/retained.out retained.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    retained.optimized.checked.out.actual
    (run ./retained.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/retained.out retained.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    retained.optimized.unchecked.out.actual
    (run ./retained.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/retained.out retained.optimized.unchecked.out.actual)))

(rule
 (deps retained.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./retained.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    retained.tiered.checked.out.actual
    (run ./retained.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/retained.out retained.tiered.checked.out.actual)))

(rule
 (deps retained.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./retained.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    retained.tiered.unchecked.out.actual
    (run ./retained.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/retained.out retained.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/selfInclude))
 (targets selfInclude.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build selfInclude.exe --package fixtures/selfInclude)))

(rule
 (deps (source_tree fixtures/selfInclude))
 (targets selfInclude.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build selfInclude.optimized.exe --optimize --package fixtures/selfInclude)))

(rule
 (deps (source_tree fixtures/selfInclude))
 (targets selfInclude.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build selfInclude.tiered.exe --tiered --package fixtures/selfInclude)))

(rule
 (deps (source_tree fixtures/selfInclude))
 (targets selfInclude.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up selfInclude.tier1 --package fixtures/selfInclude)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    selfInclude.checked.out.actual
    (run ./selfInclude.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/selfInclude.out selfInclude.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    selfInclude.unchecked.out.actual
    (run ./selfInclude.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/selfInclude.out selfInclude.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    selfInclude.optimized.checked.out.actual
    (run ./selfInclude.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/selfInclude.out selfInclude.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    selfInclude.optimized.unchecked.out.actual
    (run ./selfInclude.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/selfInclude.out selfInclude.optimized.unchecked.out.actual)))

(rule
 (deps selfInclude.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./selfInclude.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    selfInclude.tiered.checked.out.actual
    (run ./selfInclude.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/selfInclude.out selfInclude.tiered.checked.out.actual)))

(rule
 (deps selfInclude.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./selfInclude.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    selfInclude.tiered.unchecked.out.actual
    (run ./selfInclude.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/selfInclude.out selfInclude.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/serialized))
 (targets serialized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build serialized.exe --package fixtures/serialized)))

(rule
 (deps (source_tree fixtures/serialized))
 (targets serialized.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build serialized.optimized.exe --optimize --package fixtures/serialized)))

(rule
 (deps (source_tree fixtures/serialized))
 (targets serialized.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build serialized.tiered.exe --tiered --package fixtures/serialized)))

(rule
 (deps (source_tree fixtures/serialized))
 (targets serialized.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up serialized.tier1 --package fixtures/serialized)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    serialized.checked.out.actual
    (run ./serialized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/serialized.out serialized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    serialized.unchecked.out.actual
    (run ./serialized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/serialized.out serialized.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    serialized.optimized.checked.out.actual
    (run ./serialized.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/serialized.out serialized.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    serialized.optimized.unchecked.out.actual
    (run ./serialized.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/serialized.out serialized.optimized.unchecked.out.actual)))

(rule
 (deps serialized.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./serialized.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    serialized.tiered.checked.out.actual
    (run ./serialized.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/serialized.out serialized.tiered.checked.out.actual)))

(rule
 (deps serialized.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./serialized.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    serialized.tiered.unchecked.out.actual
    (run ./serialized.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/serialized.out serialized.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/serializedCallbacks))
 (targets serializedCallbacks.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build serializedCallbacks.exe --package fixtures/serializedCallbacks)))

(rule
 (deps (source_tree fixtures/serializedCallbacks))
 (targets serializedCallbacks.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build serializedCallbacks.optimized.exe --optimize --package fixtures/serializedCallbacks)))

(rule
 (deps (source_tree fixtures/serializedCallbacks))
 (targets serializedCallbacks.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build serializedCallbacks.tiered.exe --tiered --package fixtures/serializedCallbacks)))

(rule
 (deps (source_tree fixtures/serializedCallbacks))
 (targets serializedCallbacks.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up serializedCallbacks.tier1 --package fixtures/serializedCallbacks)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    serializedCallbacks.checked.out.actual
    (run ./serializedCallbacks.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/serializedCallbacks.out serializedCallbacks.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    serializedCallbacks.unchecked.out.actual
    (run ./serializedCallbacks.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/serializedCallbacks.out serializedCallbacks.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    serializedCallbacks.optimized.checked.out.actual
    (run ./serializedCallbacks.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/serializedCallbacks.out serializedCallbacks.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    serializedCallbacks.optimized.unchecked.out.actual
    (run ./serializedCallbacks.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/serializedCallbacks.out serializedCallbacks.optimized.unchecked.out.actual)))

(rule
 (deps serializedCallbacks.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./serializedCallbacks.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    serializedCallbacks.tiered.checked.out.actual
    (run ./serializedCallbacks.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/serializedCallbacks.out serializedCallbacks.tiered.checked.out.actual)))

(rule
 (deps serializedCallbacks.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./serializedCallbacks.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    serializedCallbacks.tiered.unchecked.out.actual
    (run ./serializedCallbacks.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/serializedCallbacks.out serializedCallbacks.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/structSpans))
 (targets structSpans.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build structSpans.exe --package fixtures/structSpans)))

(rule
 (deps (source_tree fixtures/structSpans))
 (targets structSpans.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build structSpans.optimized.exe --optimize --package fixtures/structSpans)))

(rule
 (deps (source_tree fixtures/structSpans))
 (targets structSpans.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build structSpans.tiered.exe --tiered --package fixtures/structSpans)))

(rule
 (deps (source_tree fixtures/structSpans))
 (targets structSpans.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up structSpans.tier1 --package fixtures/structSpans)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    structSpans.checked.out.actual
    (run ./structSpans.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/structSpans.out structSpans.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    structSpans.unchecked.out.actual
    (run ./structSpans.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/structSpans.out structSpans.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    structSpans.optimized.checked.out.actual
    (run ./structSpans.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/structSpans.out structSpans.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    structSpans.optimized.unchecked.out.actual
    (run ./structSpans.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/structSpans.out structSpans.optimized.unchecked.out.actual)))

(rule
 (deps structSpans.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./structSpans.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    structSpans.tiered.checked.out.actual
    (run ./structSpans.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/structSpans.out structSpans.tiered.checked.out.actual)))

(rule
 (deps structSpans.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./structSpans.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    structSpans.tiered.unchecked.out.actual
    (run ./structSpans.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/structSpans.out structSpans.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/testHost))
 (targets testHost.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build testHost.exe --package fixtures/testHost/test --package fixtures/testHost/widget)))

(rule
 (deps (source_tree fixtures/testHost))
 (targets testHost.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build testHost.optimized.exe --optimize --package fixtures/testHost/test --package fixtures/testHost/widget)))

(rule
 (deps (source_tree fixtures/testHost))
 (targets testHost.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build testHost.tiered.exe --tiered --package fixtures/testHost/test --package fixtures/testHost/widget)))

(rule
 (deps (source_tree fixtures/testHost))
 (targets testHost.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up testHost.tier1 --package fixtures/testHost/test --package fixtures/testHost/widget)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    testHost.checked.out.actual
    (run ./testHost.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/testHost.out testHost.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    testHost.unchecked.out.actual
    (run ./testHost.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/testHost.out testHost.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    testHost.optimized.checked.out.actual
    (run ./testHost.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/testHost.out testHost.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    testHost.optimized.unchecked.out.actual
    (run ./testHost.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/testHost.out testHost.optimized.unchecked.out.actual)))

(rule
 (deps testHost.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./testHost.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    testHost.tiered.checked.out.actual
    (run ./testHost.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/testHost.out testHost.tiered.checked.out.actual)))

(rule
 (deps testHost.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./testHost.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    testHost.tiered.unchecked.out.actual
    (run ./testHost.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/testHost.out testHost.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/archives) fixtures/archives/one/tally.a fixtures/archives/two/tally.a)
 (action
  (with-stdout-to
   archives.released.calls.actual
   (run sh %{dep:released} --calls %{exe:../../bin/zanec/zanec.exe} fixtures/archives))))

(rule
 (alias runtest)
 (action
  (diff golden/archives.released.calls archives.released.calls.actual)))

(rule
 (deps (source_tree fixtures/archives) fixtures/archives/one/tally.a fixtures/archives/two/tally.a)
 (action
  (with-stdout-to
   archives.released.out.actual
   (run sh %{dep:released} %{exe:../../bin/zanec/zanec.exe} fixtures/archives))))

(rule
 (alias runtest)
 (action
  (diff golden/archives.released.out archives.released.out.actual)))

(rule
 (deps (source_tree fixtures/declarations))
 (action
  (with-stdout-to
   declarations.tst.actual
   (run %{exe:../../bin/zanec/zanec.exe} --tst --package fixtures/declarations/app --package fixtures/declarations/fs))))

(rule
 (alias runtest)
 (action
  (diff golden/declarations.tst declarations.tst.actual)))

(rule
 (deps (source_tree fixtures/plugin))
 (targets plugin.plugin.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library plugin.plugin.library --package fixtures/plugin/plugin --package fixtures/plugin/tally --package fixtures/plugin/unused)))

(rule
 (deps (source_tree fixtures/plugin))
 (targets plugin.plugin.optimized.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library plugin.plugin.optimized.library --optimize --package fixtures/plugin/plugin --package fixtures/plugin/tally --package fixtures/plugin/unused)))

(rule
 (deps fixtures/plugin/host.c)
 (targets plugin.host.exe)
 (action
  (run %{exe:../gen/host_cc.exe} --loads-libraries -std=c11 -O1 -pthread -o plugin.host.exe fixtures/plugin/host.c)))

(rule
 (deps plugin.plugin.library plugin.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    plugin.plugin.checked.out.actual
    (run ./plugin.host.exe plugin.plugin.library plugin.plugin.optimized.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/plugin.plugin.out plugin.plugin.checked.out.actual)))

(rule
 (deps plugin.plugin.library plugin.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    plugin.plugin.unchecked.out.actual
    (run ./plugin.host.exe plugin.plugin.optimized.library plugin.plugin.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/plugin.plugin.out plugin.plugin.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/pluginContexts))
 (targets pluginContexts.plugin.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginContexts.plugin.library --package fixtures/pluginContexts/ctx)))

(rule
 (deps (source_tree fixtures/pluginContexts))
 (targets pluginContexts.plugin.optimized.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginContexts.plugin.optimized.library --optimize --package fixtures/pluginContexts/ctx)))

(rule
 (deps fixtures/pluginContexts/host.c)
 (targets pluginContexts.host.exe)
 (action
  (run %{exe:../gen/host_cc.exe} --loads-libraries -std=c11 -O1 -pthread -o pluginContexts.host.exe fixtures/pluginContexts/host.c)))

(rule
 (deps pluginContexts.plugin.library pluginContexts.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    pluginContexts.plugin.checked.out.actual
    (run ./pluginContexts.host.exe pluginContexts.plugin.library pluginContexts.plugin.optimized.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginContexts.plugin.out pluginContexts.plugin.checked.out.actual)))

(rule
 (deps pluginContexts.plugin.library pluginContexts.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    pluginContexts.plugin.unchecked.out.actual
    (run ./pluginContexts.host.exe pluginContexts.plugin.optimized.library pluginContexts.plugin.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginContexts.plugin.out pluginContexts.plugin.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/pluginDepth))
 (targets pluginDepth.plugin.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginDepth.plugin.library "--fixed-region" "4194304" "--spawned-fixed-region" "1048576" --package fixtures/pluginDepth/depth)))

(rule
 (deps (source_tree fixtures/pluginDepth))
 (targets pluginDepth.plugin.optimized.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginDepth.plugin.optimized.library --optimize "--fixed-region" "4194304" "--spawned-fixed-region" "1048576" --package fixtures/pluginDepth/depth)))

(rule
 (deps fixtures/pluginDepth/host.c)
 (targets pluginDepth.host.exe)
 (action
  (run %{exe:../gen/host_cc.exe} --loads-libraries -std=c11 -O1 -pthread -o pluginDepth.host.exe fixtures/pluginDepth/host.c)))

(rule
 (deps pluginDepth.plugin.library pluginDepth.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    pluginDepth.plugin.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./pluginDepth.host.exe pluginDepth.plugin.library pluginDepth.plugin.optimized.library))))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginDepth.plugin.out pluginDepth.plugin.checked.out.actual)))

(rule
 (deps pluginDepth.plugin.library pluginDepth.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    pluginDepth.plugin.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./pluginDepth.host.exe pluginDepth.plugin.optimized.library pluginDepth.plugin.library))))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginDepth.plugin.out pluginDepth.plugin.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/pluginExported) fixtures/pluginExported/clip/level.a)
 (targets pluginExported.plugin.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginExported.plugin.library --package fixtures/pluginExported/amp --package fixtures/pluginExported/clip --package fixtures/pluginExported/quiet)))

(rule
 (deps (source_tree fixtures/pluginExported) fixtures/pluginExported/clip/level.a)
 (targets pluginExported.plugin.optimized.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginExported.plugin.optimized.library --optimize --package fixtures/pluginExported/amp --package fixtures/pluginExported/clip --package fixtures/pluginExported/quiet)))

(rule
 (deps fixtures/pluginExported/host.c)
 (targets pluginExported.host.exe)
 (action
  (run %{exe:../gen/host_cc.exe} --loads-libraries -std=c11 -O1 -pthread -o pluginExported.host.exe fixtures/pluginExported/host.c)))

(rule
 (deps pluginExported.plugin.library pluginExported.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    pluginExported.plugin.checked.out.actual
    (run ./pluginExported.host.exe pluginExported.plugin.library pluginExported.plugin.optimized.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginExported.plugin.out pluginExported.plugin.checked.out.actual)))

(rule
 (deps pluginExported.plugin.library pluginExported.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    pluginExported.plugin.unchecked.out.actual
    (run ./pluginExported.host.exe pluginExported.plugin.optimized.library pluginExported.plugin.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginExported.plugin.out pluginExported.plugin.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/pluginExported) fixtures/pluginExported/clip/level.a)
 (action
  (with-stdout-to
   pluginExported.released.out.actual
   (run sh %{dep:released} --host ./%{dep:pluginExported.host.exe} %{exe:../../bin/zanec/zanec.exe} fixtures/pluginExported))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginExported.released.out pluginExported.released.out.actual)))

(rule
 (deps (source_tree fixtures/pluginHeld))
 (targets pluginHeld.plugin.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginHeld.plugin.library --package fixtures/pluginHeld/held)))

(rule
 (deps (source_tree fixtures/pluginHeld))
 (targets pluginHeld.plugin.optimized.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginHeld.plugin.optimized.library --optimize --package fixtures/pluginHeld/held)))

(rule
 (deps fixtures/pluginHeld/host.c)
 (targets pluginHeld.host.exe)
 (action
  (run %{exe:../gen/host_cc.exe} --loads-libraries -std=c11 -O1 -pthread -o pluginHeld.host.exe fixtures/pluginHeld/host.c)))

(rule
 (deps pluginHeld.plugin.library pluginHeld.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    pluginHeld.plugin.checked.out.actual
    (run ./pluginHeld.host.exe pluginHeld.plugin.library pluginHeld.plugin.optimized.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginHeld.plugin.out pluginHeld.plugin.checked.out.actual)))

(rule
 (deps pluginHeld.plugin.library pluginHeld.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    pluginHeld.plugin.unchecked.out.actual
    (run ./pluginHeld.host.exe pluginHeld.plugin.optimized.library pluginHeld.plugin.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginHeld.plugin.out pluginHeld.plugin.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/pluginLocked))
 (targets pluginLocked.plugin.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginLocked.plugin.library --package fixtures/pluginLocked/locked)))

(rule
 (deps (source_tree fixtures/pluginLocked))
 (targets pluginLocked.plugin.optimized.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginLocked.plugin.optimized.library --optimize --package fixtures/pluginLocked/locked)))

(rule
 (deps fixtures/pluginLocked/host.c)
 (targets pluginLocked.host.exe)
 (action
  (run %{exe:../gen/host_cc.exe} --loads-libraries -std=c11 -O1 -pthread -o pluginLocked.host.exe fixtures/pluginLocked/host.c)))

(rule
 (deps pluginLocked.plugin.library pluginLocked.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    pluginLocked.plugin.checked.out.actual
    (run ./pluginLocked.host.exe pluginLocked.plugin.library pluginLocked.plugin.optimized.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginLocked.plugin.out pluginLocked.plugin.checked.out.actual)))

(rule
 (deps pluginLocked.plugin.library pluginLocked.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    pluginLocked.plugin.unchecked.out.actual
    (run ./pluginLocked.host.exe pluginLocked.plugin.optimized.library pluginLocked.plugin.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginLocked.plugin.out pluginLocked.plugin.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/pluginSerialized))
 (targets pluginSerialized.plugin.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginSerialized.plugin.library --package fixtures/pluginSerialized/taken)))

(rule
 (deps (source_tree fixtures/pluginSerialized))
 (targets pluginSerialized.plugin.optimized.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginSerialized.plugin.optimized.library --optimize --package fixtures/pluginSerialized/taken)))

(rule
 (deps fixtures/pluginSerialized/host.c)
 (targets pluginSerialized.host.exe)
 (action
  (run %{exe:../gen/host_cc.exe} --loads-libraries -std=c11 -O1 -pthread -o pluginSerialized.host.exe fixtures/pluginSerialized/host.c)))

(rule
 (deps pluginSerialized.plugin.library pluginSerialized.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    pluginSerialized.plugin.checked.out.actual
    (run ./pluginSerialized.host.exe pluginSerialized.plugin.library pluginSerialized.plugin.optimized.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginSerialized.plugin.out pluginSerialized.plugin.checked.out.actual)))

(rule
 (deps pluginSerialized.plugin.library pluginSerialized.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    pluginSerialized.plugin.unchecked.out.actual
    (run ./pluginSerialized.host.exe pluginSerialized.plugin.optimized.library pluginSerialized.plugin.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginSerialized.plugin.out pluginSerialized.plugin.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/pluginSpans))
 (targets pluginSpans.plugin.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginSpans.plugin.library --package fixtures/pluginSpans/spans)))

(rule
 (deps (source_tree fixtures/pluginSpans))
 (targets pluginSpans.plugin.optimized.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginSpans.plugin.optimized.library --optimize --package fixtures/pluginSpans/spans)))

(rule
 (deps fixtures/pluginSpans/host.c)
 (targets pluginSpans.host.exe)
 (action
  (run %{exe:../gen/host_cc.exe} --loads-libraries -std=c11 -O1 -pthread -o pluginSpans.host.exe fixtures/pluginSpans/host.c)))

(rule
 (deps pluginSpans.plugin.library pluginSpans.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    pluginSpans.plugin.checked.out.actual
    (run ./pluginSpans.host.exe pluginSpans.plugin.library pluginSpans.plugin.optimized.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginSpans.plugin.out pluginSpans.plugin.checked.out.actual)))

(rule
 (deps pluginSpans.plugin.library pluginSpans.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    pluginSpans.plugin.unchecked.out.actual
    (run ./pluginSpans.host.exe pluginSpans.plugin.optimized.library pluginSpans.plugin.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginSpans.plugin.out pluginSpans.plugin.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/pluginStop))
 (targets pluginStop.plugin.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginStop.plugin.library --package fixtures/pluginStop/stop)))

(rule
 (deps (source_tree fixtures/pluginStop))
 (targets pluginStop.plugin.optimized.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginStop.plugin.optimized.library --optimize --package fixtures/pluginStop/stop)))

(rule
 (deps fixtures/pluginStop/host.c)
 (targets pluginStop.host.exe)
 (action
  (run %{exe:../gen/host_cc.exe} --loads-libraries -std=c11 -O1 -pthread -o pluginStop.host.exe fixtures/pluginStop/host.c)))

(rule
 (deps pluginStop.plugin.library pluginStop.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    pluginStop.plugin.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./pluginStop.host.exe pluginStop.plugin.library pluginStop.plugin.optimized.library))))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginStop.plugin.out pluginStop.plugin.checked.out.actual)))

(rule
 (deps pluginStop.plugin.library pluginStop.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    pluginStop.plugin.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./pluginStop.host.exe pluginStop.plugin.optimized.library pluginStop.plugin.library))))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginStop.plugin.out pluginStop.plugin.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/pluginWrapped))
 (targets pluginWrapped.plugin.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginWrapped.plugin.library --package fixtures/pluginWrapped/wrapped)))

(rule
 (deps (source_tree fixtures/pluginWrapped))
 (targets pluginWrapped.plugin.optimized.library)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --library pluginWrapped.plugin.optimized.library --optimize --package fixtures/pluginWrapped/wrapped)))

(rule
 (deps fixtures/pluginWrapped/host.c)
 (targets pluginWrapped.host.exe)
 (action
  (run %{exe:../gen/host_cc.exe} --loads-libraries -std=c11 -O1 -pthread -o pluginWrapped.host.exe fixtures/pluginWrapped/host.c)))

(rule
 (deps pluginWrapped.plugin.library pluginWrapped.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    pluginWrapped.plugin.checked.out.actual
    (run ./pluginWrapped.host.exe pluginWrapped.plugin.library pluginWrapped.plugin.optimized.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginWrapped.plugin.out pluginWrapped.plugin.checked.out.actual)))

(rule
 (deps pluginWrapped.plugin.library pluginWrapped.plugin.optimized.library)
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    pluginWrapped.plugin.unchecked.out.actual
    (run ./pluginWrapped.host.exe pluginWrapped.plugin.optimized.library pluginWrapped.plugin.library)))))

(rule
 (alias runtest)
 (action
  (diff golden/pluginWrapped.plugin.out pluginWrapped.plugin.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/reject/absolute))
 (action
  (with-stderr-to
   reject.absolute.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/absolute)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.absolute.err reject.absolute.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archiveDirective) fixtures/reject/archiveDirective/linked.a)
 (action
  (with-stderr-to
   reject.archiveDirective.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check "--target" "x86_64-unknown-linux-gnu" --package fixtures/reject/archiveDirective)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archiveDirective.err reject.archiveDirective.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archiveExport) fixtures/reject/archiveExport/exported.a)
 (action
  (with-stderr-to
   reject.archiveExport.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check "--target" "x86_64-unknown-linux-gnu" --package fixtures/reject/archiveExport)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archiveExport.err reject.archiveExport.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archiveHash))
 (action
  (with-stderr-to
   reject.archiveHash.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check "--target" "x86_64-unknown-linux-gnu" "--archives" "fixtures/reject/archiveHash/archives" --package fixtures/reject/archiveHash)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archiveHash.err reject.archiveHash.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archiveLabel) fixtures/reject/archiveLabel/labelled.a)
 (action
  (with-stderr-to
   reject.archiveLabel.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check "--target" "x86_64-unknown-linux-gnu" --package fixtures/reject/archiveLabel)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archiveLabel.err reject.archiveLabel.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archiveMissing))
 (action
  (with-stderr-to
   reject.archiveMissing.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check "--target" "x86_64-unknown-linux-gnu" --package fixtures/reject/archiveMissing)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archiveMissing.err reject.archiveMissing.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archiveTarget) fixtures/reject/archiveTarget/other.a)
 (action
  (with-stderr-to
   reject.archiveTarget.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check "--target" "x86_64-unknown-linux-gnu" --package fixtures/reject/archiveTarget)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archiveTarget.err reject.archiveTarget.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archiveUrl))
 (action
  (with-stderr-to
   reject.archiveUrl.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/archiveUrl)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archiveUrl.err reject.archiveUrl.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archivedConstant) fixtures/reject/archivedConstant/token.a)
 (action
  (with-stderr-to
   reject.archivedConstant.ll.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --ll --package fixtures/reject/archivedConstant)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archivedConstant.ll.err reject.archivedConstant.ll.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archivedConstructor) fixtures/reject/archivedConstructor/started.a)
 (action
  (with-stderr-to
   reject.archivedConstructor.ll.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --ll --package fixtures/reject/archivedConstructor)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archivedConstructor.ll.err reject.archivedConstructor.ll.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archivedExternalConstructor) fixtures/reject/archivedExternalConstructor/started.a)
 (action
  (with-stderr-to
   reject.archivedExternalConstructor.ll.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --ll --package fixtures/reject/archivedExternalConstructor)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archivedExternalConstructor.ll.err reject.archivedExternalConstructor.ll.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archivedFunction) fixtures/reject/archivedFunction/token.a)
 (action
  (with-stderr-to
   reject.archivedFunction.ll.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --ll --package fixtures/reject/archivedFunction)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archivedFunction.ll.err reject.archivedFunction.ll.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archivedHeaderConstructor) fixtures/reject/archivedHeaderConstructor/counted.a)
 (action
  (with-stderr-to
   reject.archivedHeaderConstructor.ll.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --ll --package fixtures/reject/archivedHeaderConstructor)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archivedHeaderConstructor.ll.err reject.archivedHeaderConstructor.ll.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archivedLibraryConstructor) fixtures/reject/archivedLibraryConstructor/unbuffered.a)
 (action
  (with-stderr-to
   reject.archivedLibraryConstructor.ll.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --ll --package fixtures/reject/archivedLibraryConstructor)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archivedLibraryConstructor.ll.err reject.archivedLibraryConstructor.ll.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archivedSplitState) fixtures/reject/archivedSplitState/split.a)
 (action
  (with-stderr-to
   reject.archivedSplitState.ll.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --ll --package fixtures/reject/archivedSplitState)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archivedSplitState.ll.err reject.archivedSplitState.ll.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archivedState) fixtures/reject/archivedState/counter.a)
 (action
  (with-stderr-to
   reject.archivedState.ll.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --ll --package fixtures/reject/archivedState)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archivedState.ll.err reject.archivedState.ll.err.actual)))

(rule
 (deps (source_tree fixtures/reject/archivedStrippedState) fixtures/reject/archivedStrippedState/stripped.a)
 (action
  (with-stderr-to
   reject.archivedStrippedState.ll.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --ll "--target" "x86_64-unknown-linux-gnu" --package fixtures/reject/archivedStrippedState)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.archivedStrippedState.ll.err reject.archivedStrippedState.ll.err.actual)))

(rule
 (deps (source_tree fixtures/reject/assembledConstant))
 (action
  (with-stderr-to
   reject.assembledConstant.ll.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --ll "--target" "x86_64-unknown-linux-gnu" --package fixtures/reject/assembledConstant)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.assembledConstant.ll.err reject.assembledConstant.ll.err.actual)))

(rule
 (deps (source_tree fixtures/reject/assembledFunction))
 (action
  (with-stderr-to
   reject.assembledFunction.ll.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --ll "--target" "x86_64-unknown-linux-gnu" --package fixtures/reject/assembledFunction)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.assembledFunction.ll.err reject.assembledFunction.ll.err.actual)))

(rule
 (deps (source_tree fixtures/reject/assembledState))
 (action
  (with-stderr-to
   reject.assembledState.ll.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --ll "--target" "x86_64-unknown-linux-gnu" --package fixtures/reject/assembledState)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.assembledState.ll.err reject.assembledState.ll.err.actual)))

(rule
 (deps (source_tree fixtures/reject/badHeader))
 (action
  (with-stderr-to
   reject.badHeader.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/badHeader)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.badHeader.err reject.badHeader.err.actual)))

(rule
 (deps (source_tree fixtures/reject/badSetting))
 (action
  (with-stderr-to
   reject.badSetting.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/badSetting)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.badSetting.err reject.badSetting.err.actual)))

(rule
 (deps (source_tree fixtures/reject/cError))
 (action
  (with-stderr-to
   reject.cError.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/cError)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.cError.err reject.cError.err.actual)))

(rule
 (deps (source_tree fixtures/reject/cStrings))
 (action
  (with-stderr-to
   reject.cStrings.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/cStrings)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.cStrings.err reject.cStrings.err.actual)))

(rule
 (deps (source_tree fixtures/reject/callbacks))
 (action
  (with-stderr-to
   reject.callbacks.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/callbacks)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.callbacks.err reject.callbacks.err.actual)))

(rule
 (deps (source_tree fixtures/reject/capabilityConflict))
 (action
  (with-stderr-to
   reject.capabilityConflict.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/capabilityConflict)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.capabilityConflict.err reject.capabilityConflict.err.actual)))

(rule
 (deps (source_tree fixtures/reject/comptimeWrites))
 (action
  (with-stderr-to
   reject.comptimeWrites.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --build reject.comptimeWrites.exe --package fixtures/reject/comptimeWrites)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.comptimeWrites.err reject.comptimeWrites.err.actual)))

(rule
 (deps (source_tree fixtures/reject/contextMaker))
 (action
  (with-stderr-to
   reject.contextMaker.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/contextMaker)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.contextMaker.err reject.contextMaker.err.actual)))

(rule
 (deps (source_tree fixtures/reject/contexts))
 (action
  (with-stderr-to
   reject.contexts.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/contexts)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.contexts.err reject.contexts.err.actual)))

(rule
 (deps (source_tree fixtures/reject/earlierName))
 (action
  (with-stderr-to
   reject.earlierName.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/earlierName)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.earlierName.err reject.earlierName.err.actual)))

(rule
 (deps (source_tree fixtures/reject/escapes))
 (action
  (with-stderr-to
   reject.escapes.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/escapes)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.escapes.err reject.escapes.err.actual)))

(rule
 (deps (source_tree fixtures/reject/exportedNames))
 (action
  (with-stderr-to
   reject.exportedNames.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --library reject.exportedNames.library --package fixtures/reject/exportedNames/amp --package fixtures/reject/exportedNames/clip)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.exportedNames.err reject.exportedNames.err.actual)))

(rule
 (deps (source_tree fixtures/reject/fixedMacro))
 (action
  (with-stderr-to
   reject.fixedMacro.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/fixedMacro)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.fixedMacro.err reject.fixedMacro.err.actual)))

(rule
 (deps (source_tree fixtures/reject/genericContexts))
 (action
  (with-stderr-to
   reject.genericContexts.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/genericContexts/app --package fixtures/reject/genericContexts/cell)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.genericContexts.err reject.genericContexts.err.actual)))

(rule
 (deps (source_tree fixtures/reject/glueDirective))
 (action
  (with-stderr-to
   reject.glueDirective.ll.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --ll "--target" "x86_64-pc-windows-msvc" --package fixtures/reject/glueDirective)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.glueDirective.ll.err reject.glueDirective.ll.err.actual)))

(rule
 (deps (source_tree fixtures/reject/handleC))
 (action
  (with-stderr-to
   reject.handleC.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/handleC)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.handleC.err reject.handleC.err.actual)))

(rule
 (deps (source_tree fixtures/reject/handleForms))
 (action
  (with-stderr-to
   reject.handleForms.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/handleForms)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.handleForms.err reject.handleForms.err.actual)))

(rule
 (deps (source_tree fixtures/reject/headerAssembly))
 (action
  (with-stderr-to
   reject.headerAssembly.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --build reject.headerAssembly.exe --package fixtures/reject/headerAssembly)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.headerAssembly.err reject.headerAssembly.err.actual)))

(rule
 (deps (source_tree fixtures/reject/headerError))
 (action
  (with-stderr-to
   reject.headerError.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/headerError)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.headerError.err reject.headerError.err.actual)))

(rule
 (deps (source_tree fixtures/reject/interface))
 (action
  (with-stderr-to
   reject.interface.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/interface)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.interface.err reject.interface.err.actual)))

(rule
 (deps (source_tree fixtures/reject/linkerSet))
 (action
  (with-stderr-to
   reject.linkerSet.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check "--target" "x86_64-unknown-linux-gnu" --package fixtures/reject/linkerSet)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.linkerSet.err reject.linkerSet.err.actual)))

(rule
 (deps (source_tree fixtures/reject/noMatch))
 (action
  (with-stderr-to
   reject.noMatch.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/noMatch)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.noMatch.err reject.noMatch.err.actual)))

(rule
 (deps (source_tree fixtures/reject/notCoda))
 (action
  (with-stderr-to
   reject.notCoda.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/notCoda)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.notCoda.err reject.notCoda.err.actual)))

(rule
 (deps (source_tree fixtures/reject/objectLinkerSet) fixtures/reject/objectLinkerSet/hooks.a)
 (action
  (with-stderr-to
   reject.objectLinkerSet.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check "--target" "x86_64-unknown-linux-gnu" --package fixtures/reject/objectLinkerSet)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.objectLinkerSet.err reject.objectLinkerSet.err.actual)))

(rule
 (deps (source_tree fixtures/reject/overwrite))
 (action
  (with-stderr-to
   reject.overwrite.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/overwrite/app --package fixtures/reject/overwrite/fs)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.overwrite.err reject.overwrite.err.actual)))

(rule
 (deps (source_tree fixtures/reject/positions))
 (action
  (with-stderr-to
   reject.positions.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/positions/app --package fixtures/reject/positions/io)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.positions.err reject.positions.err.actual)))

(rule
 (deps (source_tree fixtures/reject/sharedState))
 (action
  (with-stderr-to
   reject.sharedState.ll.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --ll --package fixtures/reject/sharedState)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.sharedState.ll.err reject.sharedState.ll.err.actual)))

(rule
 (deps (source_tree fixtures/reject/sourceExport))
 (action
  (with-stderr-to
   reject.sourceExport.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check "--target" "x86_64-pc-windows-msvc" --package fixtures/reject/sourceExport)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.sourceExport.err reject.sourceExport.err.actual)))

(rule
 (deps (source_tree fixtures/reject/structSpans))
 (action
  (with-stderr-to
   reject.structSpans.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/structSpans)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.structSpans.err reject.structSpans.err.actual)))

(rule
 (deps (source_tree fixtures/reject/systemMissing))
 (action
  (with-stderr-to
   reject.systemMissing.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --build reject.systemMissing.exe --package fixtures/reject/systemMissing)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.systemMissing.err reject.systemMissing.err.actual)))

(rule
 (deps (source_tree fixtures/reject/undefinedC))
 (action
  (with-stderr-to
   reject.undefinedC.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --build reject.undefinedC.exe --package fixtures/reject/undefinedC)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.undefinedC.err reject.undefinedC.err.actual)))

(rule
 (deps (source_tree fixtures/reject/variables))
 (action
  (with-stderr-to
   reject.variables.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/variables/app --package fixtures/reject/variables/lib)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.variables.err reject.variables.err.actual)))

(rule
 (deps (source_tree fixtures/reject/verbForms))
 (action
  (with-stderr-to
   reject.verbForms.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/verbForms)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.verbForms.err reject.verbForms.err.actual)))

(rule
 (deps (source_tree fixtures/reject/views))
 (action
  (with-stderr-to
   reject.views.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/views)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.views.err reject.views.err.actual)))

(rule
 (deps (source_tree fixtures/reject/windowsInt))
 (action
  (with-stderr-to
   reject.windowsInt.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check "--target" "x86_64-windows-gnu" --package fixtures/reject/windowsInt)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.windowsInt.err reject.windowsInt.err.actual)))

(rule
 (deps (source_tree fixtures/reject/wrongTable))
 (action
  (with-stderr-to
   reject.wrongTable.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/reject/wrongTable)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.wrongTable.err reject.wrongTable.err.actual)))

(rule
 (deps (source_tree fixtures/retained))
 (action
  (with-stdout-to
   retained.released.calls.actual
   (run sh %{dep:released} --calls %{exe:../../bin/zanec/zanec.exe} fixtures/retained))))

(rule
 (alias runtest)
 (action
  (diff golden/retained.released.calls retained.released.calls.actual)))

(rule
 (deps (source_tree fixtures/retained))
 (action
  (with-stdout-to
   retained.released.out.actual
   (run sh %{dep:released} %{exe:../../bin/zanec/zanec.exe} fixtures/retained))))

(rule
 (alias runtest)
 (action
  (diff golden/retained.released.out retained.released.out.actual)))

(rule
 (deps (source_tree fixtures/vendored))
 (action
  (with-outputs-to
   vendored.check.actual
   (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/vendored))))

(rule
 (alias runtest)
 (action
  (diff golden/vendored.check vendored.check.actual)))

(rule
 (deps (source_tree fixtures/warnings))
 (action
  (with-outputs-to
   warnings.check.actual
   (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/warnings))))

(rule
 (alias runtest)
 (action
  (diff golden/warnings.check warnings.check.actual)))

