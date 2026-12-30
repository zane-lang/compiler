; Written by tests/gen/gen_rules.ml. Promote a change with `dune promote`.

(rule
 (deps (source_tree fixtures/arguments))
 (action
  (with-stdout-to
   arguments.optimized.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --optimize --package fixtures/arguments))))

(rule
 (alias runtest)
 (action
  (diff golden/arguments.optimized.cgt arguments.optimized.cgt.actual)))

(rule
 (deps (source_tree fixtures/arguments))
 (targets arguments.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build arguments.exe --package fixtures/arguments)))

(rule
 (deps (source_tree fixtures/arguments))
 (targets arguments.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build arguments.optimized.exe --optimize --package fixtures/arguments)))

(rule
 (deps (source_tree fixtures/arguments))
 (targets arguments.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build arguments.tiered.exe --tiered --package fixtures/arguments)))

(rule
 (deps (source_tree fixtures/arguments))
 (targets arguments.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up arguments.tier1 --package fixtures/arguments)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    arguments.checked.out.actual
    (run ./arguments.exe "42" "-7" "3.25" "12x" "" "99999999999999999999" "9223372036854775807" "-9223372036854775808" "+5" " 5")))))

(rule
 (alias runtest)
 (action
  (diff golden/arguments.out arguments.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    arguments.unchecked.out.actual
    (run ./arguments.exe "42" "-7" "3.25" "12x" "" "99999999999999999999" "9223372036854775807" "-9223372036854775808" "+5" " 5")))))

(rule
 (alias runtest)
 (action
  (diff golden/arguments.out arguments.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    arguments.optimized.checked.out.actual
    (run ./arguments.optimized.exe "42" "-7" "3.25" "12x" "" "99999999999999999999" "9223372036854775807" "-9223372036854775808" "+5" " 5")))))

(rule
 (alias runtest)
 (action
  (diff golden/arguments.out arguments.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    arguments.optimized.unchecked.out.actual
    (run ./arguments.optimized.exe "42" "-7" "3.25" "12x" "" "99999999999999999999" "9223372036854775807" "-9223372036854775808" "+5" " 5")))))

(rule
 (alias runtest)
 (action
  (diff golden/arguments.out arguments.optimized.unchecked.out.actual)))

(rule
 (deps arguments.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./arguments.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    arguments.tiered.checked.out.actual
    (run ./arguments.tiered.exe "42" "-7" "3.25" "12x" "" "99999999999999999999" "9223372036854775807" "-9223372036854775808" "+5" " 5")))))))

(rule
 (alias runtest)
 (action
  (diff golden/arguments.out arguments.tiered.checked.out.actual)))

(rule
 (deps arguments.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./arguments.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    arguments.tiered.unchecked.out.actual
    (run ./arguments.tiered.exe "42" "-7" "3.25" "12x" "" "99999999999999999999" "9223372036854775807" "-9223372036854775808" "+5" " 5")))))))

(rule
 (alias runtest)
 (action
  (diff golden/arguments.out arguments.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/arrayMaps))
 (targets arrayMaps.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build arrayMaps.exe --package fixtures/arrayMaps)))

(rule
 (deps (source_tree fixtures/arrayMaps))
 (targets arrayMaps.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build arrayMaps.optimized.exe --optimize --package fixtures/arrayMaps)))

(rule
 (deps (source_tree fixtures/arrayMaps))
 (targets arrayMaps.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build arrayMaps.tiered.exe --tiered --package fixtures/arrayMaps)))

(rule
 (deps (source_tree fixtures/arrayMaps))
 (targets arrayMaps.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up arrayMaps.tier1 --package fixtures/arrayMaps)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    arrayMaps.checked.out.actual
    (run ./arrayMaps.exe "a" "b")))))

(rule
 (alias runtest)
 (action
  (diff golden/arrayMaps.out arrayMaps.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    arrayMaps.unchecked.out.actual
    (run ./arrayMaps.exe "a" "b")))))

(rule
 (alias runtest)
 (action
  (diff golden/arrayMaps.out arrayMaps.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    arrayMaps.optimized.checked.out.actual
    (run ./arrayMaps.optimized.exe "a" "b")))))

(rule
 (alias runtest)
 (action
  (diff golden/arrayMaps.out arrayMaps.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    arrayMaps.optimized.unchecked.out.actual
    (run ./arrayMaps.optimized.exe "a" "b")))))

(rule
 (alias runtest)
 (action
  (diff golden/arrayMaps.out arrayMaps.optimized.unchecked.out.actual)))

(rule
 (deps arrayMaps.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./arrayMaps.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    arrayMaps.tiered.checked.out.actual
    (run ./arrayMaps.tiered.exe "a" "b")))))))

(rule
 (alias runtest)
 (action
  (diff golden/arrayMaps.out arrayMaps.tiered.checked.out.actual)))

(rule
 (deps arrayMaps.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./arrayMaps.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    arrayMaps.tiered.unchecked.out.actual
    (run ./arrayMaps.tiered.exe "a" "b")))))))

(rule
 (alias runtest)
 (action
  (diff golden/arrayMaps.out arrayMaps.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/arrayrefs))
 (action
  (with-stdout-to
   arrayrefs.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/arrayrefs))))

(rule
 (alias runtest)
 (action
  (diff golden/arrayrefs.cgt arrayrefs.cgt.actual)))

(rule
 (deps (source_tree fixtures/arrayrefs))
 (targets arrayrefs.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build arrayrefs.exe --package fixtures/arrayrefs)))

(rule
 (deps (source_tree fixtures/arrayrefs))
 (targets arrayrefs.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build arrayrefs.optimized.exe --optimize --package fixtures/arrayrefs)))

(rule
 (deps (source_tree fixtures/arrayrefs))
 (targets arrayrefs.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build arrayrefs.tiered.exe --tiered --package fixtures/arrayrefs)))

(rule
 (deps (source_tree fixtures/arrayrefs))
 (targets arrayrefs.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up arrayrefs.tier1 --package fixtures/arrayrefs)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    arrayrefs.checked.out.actual
    (run ./arrayrefs.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/arrayrefs.out arrayrefs.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    arrayrefs.unchecked.out.actual
    (run ./arrayrefs.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/arrayrefs.out arrayrefs.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    arrayrefs.optimized.checked.out.actual
    (run ./arrayrefs.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/arrayrefs.out arrayrefs.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    arrayrefs.optimized.unchecked.out.actual
    (run ./arrayrefs.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/arrayrefs.out arrayrefs.optimized.unchecked.out.actual)))

(rule
 (deps arrayrefs.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./arrayrefs.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    arrayrefs.tiered.checked.out.actual
    (run ./arrayrefs.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/arrayrefs.out arrayrefs.tiered.checked.out.actual)))

(rule
 (deps arrayrefs.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./arrayrefs.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    arrayrefs.tiered.unchecked.out.actual
    (run ./arrayrefs.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/arrayrefs.out arrayrefs.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/arrays))
 (action
  (with-stdout-to
   arrays.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/arrays))))

(rule
 (alias runtest)
 (action
  (diff golden/arrays.cgt arrays.cgt.actual)))

(rule
 (deps (source_tree fixtures/arrays))
 (targets arrays.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build arrays.exe --package fixtures/arrays)))

(rule
 (deps (source_tree fixtures/arrays))
 (targets arrays.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build arrays.optimized.exe --optimize --package fixtures/arrays)))

(rule
 (deps (source_tree fixtures/arrays))
 (targets arrays.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build arrays.tiered.exe --tiered --package fixtures/arrays)))

(rule
 (deps (source_tree fixtures/arrays))
 (targets arrays.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up arrays.tier1 --package fixtures/arrays)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    arrays.checked.out.actual
    (run ./arrays.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/arrays.out arrays.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    arrays.unchecked.out.actual
    (run ./arrays.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/arrays.out arrays.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    arrays.optimized.checked.out.actual
    (run ./arrays.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/arrays.out arrays.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    arrays.optimized.unchecked.out.actual
    (run ./arrays.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/arrays.out arrays.optimized.unchecked.out.actual)))

(rule
 (deps arrays.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./arrays.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    arrays.tiered.checked.out.actual
    (run ./arrays.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/arrays.out arrays.tiered.checked.out.actual)))

(rule
 (deps arrays.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./arrays.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    arrays.tiered.unchecked.out.actual
    (run ./arrays.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/arrays.out arrays.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/associatedAliases))
 (targets associatedAliases.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build associatedAliases.exe --package fixtures/associatedAliases)))

(rule
 (deps (source_tree fixtures/associatedAliases))
 (targets associatedAliases.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build associatedAliases.optimized.exe --optimize --package fixtures/associatedAliases)))

(rule
 (deps (source_tree fixtures/associatedAliases))
 (targets associatedAliases.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build associatedAliases.tiered.exe --tiered --package fixtures/associatedAliases)))

(rule
 (deps (source_tree fixtures/associatedAliases))
 (targets associatedAliases.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up associatedAliases.tier1 --package fixtures/associatedAliases)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    associatedAliases.checked.out.actual
    (run ./associatedAliases.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedAliases.out associatedAliases.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    associatedAliases.unchecked.out.actual
    (run ./associatedAliases.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedAliases.out associatedAliases.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    associatedAliases.optimized.checked.out.actual
    (run ./associatedAliases.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedAliases.out associatedAliases.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    associatedAliases.optimized.unchecked.out.actual
    (run ./associatedAliases.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedAliases.out associatedAliases.optimized.unchecked.out.actual)))

(rule
 (deps associatedAliases.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./associatedAliases.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    associatedAliases.tiered.checked.out.actual
    (run ./associatedAliases.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedAliases.out associatedAliases.tiered.checked.out.actual)))

(rule
 (deps associatedAliases.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./associatedAliases.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    associatedAliases.tiered.unchecked.out.actual
    (run ./associatedAliases.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedAliases.out associatedAliases.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/associatedConstants))
 (targets associatedConstants.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build associatedConstants.exe --package fixtures/associatedConstants)))

(rule
 (deps (source_tree fixtures/associatedConstants))
 (targets associatedConstants.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build associatedConstants.optimized.exe --optimize --package fixtures/associatedConstants)))

(rule
 (deps (source_tree fixtures/associatedConstants))
 (targets associatedConstants.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build associatedConstants.tiered.exe --tiered --package fixtures/associatedConstants)))

(rule
 (deps (source_tree fixtures/associatedConstants))
 (targets associatedConstants.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up associatedConstants.tier1 --package fixtures/associatedConstants)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    associatedConstants.checked.out.actual
    (run ./associatedConstants.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedConstants.out associatedConstants.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    associatedConstants.unchecked.out.actual
    (run ./associatedConstants.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedConstants.out associatedConstants.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    associatedConstants.optimized.checked.out.actual
    (run ./associatedConstants.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedConstants.out associatedConstants.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    associatedConstants.optimized.unchecked.out.actual
    (run ./associatedConstants.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedConstants.out associatedConstants.optimized.unchecked.out.actual)))

(rule
 (deps associatedConstants.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./associatedConstants.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    associatedConstants.tiered.checked.out.actual
    (run ./associatedConstants.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedConstants.out associatedConstants.tiered.checked.out.actual)))

(rule
 (deps associatedConstants.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./associatedConstants.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    associatedConstants.tiered.unchecked.out.actual
    (run ./associatedConstants.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedConstants.out associatedConstants.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/associatedFunctions))
 (targets associatedFunctions.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build associatedFunctions.exe --package fixtures/associatedFunctions)))

(rule
 (deps (source_tree fixtures/associatedFunctions))
 (targets associatedFunctions.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build associatedFunctions.optimized.exe --optimize --package fixtures/associatedFunctions)))

(rule
 (deps (source_tree fixtures/associatedFunctions))
 (targets associatedFunctions.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build associatedFunctions.tiered.exe --tiered --package fixtures/associatedFunctions)))

(rule
 (deps (source_tree fixtures/associatedFunctions))
 (targets associatedFunctions.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up associatedFunctions.tier1 --package fixtures/associatedFunctions)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    associatedFunctions.checked.out.actual
    (run ./associatedFunctions.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedFunctions.out associatedFunctions.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    associatedFunctions.unchecked.out.actual
    (run ./associatedFunctions.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedFunctions.out associatedFunctions.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    associatedFunctions.optimized.checked.out.actual
    (run ./associatedFunctions.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedFunctions.out associatedFunctions.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    associatedFunctions.optimized.unchecked.out.actual
    (run ./associatedFunctions.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedFunctions.out associatedFunctions.optimized.unchecked.out.actual)))

(rule
 (deps associatedFunctions.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./associatedFunctions.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    associatedFunctions.tiered.checked.out.actual
    (run ./associatedFunctions.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedFunctions.out associatedFunctions.tiered.checked.out.actual)))

(rule
 (deps associatedFunctions.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./associatedFunctions.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    associatedFunctions.tiered.unchecked.out.actual
    (run ./associatedFunctions.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/associatedFunctions.out associatedFunctions.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/bigCalls))
 (targets bigCalls.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build bigCalls.exe --package fixtures/bigCalls)))

(rule
 (deps (source_tree fixtures/bigCalls))
 (targets bigCalls.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build bigCalls.optimized.exe --optimize --package fixtures/bigCalls)))

(rule
 (deps (source_tree fixtures/bigCalls))
 (targets bigCalls.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build bigCalls.tiered.exe --tiered --package fixtures/bigCalls)))

(rule
 (deps (source_tree fixtures/bigCalls))
 (targets bigCalls.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up bigCalls.tier1 --package fixtures/bigCalls)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    bigCalls.checked.out.actual
    (run ./bigCalls.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/bigCalls.out bigCalls.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    bigCalls.unchecked.out.actual
    (run ./bigCalls.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/bigCalls.out bigCalls.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    bigCalls.optimized.checked.out.actual
    (run ./bigCalls.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/bigCalls.out bigCalls.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    bigCalls.optimized.unchecked.out.actual
    (run ./bigCalls.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/bigCalls.out bigCalls.optimized.unchecked.out.actual)))

(rule
 (deps bigCalls.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./bigCalls.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    bigCalls.tiered.checked.out.actual
    (run ./bigCalls.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/bigCalls.out bigCalls.tiered.checked.out.actual)))

(rule
 (deps bigCalls.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./bigCalls.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    bigCalls.tiered.unchecked.out.actual
    (run ./bigCalls.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/bigCalls.out bigCalls.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/blockValues))
 (targets blockValues.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build blockValues.exe --package fixtures/blockValues)))

(rule
 (deps (source_tree fixtures/blockValues))
 (targets blockValues.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build blockValues.optimized.exe --optimize --package fixtures/blockValues)))

(rule
 (deps (source_tree fixtures/blockValues))
 (targets blockValues.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build blockValues.tiered.exe --tiered --package fixtures/blockValues)))

(rule
 (deps (source_tree fixtures/blockValues))
 (targets blockValues.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up blockValues.tier1 --package fixtures/blockValues)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    blockValues.checked.out.actual
    (run ./blockValues.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/blockValues.out blockValues.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    blockValues.unchecked.out.actual
    (run ./blockValues.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/blockValues.out blockValues.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    blockValues.optimized.checked.out.actual
    (run ./blockValues.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/blockValues.out blockValues.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    blockValues.optimized.unchecked.out.actual
    (run ./blockValues.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/blockValues.out blockValues.optimized.unchecked.out.actual)))

(rule
 (deps blockValues.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./blockValues.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    blockValues.tiered.checked.out.actual
    (run ./blockValues.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/blockValues.out blockValues.tiered.checked.out.actual)))

(rule
 (deps blockValues.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./blockValues.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    blockValues.tiered.unchecked.out.actual
    (run ./blockValues.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/blockValues.out blockValues.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/bounds))
 (targets bounds.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build bounds.exe --package fixtures/bounds)))

(rule
 (deps (source_tree fixtures/bounds))
 (targets bounds.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build bounds.optimized.exe --optimize --package fixtures/bounds)))

(rule
 (deps (source_tree fixtures/bounds))
 (targets bounds.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build bounds.tiered.exe --tiered --package fixtures/bounds)))

(rule
 (deps (source_tree fixtures/bounds))
 (targets bounds.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up bounds.tier1 --package fixtures/bounds)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    bounds.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./bounds.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/bounds.out bounds.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    bounds.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./bounds.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/bounds.out bounds.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    bounds.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./bounds.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/bounds.out bounds.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    bounds.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./bounds.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/bounds.out bounds.optimized.unchecked.out.actual)))

(rule
 (deps bounds.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./bounds.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    bounds.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./bounds.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/bounds.out bounds.tiered.checked.out.actual)))

(rule
 (deps bounds.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./bounds.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    bounds.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./bounds.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/bounds.out bounds.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/boundsNegative))
 (targets boundsNegative.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build boundsNegative.exe --package fixtures/boundsNegative)))

(rule
 (deps (source_tree fixtures/boundsNegative))
 (targets boundsNegative.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build boundsNegative.optimized.exe --optimize --package fixtures/boundsNegative)))

(rule
 (deps (source_tree fixtures/boundsNegative))
 (targets boundsNegative.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build boundsNegative.tiered.exe --tiered --package fixtures/boundsNegative)))

(rule
 (deps (source_tree fixtures/boundsNegative))
 (targets boundsNegative.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up boundsNegative.tier1 --package fixtures/boundsNegative)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    boundsNegative.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./boundsNegative.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/boundsNegative.out boundsNegative.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    boundsNegative.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./boundsNegative.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/boundsNegative.out boundsNegative.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    boundsNegative.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./boundsNegative.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/boundsNegative.out boundsNegative.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    boundsNegative.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./boundsNegative.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/boundsNegative.out boundsNegative.optimized.unchecked.out.actual)))

(rule
 (deps boundsNegative.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./boundsNegative.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    boundsNegative.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./boundsNegative.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/boundsNegative.out boundsNegative.tiered.checked.out.actual)))

(rule
 (deps boundsNegative.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./boundsNegative.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    boundsNegative.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./boundsNegative.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/boundsNegative.out boundsNegative.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/boxes))
 (action
  (with-stdout-to
   boxes.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/boxes))))

(rule
 (alias runtest)
 (action
  (diff golden/boxes.cgt boxes.cgt.actual)))

(rule
 (deps (source_tree fixtures/boxes))
 (targets boxes.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build boxes.exe --package fixtures/boxes)))

(rule
 (deps (source_tree fixtures/boxes))
 (targets boxes.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build boxes.optimized.exe --optimize --package fixtures/boxes)))

(rule
 (deps (source_tree fixtures/boxes))
 (targets boxes.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build boxes.tiered.exe --tiered --package fixtures/boxes)))

(rule
 (deps (source_tree fixtures/boxes))
 (targets boxes.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up boxes.tier1 --package fixtures/boxes)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    boxes.checked.out.actual
    (run ./boxes.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/boxes.out boxes.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    boxes.unchecked.out.actual
    (run ./boxes.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/boxes.out boxes.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    boxes.optimized.checked.out.actual
    (run ./boxes.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/boxes.out boxes.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    boxes.optimized.unchecked.out.actual
    (run ./boxes.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/boxes.out boxes.optimized.unchecked.out.actual)))

(rule
 (deps boxes.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./boxes.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    boxes.tiered.checked.out.actual
    (run ./boxes.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/boxes.out boxes.tiered.checked.out.actual)))

(rule
 (deps boxes.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./boxes.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    boxes.tiered.unchecked.out.actual
    (run ./boxes.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/boxes.out boxes.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/bracePostfix))
 (targets bracePostfix.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build bracePostfix.exe --package fixtures/bracePostfix)))

(rule
 (deps (source_tree fixtures/bracePostfix))
 (targets bracePostfix.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build bracePostfix.optimized.exe --optimize --package fixtures/bracePostfix)))

(rule
 (deps (source_tree fixtures/bracePostfix))
 (targets bracePostfix.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build bracePostfix.tiered.exe --tiered --package fixtures/bracePostfix)))

(rule
 (deps (source_tree fixtures/bracePostfix))
 (targets bracePostfix.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up bracePostfix.tier1 --package fixtures/bracePostfix)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    bracePostfix.checked.out.actual
    (run ./bracePostfix.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/bracePostfix.out bracePostfix.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    bracePostfix.unchecked.out.actual
    (run ./bracePostfix.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/bracePostfix.out bracePostfix.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    bracePostfix.optimized.checked.out.actual
    (run ./bracePostfix.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/bracePostfix.out bracePostfix.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    bracePostfix.optimized.unchecked.out.actual
    (run ./bracePostfix.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/bracePostfix.out bracePostfix.optimized.unchecked.out.actual)))

(rule
 (deps bracePostfix.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./bracePostfix.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    bracePostfix.tiered.checked.out.actual
    (run ./bracePostfix.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/bracePostfix.out bracePostfix.tiered.checked.out.actual)))

(rule
 (deps bracePostfix.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./bracePostfix.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    bracePostfix.tiered.unchecked.out.actual
    (run ./bracePostfix.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/bracePostfix.out bracePostfix.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/byteMemo))
 (targets byteMemo.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build byteMemo.exe --package fixtures/byteMemo)))

(rule
 (deps (source_tree fixtures/byteMemo))
 (targets byteMemo.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build byteMemo.optimized.exe --optimize --package fixtures/byteMemo)))

(rule
 (deps (source_tree fixtures/byteMemo))
 (targets byteMemo.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build byteMemo.tiered.exe --tiered --package fixtures/byteMemo)))

(rule
 (deps (source_tree fixtures/byteMemo))
 (targets byteMemo.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up byteMemo.tier1 --package fixtures/byteMemo)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    byteMemo.checked.out.actual
    (run ./byteMemo.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/byteMemo.out byteMemo.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    byteMemo.unchecked.out.actual
    (run ./byteMemo.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/byteMemo.out byteMemo.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    byteMemo.optimized.checked.out.actual
    (run ./byteMemo.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/byteMemo.out byteMemo.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    byteMemo.optimized.unchecked.out.actual
    (run ./byteMemo.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/byteMemo.out byteMemo.optimized.unchecked.out.actual)))

(rule
 (deps byteMemo.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./byteMemo.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    byteMemo.tiered.checked.out.actual
    (run ./byteMemo.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/byteMemo.out byteMemo.tiered.checked.out.actual)))

(rule
 (deps byteMemo.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./byteMemo.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    byteMemo.tiered.unchecked.out.actual
    (run ./byteMemo.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/byteMemo.out byteMemo.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/byteSets))
 (targets byteSets.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build byteSets.exe --package fixtures/byteSets)))

(rule
 (deps (source_tree fixtures/byteSets))
 (targets byteSets.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build byteSets.optimized.exe --optimize --package fixtures/byteSets)))

(rule
 (deps (source_tree fixtures/byteSets))
 (targets byteSets.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build byteSets.tiered.exe --tiered --package fixtures/byteSets)))

(rule
 (deps (source_tree fixtures/byteSets))
 (targets byteSets.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up byteSets.tier1 --package fixtures/byteSets)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    byteSets.checked.out.actual
    (run ./byteSets.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/byteSets.out byteSets.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    byteSets.unchecked.out.actual
    (run ./byteSets.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/byteSets.out byteSets.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    byteSets.optimized.checked.out.actual
    (run ./byteSets.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/byteSets.out byteSets.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    byteSets.optimized.unchecked.out.actual
    (run ./byteSets.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/byteSets.out byteSets.optimized.unchecked.out.actual)))

(rule
 (deps byteSets.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./byteSets.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    byteSets.tiered.checked.out.actual
    (run ./byteSets.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/byteSets.out byteSets.tiered.checked.out.actual)))

(rule
 (deps byteSets.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./byteSets.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    byteSets.tiered.unchecked.out.actual
    (run ./byteSets.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/byteSets.out byteSets.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/capabilityBorrows))
 (action
  (with-stdout-to
   capabilityBorrows.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/capabilityBorrows))))

(rule
 (alias runtest)
 (action
  (diff golden/capabilityBorrows.cgt capabilityBorrows.cgt.actual)))

(rule
 (deps (source_tree fixtures/capabilityBorrows))
 (targets capabilityBorrows.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build capabilityBorrows.exe --package fixtures/capabilityBorrows)))

(rule
 (deps (source_tree fixtures/capabilityBorrows))
 (targets capabilityBorrows.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build capabilityBorrows.optimized.exe --optimize --package fixtures/capabilityBorrows)))

(rule
 (deps (source_tree fixtures/capabilityBorrows))
 (targets capabilityBorrows.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build capabilityBorrows.tiered.exe --tiered --package fixtures/capabilityBorrows)))

(rule
 (deps (source_tree fixtures/capabilityBorrows))
 (targets capabilityBorrows.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up capabilityBorrows.tier1 --package fixtures/capabilityBorrows)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    capabilityBorrows.checked.out.actual
    (run ./capabilityBorrows.exe "one" "two" "three")))))

(rule
 (alias runtest)
 (action
  (diff golden/capabilityBorrows.out capabilityBorrows.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    capabilityBorrows.unchecked.out.actual
    (run ./capabilityBorrows.exe "one" "two" "three")))))

(rule
 (alias runtest)
 (action
  (diff golden/capabilityBorrows.out capabilityBorrows.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    capabilityBorrows.optimized.checked.out.actual
    (run ./capabilityBorrows.optimized.exe "one" "two" "three")))))

(rule
 (alias runtest)
 (action
  (diff golden/capabilityBorrows.out capabilityBorrows.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    capabilityBorrows.optimized.unchecked.out.actual
    (run ./capabilityBorrows.optimized.exe "one" "two" "three")))))

(rule
 (alias runtest)
 (action
  (diff golden/capabilityBorrows.out capabilityBorrows.optimized.unchecked.out.actual)))

(rule
 (deps capabilityBorrows.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./capabilityBorrows.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    capabilityBorrows.tiered.checked.out.actual
    (run ./capabilityBorrows.tiered.exe "one" "two" "three")))))))

(rule
 (alias runtest)
 (action
  (diff golden/capabilityBorrows.out capabilityBorrows.tiered.checked.out.actual)))

(rule
 (deps capabilityBorrows.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./capabilityBorrows.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    capabilityBorrows.tiered.unchecked.out.actual
    (run ./capabilityBorrows.tiered.exe "one" "two" "three")))))))

(rule
 (alias runtest)
 (action
  (diff golden/capabilityBorrows.out capabilityBorrows.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/comptimeCalls))
 (action
  (with-stdout-to
   comptimeCalls.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt "--build-argument" "alpha" "--build-argument" "beta gamma" --package fixtures/comptimeCalls))))

(rule
 (alias runtest)
 (action
  (diff golden/comptimeCalls.cgt comptimeCalls.cgt.actual)))

(rule
 (deps (source_tree fixtures/comptimeCalls))
 (targets comptimeCalls.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build comptimeCalls.exe "--build-argument" "alpha" "--build-argument" "beta gamma" --package fixtures/comptimeCalls)))

(rule
 (deps (source_tree fixtures/comptimeCalls))
 (targets comptimeCalls.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build comptimeCalls.optimized.exe --optimize "--build-argument" "alpha" "--build-argument" "beta gamma" --package fixtures/comptimeCalls)))

(rule
 (deps (source_tree fixtures/comptimeCalls))
 (targets comptimeCalls.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build comptimeCalls.tiered.exe --tiered "--build-argument" "alpha" "--build-argument" "beta gamma" --package fixtures/comptimeCalls)))

(rule
 (deps (source_tree fixtures/comptimeCalls))
 (targets comptimeCalls.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up comptimeCalls.tier1 "--build-argument" "alpha" "--build-argument" "beta gamma" --package fixtures/comptimeCalls)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    comptimeCalls.checked.out.actual
    (run ./comptimeCalls.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/comptimeCalls.out comptimeCalls.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    comptimeCalls.unchecked.out.actual
    (run ./comptimeCalls.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/comptimeCalls.out comptimeCalls.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    comptimeCalls.optimized.checked.out.actual
    (run ./comptimeCalls.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/comptimeCalls.out comptimeCalls.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    comptimeCalls.optimized.unchecked.out.actual
    (run ./comptimeCalls.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/comptimeCalls.out comptimeCalls.optimized.unchecked.out.actual)))

(rule
 (deps comptimeCalls.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./comptimeCalls.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    comptimeCalls.tiered.checked.out.actual
    (run ./comptimeCalls.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/comptimeCalls.out comptimeCalls.tiered.checked.out.actual)))

(rule
 (deps comptimeCalls.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./comptimeCalls.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    comptimeCalls.tiered.unchecked.out.actual
    (run ./comptimeCalls.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/comptimeCalls.out comptimeCalls.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/conceptParams))
 (targets conceptParams.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build conceptParams.exe --package fixtures/conceptParams)))

(rule
 (deps (source_tree fixtures/conceptParams))
 (targets conceptParams.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build conceptParams.optimized.exe --optimize --package fixtures/conceptParams)))

(rule
 (deps (source_tree fixtures/conceptParams))
 (targets conceptParams.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build conceptParams.tiered.exe --tiered --package fixtures/conceptParams)))

(rule
 (deps (source_tree fixtures/conceptParams))
 (targets conceptParams.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up conceptParams.tier1 --package fixtures/conceptParams)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    conceptParams.checked.out.actual
    (run ./conceptParams.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/conceptParams.out conceptParams.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    conceptParams.unchecked.out.actual
    (run ./conceptParams.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/conceptParams.out conceptParams.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    conceptParams.optimized.checked.out.actual
    (run ./conceptParams.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/conceptParams.out conceptParams.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    conceptParams.optimized.unchecked.out.actual
    (run ./conceptParams.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/conceptParams.out conceptParams.optimized.unchecked.out.actual)))

(rule
 (deps conceptParams.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./conceptParams.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    conceptParams.tiered.checked.out.actual
    (run ./conceptParams.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/conceptParams.out conceptParams.tiered.checked.out.actual)))

(rule
 (deps conceptParams.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./conceptParams.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    conceptParams.tiered.unchecked.out.actual
    (run ./conceptParams.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/conceptParams.out conceptParams.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/constantCycle))
 (targets constantCycle.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build constantCycle.exe --package fixtures/constantCycle)))

(rule
 (deps (source_tree fixtures/constantCycle))
 (targets constantCycle.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build constantCycle.optimized.exe --optimize --package fixtures/constantCycle)))

(rule
 (deps (source_tree fixtures/constantCycle))
 (targets constantCycle.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build constantCycle.tiered.exe --tiered --package fixtures/constantCycle)))

(rule
 (deps (source_tree fixtures/constantCycle))
 (targets constantCycle.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up constantCycle.tier1 --package fixtures/constantCycle)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    constantCycle.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./constantCycle.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/constantCycle.out constantCycle.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    constantCycle.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./constantCycle.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/constantCycle.out constantCycle.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    constantCycle.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./constantCycle.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/constantCycle.out constantCycle.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    constantCycle.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./constantCycle.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/constantCycle.out constantCycle.optimized.unchecked.out.actual)))

(rule
 (deps constantCycle.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./constantCycle.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    constantCycle.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./constantCycle.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/constantCycle.out constantCycle.tiered.checked.out.actual)))

(rule
 (deps constantCycle.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./constantCycle.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    constantCycle.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./constantCycle.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/constantCycle.out constantCycle.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/constants))
 (action
  (with-stdout-to
   constants.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/constants))))

(rule
 (alias runtest)
 (action
  (diff golden/constants.cgt constants.cgt.actual)))

(rule
 (deps (source_tree fixtures/constants))
 (action
  (with-stdout-to
   constants.optimized.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --optimize --package fixtures/constants))))

(rule
 (alias runtest)
 (action
  (diff golden/constants.optimized.cgt constants.optimized.cgt.actual)))

(rule
 (deps (source_tree fixtures/constants))
 (targets constants.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build constants.exe --package fixtures/constants)))

(rule
 (deps (source_tree fixtures/constants))
 (targets constants.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build constants.optimized.exe --optimize --package fixtures/constants)))

(rule
 (deps (source_tree fixtures/constants))
 (targets constants.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build constants.tiered.exe --tiered --package fixtures/constants)))

(rule
 (deps (source_tree fixtures/constants))
 (targets constants.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up constants.tier1 --package fixtures/constants)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    constants.checked.out.actual
    (run ./constants.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/constants.out constants.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    constants.unchecked.out.actual
    (run ./constants.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/constants.out constants.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    constants.optimized.checked.out.actual
    (run ./constants.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/constants.out constants.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    constants.optimized.unchecked.out.actual
    (run ./constants.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/constants.out constants.optimized.unchecked.out.actual)))

(rule
 (deps constants.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./constants.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    constants.tiered.checked.out.actual
    (run ./constants.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/constants.out constants.tiered.checked.out.actual)))

(rule
 (deps constants.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./constants.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    constants.tiered.unchecked.out.actual
    (run ./constants.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/constants.out constants.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/counting))
 (action
  (with-stdout-to
   counting.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/counting))))

(rule
 (alias runtest)
 (action
  (diff golden/counting.cgt counting.cgt.actual)))

(rule
 (deps (source_tree fixtures/counting))
 (action
  (with-stdout-to
   counting.optimized.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --optimize --package fixtures/counting))))

(rule
 (alias runtest)
 (action
  (diff golden/counting.optimized.cgt counting.optimized.cgt.actual)))

(rule
 (deps (source_tree fixtures/counting))
 (targets counting.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build counting.exe --package fixtures/counting)))

(rule
 (deps (source_tree fixtures/counting))
 (targets counting.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build counting.optimized.exe --optimize --package fixtures/counting)))

(rule
 (deps (source_tree fixtures/counting))
 (targets counting.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build counting.tiered.exe --tiered --package fixtures/counting)))

(rule
 (deps (source_tree fixtures/counting))
 (targets counting.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up counting.tier1 --package fixtures/counting)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    counting.checked.out.actual
    (run ./counting.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/counting.out counting.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    counting.unchecked.out.actual
    (run ./counting.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/counting.out counting.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    counting.optimized.checked.out.actual
    (run ./counting.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/counting.out counting.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    counting.optimized.unchecked.out.actual
    (run ./counting.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/counting.out counting.optimized.unchecked.out.actual)))

(rule
 (deps counting.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./counting.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    counting.tiered.checked.out.actual
    (run ./counting.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/counting.out counting.tiered.checked.out.actual)))

(rule
 (deps counting.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./counting.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    counting.tiered.unchecked.out.actual
    (run ./counting.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/counting.out counting.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/crossing))
 (targets crossing.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build crossing.exe --package fixtures/crossing)))

(rule
 (deps (source_tree fixtures/crossing))
 (targets crossing.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build crossing.optimized.exe --optimize --package fixtures/crossing)))

(rule
 (deps (source_tree fixtures/crossing))
 (targets crossing.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build crossing.tiered.exe --tiered --package fixtures/crossing)))

(rule
 (deps (source_tree fixtures/crossing))
 (targets crossing.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up crossing.tier1 --package fixtures/crossing)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    crossing.checked.out.actual
    (run ./crossing.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/crossing.out crossing.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    crossing.unchecked.out.actual
    (run ./crossing.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/crossing.out crossing.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    crossing.optimized.checked.out.actual
    (run ./crossing.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/crossing.out crossing.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    crossing.optimized.unchecked.out.actual
    (run ./crossing.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/crossing.out crossing.optimized.unchecked.out.actual)))

(rule
 (deps crossing.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./crossing.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    crossing.tiered.checked.out.actual
    (run ./crossing.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/crossing.out crossing.tiered.checked.out.actual)))

(rule
 (deps crossing.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./crossing.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    crossing.tiered.unchecked.out.actual
    (run ./crossing.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/crossing.out crossing.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/crossingPacked))
 (targets crossingPacked.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build crossingPacked.exe "--pack-aggregates" --package fixtures/crossingPacked)))

(rule
 (deps (source_tree fixtures/crossingPacked))
 (targets crossingPacked.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build crossingPacked.optimized.exe --optimize "--pack-aggregates" --package fixtures/crossingPacked)))

(rule
 (deps (source_tree fixtures/crossingPacked))
 (targets crossingPacked.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build crossingPacked.tiered.exe --tiered "--pack-aggregates" --package fixtures/crossingPacked)))

(rule
 (deps (source_tree fixtures/crossingPacked))
 (targets crossingPacked.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up crossingPacked.tier1 "--pack-aggregates" --package fixtures/crossingPacked)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    crossingPacked.checked.out.actual
    (run ./crossingPacked.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/crossingPacked.out crossingPacked.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    crossingPacked.unchecked.out.actual
    (run ./crossingPacked.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/crossingPacked.out crossingPacked.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    crossingPacked.optimized.checked.out.actual
    (run ./crossingPacked.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/crossingPacked.out crossingPacked.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    crossingPacked.optimized.unchecked.out.actual
    (run ./crossingPacked.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/crossingPacked.out crossingPacked.optimized.unchecked.out.actual)))

(rule
 (deps crossingPacked.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./crossingPacked.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    crossingPacked.tiered.checked.out.actual
    (run ./crossingPacked.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/crossingPacked.out crossingPacked.tiered.checked.out.actual)))

(rule
 (deps crossingPacked.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./crossingPacked.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    crossingPacked.tiered.unchecked.out.actual
    (run ./crossingPacked.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/crossingPacked.out crossingPacked.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/deepFrames))
 (targets deepFrames.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build deepFrames.exe "--fixed-region" "2097152" --package fixtures/deepFrames)))

(rule
 (deps (source_tree fixtures/deepFrames))
 (targets deepFrames.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build deepFrames.optimized.exe --optimize "--fixed-region" "2097152" --package fixtures/deepFrames)))

(rule
 (deps (source_tree fixtures/deepFrames))
 (targets deepFrames.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build deepFrames.tiered.exe --tiered "--fixed-region" "2097152" --package fixtures/deepFrames)))

(rule
 (deps (source_tree fixtures/deepFrames))
 (targets deepFrames.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up deepFrames.tier1 "--fixed-region" "2097152" --package fixtures/deepFrames)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    deepFrames.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./deepFrames.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/deepFrames.out deepFrames.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    deepFrames.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./deepFrames.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/deepFrames.out deepFrames.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    deepFrames.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./deepFrames.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/deepFrames.out deepFrames.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    deepFrames.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./deepFrames.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/deepFrames.out deepFrames.optimized.unchecked.out.actual)))

(rule
 (deps deepFrames.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./deepFrames.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    deepFrames.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./deepFrames.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/deepFrames.out deepFrames.tiered.checked.out.actual)))

(rule
 (deps deepFrames.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./deepFrames.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    deepFrames.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./deepFrames.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/deepFrames.out deepFrames.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/defaults))
 (action
  (with-stdout-to
   defaults.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/defaults))))

(rule
 (alias runtest)
 (action
  (diff golden/defaults.cgt defaults.cgt.actual)))

(rule
 (deps (source_tree fixtures/defaults))
 (targets defaults.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build defaults.exe --package fixtures/defaults)))

(rule
 (deps (source_tree fixtures/defaults))
 (targets defaults.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build defaults.optimized.exe --optimize --package fixtures/defaults)))

(rule
 (deps (source_tree fixtures/defaults))
 (targets defaults.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build defaults.tiered.exe --tiered --package fixtures/defaults)))

(rule
 (deps (source_tree fixtures/defaults))
 (targets defaults.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up defaults.tier1 --package fixtures/defaults)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    defaults.checked.out.actual
    (run ./defaults.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/defaults.out defaults.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    defaults.unchecked.out.actual
    (run ./defaults.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/defaults.out defaults.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    defaults.optimized.checked.out.actual
    (run ./defaults.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/defaults.out defaults.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    defaults.optimized.unchecked.out.actual
    (run ./defaults.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/defaults.out defaults.optimized.unchecked.out.actual)))

(rule
 (deps defaults.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./defaults.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    defaults.tiered.checked.out.actual
    (run ./defaults.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/defaults.out defaults.tiered.checked.out.actual)))

(rule
 (deps defaults.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./defaults.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    defaults.tiered.unchecked.out.actual
    (run ./defaults.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/defaults.out defaults.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/distinctTypes))
 (targets distinctTypes.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build distinctTypes.exe --package fixtures/distinctTypes)))

(rule
 (deps (source_tree fixtures/distinctTypes))
 (targets distinctTypes.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build distinctTypes.optimized.exe --optimize --package fixtures/distinctTypes)))

(rule
 (deps (source_tree fixtures/distinctTypes))
 (targets distinctTypes.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build distinctTypes.tiered.exe --tiered --package fixtures/distinctTypes)))

(rule
 (deps (source_tree fixtures/distinctTypes))
 (targets distinctTypes.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up distinctTypes.tier1 --package fixtures/distinctTypes)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    distinctTypes.checked.out.actual
    (run ./distinctTypes.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/distinctTypes.out distinctTypes.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    distinctTypes.unchecked.out.actual
    (run ./distinctTypes.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/distinctTypes.out distinctTypes.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    distinctTypes.optimized.checked.out.actual
    (run ./distinctTypes.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/distinctTypes.out distinctTypes.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    distinctTypes.optimized.unchecked.out.actual
    (run ./distinctTypes.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/distinctTypes.out distinctTypes.optimized.unchecked.out.actual)))

(rule
 (deps distinctTypes.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./distinctTypes.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    distinctTypes.tiered.checked.out.actual
    (run ./distinctTypes.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/distinctTypes.out distinctTypes.tiered.checked.out.actual)))

(rule
 (deps distinctTypes.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./distinctTypes.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    distinctTypes.tiered.unchecked.out.actual
    (run ./distinctTypes.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/distinctTypes.out distinctTypes.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/doubling))
 (targets doubling.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build doubling.exe --package fixtures/doubling)))

(rule
 (deps (source_tree fixtures/doubling))
 (targets doubling.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build doubling.optimized.exe --optimize --package fixtures/doubling)))

(rule
 (deps (source_tree fixtures/doubling))
 (targets doubling.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build doubling.tiered.exe --tiered --package fixtures/doubling)))

(rule
 (deps (source_tree fixtures/doubling))
 (targets doubling.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up doubling.tier1 --package fixtures/doubling)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    doubling.checked.out.actual
    (run ./doubling.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/doubling.out doubling.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    doubling.unchecked.out.actual
    (run ./doubling.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/doubling.out doubling.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    doubling.optimized.checked.out.actual
    (run ./doubling.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/doubling.out doubling.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    doubling.optimized.unchecked.out.actual
    (run ./doubling.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/doubling.out doubling.optimized.unchecked.out.actual)))

(rule
 (deps doubling.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./doubling.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    doubling.tiered.checked.out.actual
    (run ./doubling.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/doubling.out doubling.tiered.checked.out.actual)))

(rule
 (deps doubling.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./doubling.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    doubling.tiered.unchecked.out.actual
    (run ./doubling.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/doubling.out doubling.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/emptyCycle))
 (targets emptyCycle.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build emptyCycle.exe --package fixtures/emptyCycle)))

(rule
 (deps (source_tree fixtures/emptyCycle))
 (targets emptyCycle.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build emptyCycle.optimized.exe --optimize --package fixtures/emptyCycle)))

(rule
 (deps (source_tree fixtures/emptyCycle))
 (targets emptyCycle.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build emptyCycle.tiered.exe --tiered --package fixtures/emptyCycle)))

(rule
 (deps (source_tree fixtures/emptyCycle))
 (targets emptyCycle.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up emptyCycle.tier1 --package fixtures/emptyCycle)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    emptyCycle.checked.out.actual
    (run ./emptyCycle.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/emptyCycle.out emptyCycle.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    emptyCycle.unchecked.out.actual
    (run ./emptyCycle.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/emptyCycle.out emptyCycle.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    emptyCycle.optimized.checked.out.actual
    (run ./emptyCycle.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/emptyCycle.out emptyCycle.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    emptyCycle.optimized.unchecked.out.actual
    (run ./emptyCycle.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/emptyCycle.out emptyCycle.optimized.unchecked.out.actual)))

(rule
 (deps emptyCycle.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./emptyCycle.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    emptyCycle.tiered.checked.out.actual
    (run ./emptyCycle.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/emptyCycle.out emptyCycle.tiered.checked.out.actual)))

(rule
 (deps emptyCycle.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./emptyCycle.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    emptyCycle.tiered.unchecked.out.actual
    (run ./emptyCycle.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/emptyCycle.out emptyCycle.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/entryArray))
 (targets entryArray.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryArray.exe --package fixtures/entryArray)))

(rule
 (deps (source_tree fixtures/entryArray))
 (targets entryArray.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryArray.optimized.exe --optimize --package fixtures/entryArray)))

(rule
 (deps (source_tree fixtures/entryArray))
 (targets entryArray.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryArray.tiered.exe --tiered --package fixtures/entryArray)))

(rule
 (deps (source_tree fixtures/entryArray))
 (targets entryArray.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up entryArray.tier1 --package fixtures/entryArray)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryArray.checked.out.actual
    (run ./entryArray.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryArray.out entryArray.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryArray.unchecked.out.actual
    (run ./entryArray.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryArray.out entryArray.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryArray.optimized.checked.out.actual
    (run ./entryArray.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryArray.out entryArray.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryArray.optimized.unchecked.out.actual
    (run ./entryArray.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryArray.out entryArray.optimized.unchecked.out.actual)))

(rule
 (deps entryArray.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryArray.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryArray.tiered.checked.out.actual
    (run ./entryArray.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryArray.out entryArray.tiered.checked.out.actual)))

(rule
 (deps entryArray.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryArray.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryArray.tiered.unchecked.out.actual
    (run ./entryArray.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryArray.out entryArray.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/entryArrayConstant))
 (targets entryArrayConstant.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryArrayConstant.exe --package fixtures/entryArrayConstant)))

(rule
 (deps (source_tree fixtures/entryArrayConstant))
 (targets entryArrayConstant.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryArrayConstant.optimized.exe --optimize --package fixtures/entryArrayConstant)))

(rule
 (deps (source_tree fixtures/entryArrayConstant))
 (targets entryArrayConstant.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryArrayConstant.tiered.exe --tiered --package fixtures/entryArrayConstant)))

(rule
 (deps (source_tree fixtures/entryArrayConstant))
 (targets entryArrayConstant.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up entryArrayConstant.tier1 --package fixtures/entryArrayConstant)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryArrayConstant.checked.out.actual
    (run ./entryArrayConstant.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryArrayConstant.out entryArrayConstant.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryArrayConstant.unchecked.out.actual
    (run ./entryArrayConstant.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryArrayConstant.out entryArrayConstant.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryArrayConstant.optimized.checked.out.actual
    (run ./entryArrayConstant.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryArrayConstant.out entryArrayConstant.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryArrayConstant.optimized.unchecked.out.actual
    (run ./entryArrayConstant.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryArrayConstant.out entryArrayConstant.optimized.unchecked.out.actual)))

(rule
 (deps entryArrayConstant.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryArrayConstant.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryArrayConstant.tiered.checked.out.actual
    (run ./entryArrayConstant.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryArrayConstant.out entryArrayConstant.tiered.checked.out.actual)))

(rule
 (deps entryArrayConstant.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryArrayConstant.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryArrayConstant.tiered.unchecked.out.actual
    (run ./entryArrayConstant.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryArrayConstant.out entryArrayConstant.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/entryString))
 (targets entryString.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryString.exe --package fixtures/entryString)))

(rule
 (deps (source_tree fixtures/entryString))
 (targets entryString.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryString.optimized.exe --optimize --package fixtures/entryString)))

(rule
 (deps (source_tree fixtures/entryString))
 (targets entryString.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryString.tiered.exe --tiered --package fixtures/entryString)))

(rule
 (deps (source_tree fixtures/entryString))
 (targets entryString.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up entryString.tier1 --package fixtures/entryString)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryString.checked.out.actual
    (run ./entryString.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryString.out entryString.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryString.unchecked.out.actual
    (run ./entryString.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryString.out entryString.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryString.optimized.checked.out.actual
    (run ./entryString.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryString.out entryString.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryString.optimized.unchecked.out.actual
    (run ./entryString.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryString.out entryString.optimized.unchecked.out.actual)))

(rule
 (deps entryString.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryString.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryString.tiered.checked.out.actual
    (run ./entryString.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryString.out entryString.tiered.checked.out.actual)))

(rule
 (deps entryString.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryString.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryString.tiered.unchecked.out.actual
    (run ./entryString.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryString.out entryString.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/entryStringConstant))
 (targets entryStringConstant.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryStringConstant.exe --package fixtures/entryStringConstant)))

(rule
 (deps (source_tree fixtures/entryStringConstant))
 (targets entryStringConstant.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryStringConstant.optimized.exe --optimize --package fixtures/entryStringConstant)))

(rule
 (deps (source_tree fixtures/entryStringConstant))
 (targets entryStringConstant.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryStringConstant.tiered.exe --tiered --package fixtures/entryStringConstant)))

(rule
 (deps (source_tree fixtures/entryStringConstant))
 (targets entryStringConstant.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up entryStringConstant.tier1 --package fixtures/entryStringConstant)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryStringConstant.checked.out.actual
    (run ./entryStringConstant.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStringConstant.out entryStringConstant.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryStringConstant.unchecked.out.actual
    (run ./entryStringConstant.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStringConstant.out entryStringConstant.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryStringConstant.optimized.checked.out.actual
    (run ./entryStringConstant.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStringConstant.out entryStringConstant.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryStringConstant.optimized.unchecked.out.actual
    (run ./entryStringConstant.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStringConstant.out entryStringConstant.optimized.unchecked.out.actual)))

(rule
 (deps entryStringConstant.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryStringConstant.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryStringConstant.tiered.checked.out.actual
    (run ./entryStringConstant.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStringConstant.out entryStringConstant.tiered.checked.out.actual)))

(rule
 (deps entryStringConstant.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryStringConstant.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryStringConstant.tiered.unchecked.out.actual
    (run ./entryStringConstant.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStringConstant.out entryStringConstant.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/entryStruct))
 (targets entryStruct.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryStruct.exe --package fixtures/entryStruct)))

(rule
 (deps (source_tree fixtures/entryStruct))
 (targets entryStruct.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryStruct.optimized.exe --optimize --package fixtures/entryStruct)))

(rule
 (deps (source_tree fixtures/entryStruct))
 (targets entryStruct.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryStruct.tiered.exe --tiered --package fixtures/entryStruct)))

(rule
 (deps (source_tree fixtures/entryStruct))
 (targets entryStruct.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up entryStruct.tier1 --package fixtures/entryStruct)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryStruct.checked.out.actual
    (run ./entryStruct.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStruct.out entryStruct.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryStruct.unchecked.out.actual
    (run ./entryStruct.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStruct.out entryStruct.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryStruct.optimized.checked.out.actual
    (run ./entryStruct.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStruct.out entryStruct.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryStruct.optimized.unchecked.out.actual
    (run ./entryStruct.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStruct.out entryStruct.optimized.unchecked.out.actual)))

(rule
 (deps entryStruct.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryStruct.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryStruct.tiered.checked.out.actual
    (run ./entryStruct.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStruct.out entryStruct.tiered.checked.out.actual)))

(rule
 (deps entryStruct.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryStruct.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryStruct.tiered.unchecked.out.actual
    (run ./entryStruct.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStruct.out entryStruct.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/entryStructConstant))
 (targets entryStructConstant.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryStructConstant.exe --package fixtures/entryStructConstant)))

(rule
 (deps (source_tree fixtures/entryStructConstant))
 (targets entryStructConstant.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryStructConstant.optimized.exe --optimize --package fixtures/entryStructConstant)))

(rule
 (deps (source_tree fixtures/entryStructConstant))
 (targets entryStructConstant.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryStructConstant.tiered.exe --tiered --package fixtures/entryStructConstant)))

(rule
 (deps (source_tree fixtures/entryStructConstant))
 (targets entryStructConstant.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up entryStructConstant.tier1 --package fixtures/entryStructConstant)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryStructConstant.checked.out.actual
    (run ./entryStructConstant.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStructConstant.out entryStructConstant.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryStructConstant.unchecked.out.actual
    (run ./entryStructConstant.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStructConstant.out entryStructConstant.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryStructConstant.optimized.checked.out.actual
    (run ./entryStructConstant.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStructConstant.out entryStructConstant.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryStructConstant.optimized.unchecked.out.actual
    (run ./entryStructConstant.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStructConstant.out entryStructConstant.optimized.unchecked.out.actual)))

(rule
 (deps entryStructConstant.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryStructConstant.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryStructConstant.tiered.checked.out.actual
    (run ./entryStructConstant.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStructConstant.out entryStructConstant.tiered.checked.out.actual)))

(rule
 (deps entryStructConstant.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryStructConstant.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryStructConstant.tiered.unchecked.out.actual
    (run ./entryStructConstant.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryStructConstant.out entryStructConstant.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/entryUnit))
 (targets entryUnit.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryUnit.exe --package fixtures/entryUnit)))

(rule
 (deps (source_tree fixtures/entryUnit))
 (targets entryUnit.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryUnit.optimized.exe --optimize --package fixtures/entryUnit)))

(rule
 (deps (source_tree fixtures/entryUnit))
 (targets entryUnit.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryUnit.tiered.exe --tiered --package fixtures/entryUnit)))

(rule
 (deps (source_tree fixtures/entryUnit))
 (targets entryUnit.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up entryUnit.tier1 --package fixtures/entryUnit)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryUnit.checked.out.actual
    (run ./entryUnit.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryUnit.out entryUnit.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryUnit.unchecked.out.actual
    (run ./entryUnit.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryUnit.out entryUnit.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryUnit.optimized.checked.out.actual
    (run ./entryUnit.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryUnit.out entryUnit.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryUnit.optimized.unchecked.out.actual
    (run ./entryUnit.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryUnit.out entryUnit.optimized.unchecked.out.actual)))

(rule
 (deps entryUnit.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryUnit.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryUnit.tiered.checked.out.actual
    (run ./entryUnit.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryUnit.out entryUnit.tiered.checked.out.actual)))

(rule
 (deps entryUnit.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryUnit.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryUnit.tiered.unchecked.out.actual
    (run ./entryUnit.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryUnit.out entryUnit.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/entryUnitConstant))
 (targets entryUnitConstant.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryUnitConstant.exe --package fixtures/entryUnitConstant)))

(rule
 (deps (source_tree fixtures/entryUnitConstant))
 (targets entryUnitConstant.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryUnitConstant.optimized.exe --optimize --package fixtures/entryUnitConstant)))

(rule
 (deps (source_tree fixtures/entryUnitConstant))
 (targets entryUnitConstant.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryUnitConstant.tiered.exe --tiered --package fixtures/entryUnitConstant)))

(rule
 (deps (source_tree fixtures/entryUnitConstant))
 (targets entryUnitConstant.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up entryUnitConstant.tier1 --package fixtures/entryUnitConstant)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryUnitConstant.checked.out.actual
    (run ./entryUnitConstant.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryUnitConstant.out entryUnitConstant.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryUnitConstant.unchecked.out.actual
    (run ./entryUnitConstant.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryUnitConstant.out entryUnitConstant.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryUnitConstant.optimized.checked.out.actual
    (run ./entryUnitConstant.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryUnitConstant.out entryUnitConstant.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryUnitConstant.optimized.unchecked.out.actual
    (run ./entryUnitConstant.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryUnitConstant.out entryUnitConstant.optimized.unchecked.out.actual)))

(rule
 (deps entryUnitConstant.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryUnitConstant.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryUnitConstant.tiered.checked.out.actual
    (run ./entryUnitConstant.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryUnitConstant.out entryUnitConstant.tiered.checked.out.actual)))

(rule
 (deps entryUnitConstant.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryUnitConstant.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryUnitConstant.tiered.unchecked.out.actual
    (run ./entryUnitConstant.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryUnitConstant.out entryUnitConstant.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/entryWide))
 (targets entryWide.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryWide.exe --package fixtures/entryWide)))

(rule
 (deps (source_tree fixtures/entryWide))
 (targets entryWide.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryWide.optimized.exe --optimize --package fixtures/entryWide)))

(rule
 (deps (source_tree fixtures/entryWide))
 (targets entryWide.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build entryWide.tiered.exe --tiered --package fixtures/entryWide)))

(rule
 (deps (source_tree fixtures/entryWide))
 (targets entryWide.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up entryWide.tier1 --package fixtures/entryWide)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryWide.checked.out.actual
    (run ./entryWide.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryWide.out entryWide.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryWide.unchecked.out.actual
    (run ./entryWide.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryWide.out entryWide.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryWide.optimized.checked.out.actual
    (run ./entryWide.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryWide.out entryWide.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryWide.optimized.unchecked.out.actual
    (run ./entryWide.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/entryWide.out entryWide.optimized.unchecked.out.actual)))

(rule
 (deps entryWide.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryWide.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    entryWide.tiered.checked.out.actual
    (run ./entryWide.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryWide.out entryWide.tiered.checked.out.actual)))

(rule
 (deps entryWide.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./entryWide.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    entryWide.tiered.unchecked.out.actual
    (run ./entryWide.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/entryWide.out entryWide.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/escapes))
 (action
  (with-stdout-to
   escapes.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/escapes))))

(rule
 (alias runtest)
 (action
  (diff golden/escapes.cgt escapes.cgt.actual)))

(rule
 (deps (source_tree fixtures/expressions))
 (action
  (with-stdout-to
   expressions.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/expressions))))

(rule
 (alias runtest)
 (action
  (diff golden/expressions.cgt expressions.cgt.actual)))

(rule
 (deps (source_tree fixtures/expressions))
 (targets expressions.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build expressions.exe --package fixtures/expressions)))

(rule
 (deps (source_tree fixtures/expressions))
 (targets expressions.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build expressions.optimized.exe --optimize --package fixtures/expressions)))

(rule
 (deps (source_tree fixtures/expressions))
 (targets expressions.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build expressions.tiered.exe --tiered --package fixtures/expressions)))

(rule
 (deps (source_tree fixtures/expressions))
 (targets expressions.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up expressions.tier1 --package fixtures/expressions)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    expressions.checked.out.actual
    (run ./expressions.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/expressions.out expressions.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    expressions.unchecked.out.actual
    (run ./expressions.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/expressions.out expressions.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    expressions.optimized.checked.out.actual
    (run ./expressions.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/expressions.out expressions.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    expressions.optimized.unchecked.out.actual
    (run ./expressions.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/expressions.out expressions.optimized.unchecked.out.actual)))

(rule
 (deps expressions.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./expressions.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    expressions.tiered.checked.out.actual
    (run ./expressions.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/expressions.out expressions.tiered.checked.out.actual)))

(rule
 (deps expressions.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./expressions.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    expressions.tiered.unchecked.out.actual
    (run ./expressions.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/expressions.out expressions.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/files))
 (targets files.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build files.exe --package fixtures/files)))

(rule
 (deps (source_tree fixtures/files))
 (targets files.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build files.optimized.exe --optimize --package fixtures/files)))

(rule
 (deps (source_tree fixtures/files))
 (targets files.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build files.tiered.exe --tiered --package fixtures/files)))

(rule
 (deps (source_tree fixtures/files))
 (targets files.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up files.tier1 --package fixtures/files)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    files.checked.out.actual
    (run ./files.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/files.out files.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    files.unchecked.out.actual
    (run ./files.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/files.out files.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    files.optimized.checked.out.actual
    (run ./files.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/files.out files.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    files.optimized.unchecked.out.actual
    (run ./files.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/files.out files.optimized.unchecked.out.actual)))

(rule
 (deps files.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./files.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    files.tiered.checked.out.actual
    (run ./files.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/files.out files.tiered.checked.out.actual)))

(rule
 (deps files.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./files.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    files.tiered.unchecked.out.actual
    (run ./files.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/files.out files.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/fillIndex))
 (targets fillIndex.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build fillIndex.exe --package fixtures/fillIndex)))

(rule
 (deps (source_tree fixtures/fillIndex))
 (targets fillIndex.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build fillIndex.optimized.exe --optimize --package fixtures/fillIndex)))

(rule
 (deps (source_tree fixtures/fillIndex))
 (targets fillIndex.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build fillIndex.tiered.exe --tiered --package fixtures/fillIndex)))

(rule
 (deps (source_tree fixtures/fillIndex))
 (targets fillIndex.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up fillIndex.tier1 --package fixtures/fillIndex)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    fillIndex.checked.out.actual
    (run ./fillIndex.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/fillIndex.out fillIndex.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    fillIndex.unchecked.out.actual
    (run ./fillIndex.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/fillIndex.out fillIndex.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    fillIndex.optimized.checked.out.actual
    (run ./fillIndex.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/fillIndex.out fillIndex.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    fillIndex.optimized.unchecked.out.actual
    (run ./fillIndex.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/fillIndex.out fillIndex.optimized.unchecked.out.actual)))

(rule
 (deps fillIndex.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./fillIndex.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    fillIndex.tiered.checked.out.actual
    (run ./fillIndex.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/fillIndex.out fillIndex.tiered.checked.out.actual)))

(rule
 (deps fillIndex.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./fillIndex.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    fillIndex.tiered.unchecked.out.actual
    (run ./fillIndex.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/fillIndex.out fillIndex.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/finishedPools))
 (targets finishedPools.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build finishedPools.exe --package fixtures/finishedPools)))

(rule
 (deps (source_tree fixtures/finishedPools))
 (targets finishedPools.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build finishedPools.optimized.exe --optimize --package fixtures/finishedPools)))

(rule
 (deps (source_tree fixtures/finishedPools))
 (targets finishedPools.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build finishedPools.tiered.exe --tiered --package fixtures/finishedPools)))

(rule
 (deps (source_tree fixtures/finishedPools))
 (targets finishedPools.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up finishedPools.tier1 --package fixtures/finishedPools)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    finishedPools.checked.out.actual
    (run ./finishedPools.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/finishedPools.out finishedPools.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    finishedPools.unchecked.out.actual
    (run ./finishedPools.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/finishedPools.out finishedPools.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    finishedPools.optimized.checked.out.actual
    (run ./finishedPools.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/finishedPools.out finishedPools.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    finishedPools.optimized.unchecked.out.actual
    (run ./finishedPools.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/finishedPools.out finishedPools.optimized.unchecked.out.actual)))

(rule
 (deps finishedPools.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./finishedPools.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    finishedPools.tiered.checked.out.actual
    (run ./finishedPools.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/finishedPools.out finishedPools.tiered.checked.out.actual)))

(rule
 (deps finishedPools.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./finishedPools.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    finishedPools.tiered.unchecked.out.actual
    (run ./finishedPools.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/finishedPools.out finishedPools.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/folding))
 (action
  (with-stdout-to
   folding.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/folding))))

(rule
 (alias runtest)
 (action
  (diff golden/folding.cgt folding.cgt.actual)))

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
 (deps (source_tree fixtures/frames))
 (targets frames.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build frames.exe --package fixtures/frames)))

(rule
 (deps (source_tree fixtures/frames))
 (targets frames.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build frames.optimized.exe --optimize --package fixtures/frames)))

(rule
 (deps (source_tree fixtures/frames))
 (targets frames.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build frames.tiered.exe --tiered --package fixtures/frames)))

(rule
 (deps (source_tree fixtures/frames))
 (targets frames.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up frames.tier1 --package fixtures/frames)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    frames.checked.out.actual
    (run ./frames.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/frames.out frames.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    frames.unchecked.out.actual
    (run ./frames.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/frames.out frames.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    frames.optimized.checked.out.actual
    (run ./frames.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/frames.out frames.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    frames.optimized.unchecked.out.actual
    (run ./frames.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/frames.out frames.optimized.unchecked.out.actual)))

(rule
 (deps frames.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./frames.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    frames.tiered.checked.out.actual
    (run ./frames.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/frames.out frames.tiered.checked.out.actual)))

(rule
 (deps frames.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./frames.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    frames.tiered.unchecked.out.actual
    (run ./frames.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/frames.out frames.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/headers))
 (targets headers.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build headers.exe --package fixtures/headers)))

(rule
 (deps (source_tree fixtures/headers))
 (targets headers.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build headers.optimized.exe --optimize --package fixtures/headers)))

(rule
 (deps (source_tree fixtures/headers))
 (targets headers.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build headers.tiered.exe --tiered --package fixtures/headers)))

(rule
 (deps (source_tree fixtures/headers))
 (targets headers.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up headers.tier1 --package fixtures/headers)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    headers.checked.out.actual
    (run ./headers.exe "6")))))

(rule
 (alias runtest)
 (action
  (diff golden/headers.out headers.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    headers.unchecked.out.actual
    (run ./headers.exe "6")))))

(rule
 (alias runtest)
 (action
  (diff golden/headers.out headers.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    headers.optimized.checked.out.actual
    (run ./headers.optimized.exe "6")))))

(rule
 (alias runtest)
 (action
  (diff golden/headers.out headers.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    headers.optimized.unchecked.out.actual
    (run ./headers.optimized.exe "6")))))

(rule
 (alias runtest)
 (action
  (diff golden/headers.out headers.optimized.unchecked.out.actual)))

(rule
 (deps headers.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./headers.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    headers.tiered.checked.out.actual
    (run ./headers.tiered.exe "6")))))))

(rule
 (alias runtest)
 (action
  (diff golden/headers.out headers.tiered.checked.out.actual)))

(rule
 (deps headers.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./headers.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    headers.tiered.unchecked.out.actual
    (run ./headers.tiered.exe "6")))))))

(rule
 (alias runtest)
 (action
  (diff golden/headers.out headers.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/heldArguments))
 (action
  (with-stdout-to
   heldArguments.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/heldArguments))))

(rule
 (alias runtest)
 (action
  (diff golden/heldArguments.cgt heldArguments.cgt.actual)))

(rule
 (deps (source_tree fixtures/heldArguments))
 (targets heldArguments.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build heldArguments.exe --package fixtures/heldArguments)))

(rule
 (deps (source_tree fixtures/heldArguments))
 (targets heldArguments.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build heldArguments.optimized.exe --optimize --package fixtures/heldArguments)))

(rule
 (deps (source_tree fixtures/heldArguments))
 (targets heldArguments.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build heldArguments.tiered.exe --tiered --package fixtures/heldArguments)))

(rule
 (deps (source_tree fixtures/heldArguments))
 (targets heldArguments.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up heldArguments.tier1 --package fixtures/heldArguments)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    heldArguments.checked.out.actual
    (run ./heldArguments.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/heldArguments.out heldArguments.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    heldArguments.unchecked.out.actual
    (run ./heldArguments.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/heldArguments.out heldArguments.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    heldArguments.optimized.checked.out.actual
    (run ./heldArguments.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/heldArguments.out heldArguments.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    heldArguments.optimized.unchecked.out.actual
    (run ./heldArguments.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/heldArguments.out heldArguments.optimized.unchecked.out.actual)))

(rule
 (deps heldArguments.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./heldArguments.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    heldArguments.tiered.checked.out.actual
    (run ./heldArguments.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/heldArguments.out heldArguments.tiered.checked.out.actual)))

(rule
 (deps heldArguments.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./heldArguments.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    heldArguments.tiered.unchecked.out.actual
    (run ./heldArguments.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/heldArguments.out heldArguments.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/heldCopies))
 (action
  (with-stdout-to
   heldCopies.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/heldCopies))))

(rule
 (alias runtest)
 (action
  (diff golden/heldCopies.cgt heldCopies.cgt.actual)))

(rule
 (deps (source_tree fixtures/heldCopies))
 (targets heldCopies.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build heldCopies.exe --package fixtures/heldCopies)))

(rule
 (deps (source_tree fixtures/heldCopies))
 (targets heldCopies.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build heldCopies.optimized.exe --optimize --package fixtures/heldCopies)))

(rule
 (deps (source_tree fixtures/heldCopies))
 (targets heldCopies.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build heldCopies.tiered.exe --tiered --package fixtures/heldCopies)))

(rule
 (deps (source_tree fixtures/heldCopies))
 (targets heldCopies.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up heldCopies.tier1 --package fixtures/heldCopies)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    heldCopies.checked.out.actual
    (run ./heldCopies.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/heldCopies.out heldCopies.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    heldCopies.unchecked.out.actual
    (run ./heldCopies.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/heldCopies.out heldCopies.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    heldCopies.optimized.checked.out.actual
    (run ./heldCopies.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/heldCopies.out heldCopies.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    heldCopies.optimized.unchecked.out.actual
    (run ./heldCopies.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/heldCopies.out heldCopies.optimized.unchecked.out.actual)))

(rule
 (deps heldCopies.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./heldCopies.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    heldCopies.tiered.checked.out.actual
    (run ./heldCopies.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/heldCopies.out heldCopies.tiered.checked.out.actual)))

(rule
 (deps heldCopies.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./heldCopies.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    heldCopies.tiered.unchecked.out.actual
    (run ./heldCopies.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/heldCopies.out heldCopies.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/heldFolds))
 (action
  (with-stdout-to
   heldFolds.optimized.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --optimize --package fixtures/heldFolds))))

(rule
 (alias runtest)
 (action
  (diff golden/heldFolds.optimized.cgt heldFolds.optimized.cgt.actual)))

(rule
 (deps (source_tree fixtures/heldFolds))
 (targets heldFolds.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build heldFolds.exe --package fixtures/heldFolds)))

(rule
 (deps (source_tree fixtures/heldFolds))
 (targets heldFolds.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build heldFolds.optimized.exe --optimize --package fixtures/heldFolds)))

(rule
 (deps (source_tree fixtures/heldFolds))
 (targets heldFolds.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build heldFolds.tiered.exe --tiered --package fixtures/heldFolds)))

(rule
 (deps (source_tree fixtures/heldFolds))
 (targets heldFolds.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up heldFolds.tier1 --package fixtures/heldFolds)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    heldFolds.checked.out.actual
    (run ./heldFolds.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/heldFolds.out heldFolds.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    heldFolds.unchecked.out.actual
    (run ./heldFolds.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/heldFolds.out heldFolds.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    heldFolds.optimized.checked.out.actual
    (run ./heldFolds.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/heldFolds.out heldFolds.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    heldFolds.optimized.unchecked.out.actual
    (run ./heldFolds.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/heldFolds.out heldFolds.optimized.unchecked.out.actual)))

(rule
 (deps heldFolds.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./heldFolds.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    heldFolds.tiered.checked.out.actual
    (run ./heldFolds.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/heldFolds.out heldFolds.tiered.checked.out.actual)))

(rule
 (deps heldFolds.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./heldFolds.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    heldFolds.tiered.unchecked.out.actual
    (run ./heldFolds.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/heldFolds.out heldFolds.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/hello))
 (action
  (with-stdout-to
   hello.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/hello))))

(rule
 (alias runtest)
 (action
  (diff golden/hello.cgt hello.cgt.actual)))

(rule
 (deps (source_tree fixtures/hello))
 (targets hello.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build hello.exe --package fixtures/hello)))

(rule
 (deps (source_tree fixtures/hello))
 (targets hello.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build hello.optimized.exe --optimize --package fixtures/hello)))

(rule
 (deps (source_tree fixtures/hello))
 (targets hello.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build hello.tiered.exe --tiered --package fixtures/hello)))

(rule
 (deps (source_tree fixtures/hello))
 (targets hello.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up hello.tier1 --package fixtures/hello)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    hello.checked.out.actual
    (run ./hello.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/hello.out hello.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    hello.unchecked.out.actual
    (run ./hello.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/hello.out hello.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    hello.optimized.checked.out.actual
    (run ./hello.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/hello.out hello.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    hello.optimized.unchecked.out.actual
    (run ./hello.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/hello.out hello.optimized.unchecked.out.actual)))

(rule
 (deps hello.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./hello.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    hello.tiered.checked.out.actual
    (run ./hello.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/hello.out hello.tiered.checked.out.actual)))

(rule
 (deps hello.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./hello.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    hello.tiered.unchecked.out.actual
    (run ./hello.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/hello.out hello.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/inferredConstants))
 (targets inferredConstants.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build inferredConstants.exe --package fixtures/inferredConstants)))

(rule
 (deps (source_tree fixtures/inferredConstants))
 (targets inferredConstants.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build inferredConstants.optimized.exe --optimize --package fixtures/inferredConstants)))

(rule
 (deps (source_tree fixtures/inferredConstants))
 (targets inferredConstants.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build inferredConstants.tiered.exe --tiered --package fixtures/inferredConstants)))

(rule
 (deps (source_tree fixtures/inferredConstants))
 (targets inferredConstants.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up inferredConstants.tier1 --package fixtures/inferredConstants)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    inferredConstants.checked.out.actual
    (run ./inferredConstants.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/inferredConstants.out inferredConstants.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    inferredConstants.unchecked.out.actual
    (run ./inferredConstants.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/inferredConstants.out inferredConstants.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    inferredConstants.optimized.checked.out.actual
    (run ./inferredConstants.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/inferredConstants.out inferredConstants.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    inferredConstants.optimized.unchecked.out.actual
    (run ./inferredConstants.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/inferredConstants.out inferredConstants.optimized.unchecked.out.actual)))

(rule
 (deps inferredConstants.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./inferredConstants.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    inferredConstants.tiered.checked.out.actual
    (run ./inferredConstants.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/inferredConstants.out inferredConstants.tiered.checked.out.actual)))

(rule
 (deps inferredConstants.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./inferredConstants.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    inferredConstants.tiered.unchecked.out.actual
    (run ./inferredConstants.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/inferredConstants.out inferredConstants.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/intWrapping))
 (targets intWrapping.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build intWrapping.exe --package fixtures/intWrapping)))

(rule
 (deps (source_tree fixtures/intWrapping))
 (targets intWrapping.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build intWrapping.optimized.exe --optimize --package fixtures/intWrapping)))

(rule
 (deps (source_tree fixtures/intWrapping))
 (targets intWrapping.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build intWrapping.tiered.exe --tiered --package fixtures/intWrapping)))

(rule
 (deps (source_tree fixtures/intWrapping))
 (targets intWrapping.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up intWrapping.tier1 --package fixtures/intWrapping)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    intWrapping.checked.out.actual
    (run ./intWrapping.exe "9223372036854775807" "1" "2" "3037000500")))))

(rule
 (alias runtest)
 (action
  (diff golden/intWrapping.out intWrapping.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    intWrapping.unchecked.out.actual
    (run ./intWrapping.exe "9223372036854775807" "1" "2" "3037000500")))))

(rule
 (alias runtest)
 (action
  (diff golden/intWrapping.out intWrapping.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    intWrapping.optimized.checked.out.actual
    (run ./intWrapping.optimized.exe "9223372036854775807" "1" "2" "3037000500")))))

(rule
 (alias runtest)
 (action
  (diff golden/intWrapping.out intWrapping.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    intWrapping.optimized.unchecked.out.actual
    (run ./intWrapping.optimized.exe "9223372036854775807" "1" "2" "3037000500")))))

(rule
 (alias runtest)
 (action
  (diff golden/intWrapping.out intWrapping.optimized.unchecked.out.actual)))

(rule
 (deps intWrapping.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./intWrapping.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    intWrapping.tiered.checked.out.actual
    (run ./intWrapping.tiered.exe "9223372036854775807" "1" "2" "3037000500")))))))

(rule
 (alias runtest)
 (action
  (diff golden/intWrapping.out intWrapping.tiered.checked.out.actual)))

(rule
 (deps intWrapping.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./intWrapping.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    intWrapping.tiered.unchecked.out.actual
    (run ./intWrapping.tiered.exe "9223372036854775807" "1" "2" "3037000500")))))))

(rule
 (alias runtest)
 (action
  (diff golden/intWrapping.out intWrapping.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/interpolation))
 (targets interpolation.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build interpolation.exe --package fixtures/interpolation)))

(rule
 (deps (source_tree fixtures/interpolation))
 (targets interpolation.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build interpolation.optimized.exe --optimize --package fixtures/interpolation)))

(rule
 (deps (source_tree fixtures/interpolation))
 (targets interpolation.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build interpolation.tiered.exe --tiered --package fixtures/interpolation)))

(rule
 (deps (source_tree fixtures/interpolation))
 (targets interpolation.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up interpolation.tier1 --package fixtures/interpolation)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    interpolation.checked.out.actual
    (run ./interpolation.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/interpolation.out interpolation.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    interpolation.unchecked.out.actual
    (run ./interpolation.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/interpolation.out interpolation.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    interpolation.optimized.checked.out.actual
    (run ./interpolation.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/interpolation.out interpolation.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    interpolation.optimized.unchecked.out.actual
    (run ./interpolation.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/interpolation.out interpolation.optimized.unchecked.out.actual)))

(rule
 (deps interpolation.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./interpolation.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    interpolation.tiered.checked.out.actual
    (run ./interpolation.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/interpolation.out interpolation.tiered.checked.out.actual)))

(rule
 (deps interpolation.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./interpolation.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    interpolation.tiered.unchecked.out.actual
    (run ./interpolation.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/interpolation.out interpolation.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/keeping))
 (action
  (with-stdout-to
   keeping.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/keeping))))

(rule
 (alias runtest)
 (action
  (diff golden/keeping.cgt keeping.cgt.actual)))

(rule
 (deps (source_tree fixtures/keeping))
 (targets keeping.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build keeping.exe --package fixtures/keeping)))

(rule
 (deps (source_tree fixtures/keeping))
 (targets keeping.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build keeping.optimized.exe --optimize --package fixtures/keeping)))

(rule
 (deps (source_tree fixtures/keeping))
 (targets keeping.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build keeping.tiered.exe --tiered --package fixtures/keeping)))

(rule
 (deps (source_tree fixtures/keeping))
 (targets keeping.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up keeping.tier1 --package fixtures/keeping)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    keeping.checked.out.actual
    (run ./keeping.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/keeping.out keeping.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    keeping.unchecked.out.actual
    (run ./keeping.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/keeping.out keeping.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    keeping.optimized.checked.out.actual
    (run ./keeping.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/keeping.out keeping.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    keeping.optimized.unchecked.out.actual
    (run ./keeping.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/keeping.out keeping.optimized.unchecked.out.actual)))

(rule
 (deps keeping.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./keeping.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    keeping.tiered.checked.out.actual
    (run ./keeping.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/keeping.out keeping.tiered.checked.out.actual)))

(rule
 (deps keeping.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./keeping.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    keeping.tiered.unchecked.out.actual
    (run ./keeping.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/keeping.out keeping.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/lambdas))
 (action
  (with-stdout-to
   lambdas.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/lambdas))))

(rule
 (alias runtest)
 (action
  (diff golden/lambdas.cgt lambdas.cgt.actual)))

(rule
 (deps (source_tree fixtures/lambdas))
 (targets lambdas.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lambdas.exe --package fixtures/lambdas)))

(rule
 (deps (source_tree fixtures/lambdas))
 (targets lambdas.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lambdas.optimized.exe --optimize --package fixtures/lambdas)))

(rule
 (deps (source_tree fixtures/lambdas))
 (targets lambdas.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lambdas.tiered.exe --tiered --package fixtures/lambdas)))

(rule
 (deps (source_tree fixtures/lambdas))
 (targets lambdas.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up lambdas.tier1 --package fixtures/lambdas)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lambdas.checked.out.actual
    (run ./lambdas.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lambdas.out lambdas.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lambdas.unchecked.out.actual
    (run ./lambdas.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lambdas.out lambdas.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lambdas.optimized.checked.out.actual
    (run ./lambdas.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lambdas.out lambdas.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lambdas.optimized.unchecked.out.actual
    (run ./lambdas.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lambdas.out lambdas.optimized.unchecked.out.actual)))

(rule
 (deps lambdas.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lambdas.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lambdas.tiered.checked.out.actual
    (run ./lambdas.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lambdas.out lambdas.tiered.checked.out.actual)))

(rule
 (deps lambdas.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lambdas.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lambdas.tiered.unchecked.out.actual
    (run ./lambdas.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lambdas.out lambdas.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/largeArrays))
 (action
  (with-stdout-to
   largeArrays.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/largeArrays))))

(rule
 (alias runtest)
 (action
  (diff golden/largeArrays.cgt largeArrays.cgt.actual)))

(rule
 (deps (source_tree fixtures/largeArrays))
 (targets largeArrays.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build largeArrays.exe --package fixtures/largeArrays)))

(rule
 (deps (source_tree fixtures/largeArrays))
 (targets largeArrays.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build largeArrays.optimized.exe --optimize --package fixtures/largeArrays)))

(rule
 (deps (source_tree fixtures/largeArrays))
 (targets largeArrays.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build largeArrays.tiered.exe --tiered --package fixtures/largeArrays)))

(rule
 (deps (source_tree fixtures/largeArrays))
 (targets largeArrays.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up largeArrays.tier1 --package fixtures/largeArrays)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    largeArrays.checked.out.actual
    (run ./largeArrays.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/largeArrays.out largeArrays.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    largeArrays.unchecked.out.actual
    (run ./largeArrays.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/largeArrays.out largeArrays.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    largeArrays.optimized.checked.out.actual
    (run ./largeArrays.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/largeArrays.out largeArrays.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    largeArrays.optimized.unchecked.out.actual
    (run ./largeArrays.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/largeArrays.out largeArrays.optimized.unchecked.out.actual)))

(rule
 (deps largeArrays.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./largeArrays.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    largeArrays.tiered.checked.out.actual
    (run ./largeArrays.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/largeArrays.out largeArrays.tiered.checked.out.actual)))

(rule
 (deps largeArrays.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./largeArrays.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    largeArrays.tiered.unchecked.out.actual
    (run ./largeArrays.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/largeArrays.out largeArrays.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/lastReads))
 (action
  (with-stdout-to
   lastReads.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/lastReads))))

(rule
 (alias runtest)
 (action
  (diff golden/lastReads.cgt lastReads.cgt.actual)))

(rule
 (deps (source_tree fixtures/lastReads))
 (targets lastReads.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lastReads.exe --package fixtures/lastReads)))

(rule
 (deps (source_tree fixtures/lastReads))
 (targets lastReads.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lastReads.optimized.exe --optimize --package fixtures/lastReads)))

(rule
 (deps (source_tree fixtures/lastReads))
 (targets lastReads.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lastReads.tiered.exe --tiered --package fixtures/lastReads)))

(rule
 (deps (source_tree fixtures/lastReads))
 (targets lastReads.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up lastReads.tier1 --package fixtures/lastReads)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lastReads.checked.out.actual
    (run ./lastReads.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lastReads.out lastReads.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lastReads.unchecked.out.actual
    (run ./lastReads.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lastReads.out lastReads.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lastReads.optimized.checked.out.actual
    (run ./lastReads.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lastReads.out lastReads.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lastReads.optimized.unchecked.out.actual
    (run ./lastReads.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lastReads.out lastReads.optimized.unchecked.out.actual)))

(rule
 (deps lastReads.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lastReads.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lastReads.tiered.checked.out.actual
    (run ./lastReads.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lastReads.out lastReads.tiered.checked.out.actual)))

(rule
 (deps lastReads.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lastReads.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lastReads.tiered.unchecked.out.actual
    (run ./lastReads.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lastReads.out lastReads.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/lentArrays))
 (action
  (with-stdout-to
   lentArrays.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/lentArrays))))

(rule
 (alias runtest)
 (action
  (diff golden/lentArrays.cgt lentArrays.cgt.actual)))

(rule
 (deps (source_tree fixtures/lentArrays))
 (targets lentArrays.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lentArrays.exe --package fixtures/lentArrays)))

(rule
 (deps (source_tree fixtures/lentArrays))
 (targets lentArrays.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lentArrays.optimized.exe --optimize --package fixtures/lentArrays)))

(rule
 (deps (source_tree fixtures/lentArrays))
 (targets lentArrays.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lentArrays.tiered.exe --tiered --package fixtures/lentArrays)))

(rule
 (deps (source_tree fixtures/lentArrays))
 (targets lentArrays.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up lentArrays.tier1 --package fixtures/lentArrays)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lentArrays.checked.out.actual
    (run ./lentArrays.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentArrays.out lentArrays.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lentArrays.unchecked.out.actual
    (run ./lentArrays.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentArrays.out lentArrays.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lentArrays.optimized.checked.out.actual
    (run ./lentArrays.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentArrays.out lentArrays.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lentArrays.optimized.unchecked.out.actual
    (run ./lentArrays.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentArrays.out lentArrays.optimized.unchecked.out.actual)))

(rule
 (deps lentArrays.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lentArrays.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lentArrays.tiered.checked.out.actual
    (run ./lentArrays.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lentArrays.out lentArrays.tiered.checked.out.actual)))

(rule
 (deps lentArrays.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lentArrays.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lentArrays.tiered.unchecked.out.actual
    (run ./lentArrays.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lentArrays.out lentArrays.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/lentWriteBack))
 (action
  (with-stdout-to
   lentWriteBack.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/lentWriteBack))))

(rule
 (alias runtest)
 (action
  (diff golden/lentWriteBack.cgt lentWriteBack.cgt.actual)))

(rule
 (deps (source_tree fixtures/lentWriteBack))
 (targets lentWriteBack.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lentWriteBack.exe --package fixtures/lentWriteBack)))

(rule
 (deps (source_tree fixtures/lentWriteBack))
 (targets lentWriteBack.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lentWriteBack.optimized.exe --optimize --package fixtures/lentWriteBack)))

(rule
 (deps (source_tree fixtures/lentWriteBack))
 (targets lentWriteBack.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lentWriteBack.tiered.exe --tiered --package fixtures/lentWriteBack)))

(rule
 (deps (source_tree fixtures/lentWriteBack))
 (targets lentWriteBack.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up lentWriteBack.tier1 --package fixtures/lentWriteBack)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lentWriteBack.checked.out.actual
    (run ./lentWriteBack.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentWriteBack.out lentWriteBack.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lentWriteBack.unchecked.out.actual
    (run ./lentWriteBack.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentWriteBack.out lentWriteBack.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lentWriteBack.optimized.checked.out.actual
    (run ./lentWriteBack.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentWriteBack.out lentWriteBack.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lentWriteBack.optimized.unchecked.out.actual
    (run ./lentWriteBack.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lentWriteBack.out lentWriteBack.optimized.unchecked.out.actual)))

(rule
 (deps lentWriteBack.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lentWriteBack.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lentWriteBack.tiered.checked.out.actual
    (run ./lentWriteBack.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lentWriteBack.out lentWriteBack.tiered.checked.out.actual)))

(rule
 (deps lentWriteBack.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lentWriteBack.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lentWriteBack.tiered.unchecked.out.actual
    (run ./lentWriteBack.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lentWriteBack.out lentWriteBack.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/lightReferences))
 (targets lightReferences.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lightReferences.exe --package fixtures/lightReferences)))

(rule
 (deps (source_tree fixtures/lightReferences))
 (targets lightReferences.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lightReferences.optimized.exe --optimize --package fixtures/lightReferences)))

(rule
 (deps (source_tree fixtures/lightReferences))
 (targets lightReferences.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lightReferences.tiered.exe --tiered --package fixtures/lightReferences)))

(rule
 (deps (source_tree fixtures/lightReferences))
 (targets lightReferences.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up lightReferences.tier1 --package fixtures/lightReferences)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lightReferences.checked.out.actual
    (run ./lightReferences.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lightReferences.out lightReferences.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lightReferences.unchecked.out.actual
    (run ./lightReferences.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lightReferences.out lightReferences.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lightReferences.optimized.checked.out.actual
    (run ./lightReferences.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lightReferences.out lightReferences.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lightReferences.optimized.unchecked.out.actual
    (run ./lightReferences.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lightReferences.out lightReferences.optimized.unchecked.out.actual)))

(rule
 (deps lightReferences.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lightReferences.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lightReferences.tiered.checked.out.actual
    (run ./lightReferences.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lightReferences.out lightReferences.tiered.checked.out.actual)))

(rule
 (deps lightReferences.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lightReferences.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lightReferences.tiered.unchecked.out.actual
    (run ./lightReferences.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lightReferences.out lightReferences.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/listAppend))
 (targets listAppend.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build listAppend.exe --package fixtures/listAppend)))

(rule
 (deps (source_tree fixtures/listAppend))
 (targets listAppend.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build listAppend.optimized.exe --optimize --package fixtures/listAppend)))

(rule
 (deps (source_tree fixtures/listAppend))
 (targets listAppend.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build listAppend.tiered.exe --tiered --package fixtures/listAppend)))

(rule
 (deps (source_tree fixtures/listAppend))
 (targets listAppend.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up listAppend.tier1 --package fixtures/listAppend)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    listAppend.checked.out.actual
    (run ./listAppend.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listAppend.out listAppend.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    listAppend.unchecked.out.actual
    (run ./listAppend.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listAppend.out listAppend.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    listAppend.optimized.checked.out.actual
    (run ./listAppend.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listAppend.out listAppend.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    listAppend.optimized.unchecked.out.actual
    (run ./listAppend.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listAppend.out listAppend.optimized.unchecked.out.actual)))

(rule
 (deps listAppend.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./listAppend.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    listAppend.tiered.checked.out.actual
    (run ./listAppend.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/listAppend.out listAppend.tiered.checked.out.actual)))

(rule
 (deps listAppend.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./listAppend.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    listAppend.tiered.unchecked.out.actual
    (run ./listAppend.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/listAppend.out listAppend.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/listOrders))
 (targets listOrders.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build listOrders.exe --package fixtures/listOrders)))

(rule
 (deps (source_tree fixtures/listOrders))
 (targets listOrders.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build listOrders.optimized.exe --optimize --package fixtures/listOrders)))

(rule
 (deps (source_tree fixtures/listOrders))
 (targets listOrders.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build listOrders.tiered.exe --tiered --package fixtures/listOrders)))

(rule
 (deps (source_tree fixtures/listOrders))
 (targets listOrders.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up listOrders.tier1 --package fixtures/listOrders)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    listOrders.checked.out.actual
    (run ./listOrders.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listOrders.out listOrders.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    listOrders.unchecked.out.actual
    (run ./listOrders.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listOrders.out listOrders.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    listOrders.optimized.checked.out.actual
    (run ./listOrders.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listOrders.out listOrders.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    listOrders.optimized.unchecked.out.actual
    (run ./listOrders.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listOrders.out listOrders.optimized.unchecked.out.actual)))

(rule
 (deps listOrders.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./listOrders.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    listOrders.tiered.checked.out.actual
    (run ./listOrders.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/listOrders.out listOrders.tiered.checked.out.actual)))

(rule
 (deps listOrders.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./listOrders.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    listOrders.tiered.unchecked.out.actual
    (run ./listOrders.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/listOrders.out listOrders.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/listRanges))
 (targets listRanges.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build listRanges.exe --package fixtures/listRanges)))

(rule
 (deps (source_tree fixtures/listRanges))
 (targets listRanges.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build listRanges.optimized.exe --optimize --package fixtures/listRanges)))

(rule
 (deps (source_tree fixtures/listRanges))
 (targets listRanges.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build listRanges.tiered.exe --tiered --package fixtures/listRanges)))

(rule
 (deps (source_tree fixtures/listRanges))
 (targets listRanges.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up listRanges.tier1 --package fixtures/listRanges)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    listRanges.checked.out.actual
    (run ./listRanges.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listRanges.out listRanges.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    listRanges.unchecked.out.actual
    (run ./listRanges.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listRanges.out listRanges.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    listRanges.optimized.checked.out.actual
    (run ./listRanges.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listRanges.out listRanges.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    listRanges.optimized.unchecked.out.actual
    (run ./listRanges.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listRanges.out listRanges.optimized.unchecked.out.actual)))

(rule
 (deps listRanges.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./listRanges.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    listRanges.tiered.checked.out.actual
    (run ./listRanges.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/listRanges.out listRanges.tiered.checked.out.actual)))

(rule
 (deps listRanges.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./listRanges.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    listRanges.tiered.unchecked.out.actual
    (run ./listRanges.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/listRanges.out listRanges.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/listSort))
 (targets listSort.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build listSort.exe --package fixtures/listSort)))

(rule
 (deps (source_tree fixtures/listSort))
 (targets listSort.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build listSort.optimized.exe --optimize --package fixtures/listSort)))

(rule
 (deps (source_tree fixtures/listSort))
 (targets listSort.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build listSort.tiered.exe --tiered --package fixtures/listSort)))

(rule
 (deps (source_tree fixtures/listSort))
 (targets listSort.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up listSort.tier1 --package fixtures/listSort)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    listSort.checked.out.actual
    (run ./listSort.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listSort.out listSort.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    listSort.unchecked.out.actual
    (run ./listSort.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listSort.out listSort.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    listSort.optimized.checked.out.actual
    (run ./listSort.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listSort.out listSort.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    listSort.optimized.unchecked.out.actual
    (run ./listSort.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/listSort.out listSort.optimized.unchecked.out.actual)))

(rule
 (deps listSort.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./listSort.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    listSort.tiered.checked.out.actual
    (run ./listSort.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/listSort.out listSort.tiered.checked.out.actual)))

(rule
 (deps listSort.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./listSort.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    listSort.tiered.unchecked.out.actual
    (run ./listSort.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/listSort.out listSort.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/lists))
 (action
  (with-stdout-to
   lists.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/lists))))

(rule
 (alias runtest)
 (action
  (diff golden/lists.cgt lists.cgt.actual)))

(rule
 (deps (source_tree fixtures/lists))
 (targets lists.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lists.exe --package fixtures/lists)))

(rule
 (deps (source_tree fixtures/lists))
 (targets lists.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lists.optimized.exe --optimize --package fixtures/lists)))

(rule
 (deps (source_tree fixtures/lists))
 (targets lists.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build lists.tiered.exe --tiered --package fixtures/lists)))

(rule
 (deps (source_tree fixtures/lists))
 (targets lists.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up lists.tier1 --package fixtures/lists)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lists.checked.out.actual
    (run ./lists.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lists.out lists.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lists.unchecked.out.actual
    (run ./lists.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lists.out lists.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lists.optimized.checked.out.actual
    (run ./lists.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lists.out lists.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lists.optimized.unchecked.out.actual
    (run ./lists.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/lists.out lists.optimized.unchecked.out.actual)))

(rule
 (deps lists.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lists.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    lists.tiered.checked.out.actual
    (run ./lists.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lists.out lists.tiered.checked.out.actual)))

(rule
 (deps lists.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./lists.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    lists.tiered.unchecked.out.actual
    (run ./lists.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/lists.out lists.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/literalElements))
 (targets literalElements.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build literalElements.exe --package fixtures/literalElements)))

(rule
 (deps (source_tree fixtures/literalElements))
 (targets literalElements.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build literalElements.optimized.exe --optimize --package fixtures/literalElements)))

(rule
 (deps (source_tree fixtures/literalElements))
 (targets literalElements.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build literalElements.tiered.exe --tiered --package fixtures/literalElements)))

(rule
 (deps (source_tree fixtures/literalElements))
 (targets literalElements.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up literalElements.tier1 --package fixtures/literalElements)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    literalElements.checked.out.actual
    (run ./literalElements.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/literalElements.out literalElements.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    literalElements.unchecked.out.actual
    (run ./literalElements.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/literalElements.out literalElements.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    literalElements.optimized.checked.out.actual
    (run ./literalElements.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/literalElements.out literalElements.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    literalElements.optimized.unchecked.out.actual
    (run ./literalElements.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/literalElements.out literalElements.optimized.unchecked.out.actual)))

(rule
 (deps literalElements.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./literalElements.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    literalElements.tiered.checked.out.actual
    (run ./literalElements.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/literalElements.out literalElements.tiered.checked.out.actual)))

(rule
 (deps literalElements.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./literalElements.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    literalElements.tiered.unchecked.out.actual
    (run ./literalElements.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/literalElements.out literalElements.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/literalLists))
 (targets literalLists.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build literalLists.exe --package fixtures/literalLists)))

(rule
 (deps (source_tree fixtures/literalLists))
 (targets literalLists.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build literalLists.optimized.exe --optimize --package fixtures/literalLists)))

(rule
 (deps (source_tree fixtures/literalLists))
 (targets literalLists.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build literalLists.tiered.exe --tiered --package fixtures/literalLists)))

(rule
 (deps (source_tree fixtures/literalLists))
 (targets literalLists.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up literalLists.tier1 --package fixtures/literalLists)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    literalLists.checked.out.actual
    (run ./literalLists.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/literalLists.out literalLists.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    literalLists.unchecked.out.actual
    (run ./literalLists.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/literalLists.out literalLists.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    literalLists.optimized.checked.out.actual
    (run ./literalLists.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/literalLists.out literalLists.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    literalLists.optimized.unchecked.out.actual
    (run ./literalLists.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/literalLists.out literalLists.optimized.unchecked.out.actual)))

(rule
 (deps literalLists.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./literalLists.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    literalLists.tiered.checked.out.actual
    (run ./literalLists.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/literalLists.out literalLists.tiered.checked.out.actual)))

(rule
 (deps literalLists.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./literalLists.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    literalLists.tiered.unchecked.out.actual
    (run ./literalLists.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/literalLists.out literalLists.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/longChain))
 (targets longChain.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build longChain.exe --package fixtures/longChain)))

(rule
 (deps (source_tree fixtures/longChain))
 (targets longChain.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build longChain.optimized.exe --optimize --package fixtures/longChain)))

(rule
 (deps (source_tree fixtures/longChain))
 (targets longChain.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build longChain.tiered.exe --tiered --package fixtures/longChain)))

(rule
 (deps (source_tree fixtures/longChain))
 (targets longChain.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up longChain.tier1 --package fixtures/longChain)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    longChain.checked.out.actual
    (run ./longChain.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/longChain.out longChain.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    longChain.unchecked.out.actual
    (run ./longChain.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/longChain.out longChain.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    longChain.optimized.checked.out.actual
    (run ./longChain.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/longChain.out longChain.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    longChain.optimized.unchecked.out.actual
    (run ./longChain.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/longChain.out longChain.optimized.unchecked.out.actual)))

(rule
 (deps longChain.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./longChain.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    longChain.tiered.checked.out.actual
    (run ./longChain.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/longChain.out longChain.tiered.checked.out.actual)))

(rule
 (deps longChain.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./longChain.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    longChain.tiered.unchecked.out.actual
    (run ./longChain.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/longChain.out longChain.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/mainAbortForwarded))
 (targets mainAbortForwarded.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mainAbortForwarded.exe --package fixtures/mainAbortForwarded)))

(rule
 (deps (source_tree fixtures/mainAbortForwarded))
 (targets mainAbortForwarded.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mainAbortForwarded.optimized.exe --optimize --package fixtures/mainAbortForwarded)))

(rule
 (deps (source_tree fixtures/mainAbortForwarded))
 (targets mainAbortForwarded.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mainAbortForwarded.tiered.exe --tiered --package fixtures/mainAbortForwarded)))

(rule
 (deps (source_tree fixtures/mainAbortForwarded))
 (targets mainAbortForwarded.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up mainAbortForwarded.tier1 --package fixtures/mainAbortForwarded)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    mainAbortForwarded.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAbortForwarded.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortForwarded.out mainAbortForwarded.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    mainAbortForwarded.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAbortForwarded.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortForwarded.out mainAbortForwarded.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    mainAbortForwarded.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAbortForwarded.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortForwarded.out mainAbortForwarded.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    mainAbortForwarded.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAbortForwarded.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortForwarded.out mainAbortForwarded.optimized.unchecked.out.actual)))

(rule
 (deps mainAbortForwarded.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mainAbortForwarded.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    mainAbortForwarded.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAbortForwarded.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortForwarded.out mainAbortForwarded.tiered.checked.out.actual)))

(rule
 (deps mainAbortForwarded.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mainAbortForwarded.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    mainAbortForwarded.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAbortForwarded.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortForwarded.out mainAbortForwarded.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/mainAbortTypeReturns))
 (targets mainAbortTypeReturns.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mainAbortTypeReturns.exe --package fixtures/mainAbortTypeReturns)))

(rule
 (deps (source_tree fixtures/mainAbortTypeReturns))
 (targets mainAbortTypeReturns.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mainAbortTypeReturns.optimized.exe --optimize --package fixtures/mainAbortTypeReturns)))

(rule
 (deps (source_tree fixtures/mainAbortTypeReturns))
 (targets mainAbortTypeReturns.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mainAbortTypeReturns.tiered.exe --tiered --package fixtures/mainAbortTypeReturns)))

(rule
 (deps (source_tree fixtures/mainAbortTypeReturns))
 (targets mainAbortTypeReturns.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up mainAbortTypeReturns.tier1 --package fixtures/mainAbortTypeReturns)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mainAbortTypeReturns.checked.out.actual
    (run ./mainAbortTypeReturns.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortTypeReturns.out mainAbortTypeReturns.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mainAbortTypeReturns.unchecked.out.actual
    (run ./mainAbortTypeReturns.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortTypeReturns.out mainAbortTypeReturns.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mainAbortTypeReturns.optimized.checked.out.actual
    (run ./mainAbortTypeReturns.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortTypeReturns.out mainAbortTypeReturns.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mainAbortTypeReturns.optimized.unchecked.out.actual
    (run ./mainAbortTypeReturns.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortTypeReturns.out mainAbortTypeReturns.optimized.unchecked.out.actual)))

(rule
 (deps mainAbortTypeReturns.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mainAbortTypeReturns.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mainAbortTypeReturns.tiered.checked.out.actual
    (run ./mainAbortTypeReturns.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortTypeReturns.out mainAbortTypeReturns.tiered.checked.out.actual)))

(rule
 (deps mainAbortTypeReturns.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mainAbortTypeReturns.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mainAbortTypeReturns.tiered.unchecked.out.actual
    (run ./mainAbortTypeReturns.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortTypeReturns.out mainAbortTypeReturns.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/mainAborts))
 (targets mainAborts.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mainAborts.exe --package fixtures/mainAborts)))

(rule
 (deps (source_tree fixtures/mainAborts))
 (targets mainAborts.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mainAborts.optimized.exe --optimize --package fixtures/mainAborts)))

(rule
 (deps (source_tree fixtures/mainAborts))
 (targets mainAborts.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mainAborts.tiered.exe --tiered --package fixtures/mainAborts)))

(rule
 (deps (source_tree fixtures/mainAborts))
 (targets mainAborts.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up mainAborts.tier1 --package fixtures/mainAborts)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    mainAborts.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAborts.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAborts.out mainAborts.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    mainAborts.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAborts.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAborts.out mainAborts.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    mainAborts.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAborts.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAborts.out mainAborts.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    mainAborts.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAborts.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAborts.out mainAborts.optimized.unchecked.out.actual)))

(rule
 (deps mainAborts.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mainAborts.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    mainAborts.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAborts.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAborts.out mainAborts.tiered.checked.out.actual)))

(rule
 (deps mainAborts.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mainAborts.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    mainAborts.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAborts.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAborts.out mainAborts.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/mainAbortsEmpty))
 (targets mainAbortsEmpty.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mainAbortsEmpty.exe --package fixtures/mainAbortsEmpty)))

(rule
 (deps (source_tree fixtures/mainAbortsEmpty))
 (targets mainAbortsEmpty.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mainAbortsEmpty.optimized.exe --optimize --package fixtures/mainAbortsEmpty)))

(rule
 (deps (source_tree fixtures/mainAbortsEmpty))
 (targets mainAbortsEmpty.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mainAbortsEmpty.tiered.exe --tiered --package fixtures/mainAbortsEmpty)))

(rule
 (deps (source_tree fixtures/mainAbortsEmpty))
 (targets mainAbortsEmpty.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up mainAbortsEmpty.tier1 --package fixtures/mainAbortsEmpty)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    mainAbortsEmpty.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAbortsEmpty.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortsEmpty.out mainAbortsEmpty.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    mainAbortsEmpty.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAbortsEmpty.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortsEmpty.out mainAbortsEmpty.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    mainAbortsEmpty.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAbortsEmpty.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortsEmpty.out mainAbortsEmpty.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    mainAbortsEmpty.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAbortsEmpty.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortsEmpty.out mainAbortsEmpty.optimized.unchecked.out.actual)))

(rule
 (deps mainAbortsEmpty.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mainAbortsEmpty.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    mainAbortsEmpty.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAbortsEmpty.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortsEmpty.out mainAbortsEmpty.tiered.checked.out.actual)))

(rule
 (deps mainAbortsEmpty.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mainAbortsEmpty.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    mainAbortsEmpty.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mainAbortsEmpty.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/mainAbortsEmpty.out mainAbortsEmpty.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/mapConceptKeys))
 (targets mapConceptKeys.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mapConceptKeys.exe --package fixtures/mapConceptKeys)))

(rule
 (deps (source_tree fixtures/mapConceptKeys))
 (targets mapConceptKeys.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mapConceptKeys.optimized.exe --optimize --package fixtures/mapConceptKeys)))

(rule
 (deps (source_tree fixtures/mapConceptKeys))
 (targets mapConceptKeys.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mapConceptKeys.tiered.exe --tiered --package fixtures/mapConceptKeys)))

(rule
 (deps (source_tree fixtures/mapConceptKeys))
 (targets mapConceptKeys.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up mapConceptKeys.tier1 --package fixtures/mapConceptKeys)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mapConceptKeys.checked.out.actual
    (run ./mapConceptKeys.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapConceptKeys.out mapConceptKeys.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mapConceptKeys.unchecked.out.actual
    (run ./mapConceptKeys.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapConceptKeys.out mapConceptKeys.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mapConceptKeys.optimized.checked.out.actual
    (run ./mapConceptKeys.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapConceptKeys.out mapConceptKeys.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mapConceptKeys.optimized.unchecked.out.actual
    (run ./mapConceptKeys.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapConceptKeys.out mapConceptKeys.optimized.unchecked.out.actual)))

(rule
 (deps mapConceptKeys.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mapConceptKeys.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mapConceptKeys.tiered.checked.out.actual
    (run ./mapConceptKeys.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/mapConceptKeys.out mapConceptKeys.tiered.checked.out.actual)))

(rule
 (deps mapConceptKeys.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mapConceptKeys.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mapConceptKeys.tiered.unchecked.out.actual
    (run ./mapConceptKeys.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/mapConceptKeys.out mapConceptKeys.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/mapEntries))
 (targets mapEntries.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mapEntries.exe --package fixtures/mapEntries)))

(rule
 (deps (source_tree fixtures/mapEntries))
 (targets mapEntries.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mapEntries.optimized.exe --optimize --package fixtures/mapEntries)))

(rule
 (deps (source_tree fixtures/mapEntries))
 (targets mapEntries.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mapEntries.tiered.exe --tiered --package fixtures/mapEntries)))

(rule
 (deps (source_tree fixtures/mapEntries))
 (targets mapEntries.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up mapEntries.tier1 --package fixtures/mapEntries)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mapEntries.checked.out.actual
    (run ./mapEntries.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapEntries.out mapEntries.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mapEntries.unchecked.out.actual
    (run ./mapEntries.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapEntries.out mapEntries.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mapEntries.optimized.checked.out.actual
    (run ./mapEntries.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapEntries.out mapEntries.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mapEntries.optimized.unchecked.out.actual
    (run ./mapEntries.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapEntries.out mapEntries.optimized.unchecked.out.actual)))

(rule
 (deps mapEntries.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mapEntries.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mapEntries.tiered.checked.out.actual
    (run ./mapEntries.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/mapEntries.out mapEntries.tiered.checked.out.actual)))

(rule
 (deps mapEntries.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mapEntries.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mapEntries.tiered.unchecked.out.actual
    (run ./mapEntries.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/mapEntries.out mapEntries.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/mapInPlace))
 (action
  (with-stdout-to
   mapInPlace.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/mapInPlace))))

(rule
 (alias runtest)
 (action
  (diff golden/mapInPlace.cgt mapInPlace.cgt.actual)))

(rule
 (deps (source_tree fixtures/mapInPlace))
 (targets mapInPlace.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mapInPlace.exe --package fixtures/mapInPlace)))

(rule
 (deps (source_tree fixtures/mapInPlace))
 (targets mapInPlace.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mapInPlace.optimized.exe --optimize --package fixtures/mapInPlace)))

(rule
 (deps (source_tree fixtures/mapInPlace))
 (targets mapInPlace.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mapInPlace.tiered.exe --tiered --package fixtures/mapInPlace)))

(rule
 (deps (source_tree fixtures/mapInPlace))
 (targets mapInPlace.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up mapInPlace.tier1 --package fixtures/mapInPlace)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mapInPlace.checked.out.actual
    (run ./mapInPlace.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapInPlace.out mapInPlace.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mapInPlace.unchecked.out.actual
    (run ./mapInPlace.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapInPlace.out mapInPlace.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mapInPlace.optimized.checked.out.actual
    (run ./mapInPlace.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapInPlace.out mapInPlace.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mapInPlace.optimized.unchecked.out.actual
    (run ./mapInPlace.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapInPlace.out mapInPlace.optimized.unchecked.out.actual)))

(rule
 (deps mapInPlace.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mapInPlace.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mapInPlace.tiered.checked.out.actual
    (run ./mapInPlace.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/mapInPlace.out mapInPlace.tiered.checked.out.actual)))

(rule
 (deps mapInPlace.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mapInPlace.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mapInPlace.tiered.unchecked.out.actual
    (run ./mapInPlace.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/mapInPlace.out mapInPlace.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/mapRefValues))
 (targets mapRefValues.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mapRefValues.exe --package fixtures/mapRefValues)))

(rule
 (deps (source_tree fixtures/mapRefValues))
 (targets mapRefValues.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mapRefValues.optimized.exe --optimize --package fixtures/mapRefValues)))

(rule
 (deps (source_tree fixtures/mapRefValues))
 (targets mapRefValues.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mapRefValues.tiered.exe --tiered --package fixtures/mapRefValues)))

(rule
 (deps (source_tree fixtures/mapRefValues))
 (targets mapRefValues.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up mapRefValues.tier1 --package fixtures/mapRefValues)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mapRefValues.checked.out.actual
    (run ./mapRefValues.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapRefValues.out mapRefValues.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mapRefValues.unchecked.out.actual
    (run ./mapRefValues.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapRefValues.out mapRefValues.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mapRefValues.optimized.checked.out.actual
    (run ./mapRefValues.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapRefValues.out mapRefValues.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mapRefValues.optimized.unchecked.out.actual
    (run ./mapRefValues.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mapRefValues.out mapRefValues.optimized.unchecked.out.actual)))

(rule
 (deps mapRefValues.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mapRefValues.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mapRefValues.tiered.checked.out.actual
    (run ./mapRefValues.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/mapRefValues.out mapRefValues.tiered.checked.out.actual)))

(rule
 (deps mapRefValues.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mapRefValues.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mapRefValues.tiered.unchecked.out.actual
    (run ./mapRefValues.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/mapRefValues.out mapRefValues.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/mapStops))
 (targets mapStops.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mapStops.exe --package fixtures/mapStops)))

(rule
 (deps (source_tree fixtures/mapStops))
 (targets mapStops.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mapStops.optimized.exe --optimize --package fixtures/mapStops)))

(rule
 (deps (source_tree fixtures/mapStops))
 (targets mapStops.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mapStops.tiered.exe --tiered --package fixtures/mapStops)))

(rule
 (deps (source_tree fixtures/mapStops))
 (targets mapStops.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up mapStops.tier1 --package fixtures/mapStops)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    mapStops.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mapStops.exe "a" "b"))))))

(rule
 (alias runtest)
 (action
  (diff golden/mapStops.out mapStops.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    mapStops.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mapStops.exe "a" "b"))))))

(rule
 (alias runtest)
 (action
  (diff golden/mapStops.out mapStops.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    mapStops.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mapStops.optimized.exe "a" "b"))))))

(rule
 (alias runtest)
 (action
  (diff golden/mapStops.out mapStops.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    mapStops.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mapStops.optimized.exe "a" "b"))))))

(rule
 (alias runtest)
 (action
  (diff golden/mapStops.out mapStops.optimized.unchecked.out.actual)))

(rule
 (deps mapStops.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mapStops.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    mapStops.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mapStops.tiered.exe "a" "b"))))))))

(rule
 (alias runtest)
 (action
  (diff golden/mapStops.out mapStops.tiered.checked.out.actual)))

(rule
 (deps mapStops.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mapStops.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    mapStops.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./mapStops.tiered.exe "a" "b"))))))))

(rule
 (alias runtest)
 (action
  (diff golden/mapStops.out mapStops.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/math))
 (action
  (with-stdout-to
   math.optimized.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --optimize --package fixtures/math))))

(rule
 (alias runtest)
 (action
  (diff golden/math.optimized.cgt math.optimized.cgt.actual)))

(rule
 (deps (source_tree fixtures/math))
 (targets math.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build math.exe --package fixtures/math)))

(rule
 (deps (source_tree fixtures/math))
 (targets math.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build math.optimized.exe --optimize --package fixtures/math)))

(rule
 (deps (source_tree fixtures/math))
 (targets math.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build math.tiered.exe --tiered --package fixtures/math)))

(rule
 (deps (source_tree fixtures/math))
 (targets math.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up math.tier1 --package fixtures/math)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    math.checked.out.actual
    (run ./math.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/math.out math.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    math.unchecked.out.actual
    (run ./math.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/math.out math.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    math.optimized.checked.out.actual
    (run ./math.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/math.out math.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    math.optimized.unchecked.out.actual
    (run ./math.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/math.out math.optimized.unchecked.out.actual)))

(rule
 (deps math.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./math.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    math.tiered.checked.out.actual
    (run ./math.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/math.out math.tiered.checked.out.actual)))

(rule
 (deps math.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./math.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    math.tiered.unchecked.out.actual
    (run ./math.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/math.out math.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/monotonicClock))
 (action
  (with-stdout-to
   monotonicClock.optimized.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --optimize --package fixtures/monotonicClock))))

(rule
 (alias runtest)
 (action
  (diff golden/monotonicClock.optimized.cgt monotonicClock.optimized.cgt.actual)))

(rule
 (deps (source_tree fixtures/monotonicClock))
 (targets monotonicClock.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build monotonicClock.exe --package fixtures/monotonicClock)))

(rule
 (deps (source_tree fixtures/monotonicClock))
 (targets monotonicClock.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build monotonicClock.optimized.exe --optimize --package fixtures/monotonicClock)))

(rule
 (deps (source_tree fixtures/monotonicClock))
 (targets monotonicClock.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build monotonicClock.tiered.exe --tiered --package fixtures/monotonicClock)))

(rule
 (deps (source_tree fixtures/monotonicClock))
 (targets monotonicClock.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up monotonicClock.tier1 --package fixtures/monotonicClock)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    monotonicClock.checked.out.actual
    (run ./monotonicClock.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/monotonicClock.out monotonicClock.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    monotonicClock.unchecked.out.actual
    (run ./monotonicClock.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/monotonicClock.out monotonicClock.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    monotonicClock.optimized.checked.out.actual
    (run ./monotonicClock.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/monotonicClock.out monotonicClock.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    monotonicClock.optimized.unchecked.out.actual
    (run ./monotonicClock.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/monotonicClock.out monotonicClock.optimized.unchecked.out.actual)))

(rule
 (deps monotonicClock.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./monotonicClock.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    monotonicClock.tiered.checked.out.actual
    (run ./monotonicClock.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/monotonicClock.out monotonicClock.tiered.checked.out.actual)))

(rule
 (deps monotonicClock.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./monotonicClock.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    monotonicClock.tiered.unchecked.out.actual
    (run ./monotonicClock.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/monotonicClock.out monotonicClock.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/mouldConstructors))
 (targets mouldConstructors.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mouldConstructors.exe --package fixtures/mouldConstructors)))

(rule
 (deps (source_tree fixtures/mouldConstructors))
 (targets mouldConstructors.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mouldConstructors.optimized.exe --optimize --package fixtures/mouldConstructors)))

(rule
 (deps (source_tree fixtures/mouldConstructors))
 (targets mouldConstructors.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build mouldConstructors.tiered.exe --tiered --package fixtures/mouldConstructors)))

(rule
 (deps (source_tree fixtures/mouldConstructors))
 (targets mouldConstructors.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up mouldConstructors.tier1 --package fixtures/mouldConstructors)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mouldConstructors.checked.out.actual
    (run ./mouldConstructors.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mouldConstructors.out mouldConstructors.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mouldConstructors.unchecked.out.actual
    (run ./mouldConstructors.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mouldConstructors.out mouldConstructors.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mouldConstructors.optimized.checked.out.actual
    (run ./mouldConstructors.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mouldConstructors.out mouldConstructors.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mouldConstructors.optimized.unchecked.out.actual
    (run ./mouldConstructors.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/mouldConstructors.out mouldConstructors.optimized.unchecked.out.actual)))

(rule
 (deps mouldConstructors.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mouldConstructors.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    mouldConstructors.tiered.checked.out.actual
    (run ./mouldConstructors.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/mouldConstructors.out mouldConstructors.tiered.checked.out.actual)))

(rule
 (deps mouldConstructors.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./mouldConstructors.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    mouldConstructors.tiered.unchecked.out.actual
    (run ./mouldConstructors.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/mouldConstructors.out mouldConstructors.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/movedOut))
 (action
  (with-stdout-to
   movedOut.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/movedOut))))

(rule
 (alias runtest)
 (action
  (diff golden/movedOut.cgt movedOut.cgt.actual)))

(rule
 (deps (source_tree fixtures/movedOut))
 (targets movedOut.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build movedOut.exe --package fixtures/movedOut)))

(rule
 (deps (source_tree fixtures/movedOut))
 (targets movedOut.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build movedOut.optimized.exe --optimize --package fixtures/movedOut)))

(rule
 (deps (source_tree fixtures/movedOut))
 (targets movedOut.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build movedOut.tiered.exe --tiered --package fixtures/movedOut)))

(rule
 (deps (source_tree fixtures/movedOut))
 (targets movedOut.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up movedOut.tier1 --package fixtures/movedOut)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    movedOut.checked.out.actual
    (run ./movedOut.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/movedOut.out movedOut.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    movedOut.unchecked.out.actual
    (run ./movedOut.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/movedOut.out movedOut.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    movedOut.optimized.checked.out.actual
    (run ./movedOut.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/movedOut.out movedOut.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    movedOut.optimized.unchecked.out.actual
    (run ./movedOut.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/movedOut.out movedOut.optimized.unchecked.out.actual)))

(rule
 (deps movedOut.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./movedOut.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    movedOut.tiered.checked.out.actual
    (run ./movedOut.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/movedOut.out movedOut.tiered.checked.out.actual)))

(rule
 (deps movedOut.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./movedOut.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    movedOut.tiered.unchecked.out.actual
    (run ./movedOut.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/movedOut.out movedOut.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/namedGeneric))
 (action
  (with-stdout-to
   namedGeneric.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/namedGeneric))))

(rule
 (alias runtest)
 (action
  (diff golden/namedGeneric.cgt namedGeneric.cgt.actual)))

(rule
 (deps (source_tree fixtures/namedGeneric))
 (targets namedGeneric.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build namedGeneric.exe --package fixtures/namedGeneric)))

(rule
 (deps (source_tree fixtures/namedGeneric))
 (targets namedGeneric.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build namedGeneric.optimized.exe --optimize --package fixtures/namedGeneric)))

(rule
 (deps (source_tree fixtures/namedGeneric))
 (targets namedGeneric.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build namedGeneric.tiered.exe --tiered --package fixtures/namedGeneric)))

(rule
 (deps (source_tree fixtures/namedGeneric))
 (targets namedGeneric.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up namedGeneric.tier1 --package fixtures/namedGeneric)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    namedGeneric.checked.out.actual
    (run ./namedGeneric.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/namedGeneric.out namedGeneric.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    namedGeneric.unchecked.out.actual
    (run ./namedGeneric.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/namedGeneric.out namedGeneric.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    namedGeneric.optimized.checked.out.actual
    (run ./namedGeneric.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/namedGeneric.out namedGeneric.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    namedGeneric.optimized.unchecked.out.actual
    (run ./namedGeneric.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/namedGeneric.out namedGeneric.optimized.unchecked.out.actual)))

(rule
 (deps namedGeneric.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./namedGeneric.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    namedGeneric.tiered.checked.out.actual
    (run ./namedGeneric.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/namedGeneric.out namedGeneric.tiered.checked.out.actual)))

(rule
 (deps namedGeneric.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./namedGeneric.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    namedGeneric.tiered.unchecked.out.actual
    (run ./namedGeneric.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/namedGeneric.out namedGeneric.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/nestedDistinct))
 (targets nestedDistinct.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build nestedDistinct.exe --package fixtures/nestedDistinct)))

(rule
 (deps (source_tree fixtures/nestedDistinct))
 (targets nestedDistinct.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build nestedDistinct.optimized.exe --optimize --package fixtures/nestedDistinct)))

(rule
 (deps (source_tree fixtures/nestedDistinct))
 (targets nestedDistinct.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build nestedDistinct.tiered.exe --tiered --package fixtures/nestedDistinct)))

(rule
 (deps (source_tree fixtures/nestedDistinct))
 (targets nestedDistinct.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up nestedDistinct.tier1 --package fixtures/nestedDistinct)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    nestedDistinct.checked.out.actual
    (run ./nestedDistinct.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/nestedDistinct.out nestedDistinct.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    nestedDistinct.unchecked.out.actual
    (run ./nestedDistinct.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/nestedDistinct.out nestedDistinct.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    nestedDistinct.optimized.checked.out.actual
    (run ./nestedDistinct.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/nestedDistinct.out nestedDistinct.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    nestedDistinct.optimized.unchecked.out.actual
    (run ./nestedDistinct.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/nestedDistinct.out nestedDistinct.optimized.unchecked.out.actual)))

(rule
 (deps nestedDistinct.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./nestedDistinct.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    nestedDistinct.tiered.checked.out.actual
    (run ./nestedDistinct.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/nestedDistinct.out nestedDistinct.tiered.checked.out.actual)))

(rule
 (deps nestedDistinct.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./nestedDistinct.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    nestedDistinct.tiered.unchecked.out.actual
    (run ./nestedDistinct.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/nestedDistinct.out nestedDistinct.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/operators))
 (targets operators.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build operators.exe --package fixtures/operators)))

(rule
 (deps (source_tree fixtures/operators))
 (targets operators.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build operators.optimized.exe --optimize --package fixtures/operators)))

(rule
 (deps (source_tree fixtures/operators))
 (targets operators.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build operators.tiered.exe --tiered --package fixtures/operators)))

(rule
 (deps (source_tree fixtures/operators))
 (targets operators.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up operators.tier1 --package fixtures/operators)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    operators.checked.out.actual
    (run ./operators.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/operators.out operators.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    operators.unchecked.out.actual
    (run ./operators.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/operators.out operators.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    operators.optimized.checked.out.actual
    (run ./operators.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/operators.out operators.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    operators.optimized.unchecked.out.actual
    (run ./operators.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/operators.out operators.optimized.unchecked.out.actual)))

(rule
 (deps operators.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./operators.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    operators.tiered.checked.out.actual
    (run ./operators.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/operators.out operators.tiered.checked.out.actual)))

(rule
 (deps operators.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./operators.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    operators.tiered.unchecked.out.actual
    (run ./operators.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/operators.out operators.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/outcomes))
 (action
  (with-stdout-to
   outcomes.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/outcomes))))

(rule
 (alias runtest)
 (action
  (diff golden/outcomes.cgt outcomes.cgt.actual)))

(rule
 (deps (source_tree fixtures/outcomes))
 (targets outcomes.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build outcomes.exe --package fixtures/outcomes)))

(rule
 (deps (source_tree fixtures/outcomes))
 (targets outcomes.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build outcomes.optimized.exe --optimize --package fixtures/outcomes)))

(rule
 (deps (source_tree fixtures/outcomes))
 (targets outcomes.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build outcomes.tiered.exe --tiered --package fixtures/outcomes)))

(rule
 (deps (source_tree fixtures/outcomes))
 (targets outcomes.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up outcomes.tier1 --package fixtures/outcomes)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    outcomes.checked.out.actual
    (run ./outcomes.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/outcomes.out outcomes.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    outcomes.unchecked.out.actual
    (run ./outcomes.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/outcomes.out outcomes.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    outcomes.optimized.checked.out.actual
    (run ./outcomes.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/outcomes.out outcomes.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    outcomes.optimized.unchecked.out.actual
    (run ./outcomes.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/outcomes.out outcomes.optimized.unchecked.out.actual)))

(rule
 (deps outcomes.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./outcomes.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    outcomes.tiered.checked.out.actual
    (run ./outcomes.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/outcomes.out outcomes.tiered.checked.out.actual)))

(rule
 (deps outcomes.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./outcomes.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    outcomes.tiered.unchecked.out.actual
    (run ./outcomes.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/outcomes.out outcomes.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/owners))
 (action
  (with-stdout-to
   owners.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/owners))))

(rule
 (alias runtest)
 (action
  (diff golden/owners.cgt owners.cgt.actual)))

(rule
 (deps (source_tree fixtures/owners))
 (targets owners.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build owners.exe --package fixtures/owners)))

(rule
 (deps (source_tree fixtures/owners))
 (targets owners.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build owners.optimized.exe --optimize --package fixtures/owners)))

(rule
 (deps (source_tree fixtures/owners))
 (targets owners.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build owners.tiered.exe --tiered --package fixtures/owners)))

(rule
 (deps (source_tree fixtures/owners))
 (targets owners.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up owners.tier1 --package fixtures/owners)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    owners.checked.out.actual
    (run ./owners.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/owners.out owners.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    owners.unchecked.out.actual
    (run ./owners.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/owners.out owners.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    owners.optimized.checked.out.actual
    (run ./owners.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/owners.out owners.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    owners.optimized.unchecked.out.actual
    (run ./owners.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/owners.out owners.optimized.unchecked.out.actual)))

(rule
 (deps owners.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./owners.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    owners.tiered.checked.out.actual
    (run ./owners.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/owners.out owners.tiered.checked.out.actual)))

(rule
 (deps owners.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./owners.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    owners.tiered.unchecked.out.actual
    (run ./owners.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/owners.out owners.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/parseRange))
 (targets parseRange.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build parseRange.exe --package fixtures/parseRange)))

(rule
 (deps (source_tree fixtures/parseRange))
 (targets parseRange.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build parseRange.optimized.exe --optimize --package fixtures/parseRange)))

(rule
 (deps (source_tree fixtures/parseRange))
 (targets parseRange.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build parseRange.tiered.exe --tiered --package fixtures/parseRange)))

(rule
 (deps (source_tree fixtures/parseRange))
 (targets parseRange.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up parseRange.tier1 --package fixtures/parseRange)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    parseRange.checked.out.actual
    (run ./parseRange.exe "row,4.35,-0.125,9007199254740993,1234567890.1234567890,x")))))

(rule
 (alias runtest)
 (action
  (diff golden/parseRange.out parseRange.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    parseRange.unchecked.out.actual
    (run ./parseRange.exe "row,4.35,-0.125,9007199254740993,1234567890.1234567890,x")))))

(rule
 (alias runtest)
 (action
  (diff golden/parseRange.out parseRange.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    parseRange.optimized.checked.out.actual
    (run ./parseRange.optimized.exe "row,4.35,-0.125,9007199254740993,1234567890.1234567890,x")))))

(rule
 (alias runtest)
 (action
  (diff golden/parseRange.out parseRange.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    parseRange.optimized.unchecked.out.actual
    (run ./parseRange.optimized.exe "row,4.35,-0.125,9007199254740993,1234567890.1234567890,x")))))

(rule
 (alias runtest)
 (action
  (diff golden/parseRange.out parseRange.optimized.unchecked.out.actual)))

(rule
 (deps parseRange.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./parseRange.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    parseRange.tiered.checked.out.actual
    (run ./parseRange.tiered.exe "row,4.35,-0.125,9007199254740993,1234567890.1234567890,x")))))))

(rule
 (alias runtest)
 (action
  (diff golden/parseRange.out parseRange.tiered.checked.out.actual)))

(rule
 (deps parseRange.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./parseRange.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    parseRange.tiered.unchecked.out.actual
    (run ./parseRange.tiered.exe "row,4.35,-0.125,9007199254740993,1234567890.1234567890,x")))))))

(rule
 (alias runtest)
 (action
  (diff golden/parseRange.out parseRange.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/peeledEffects))
 (targets peeledEffects.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build peeledEffects.exe --package fixtures/peeledEffects)))

(rule
 (deps (source_tree fixtures/peeledEffects))
 (targets peeledEffects.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build peeledEffects.optimized.exe --optimize --package fixtures/peeledEffects)))

(rule
 (deps (source_tree fixtures/peeledEffects))
 (targets peeledEffects.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build peeledEffects.tiered.exe --tiered --package fixtures/peeledEffects)))

(rule
 (deps (source_tree fixtures/peeledEffects))
 (targets peeledEffects.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up peeledEffects.tier1 --package fixtures/peeledEffects)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    peeledEffects.checked.out.actual
    (run ./peeledEffects.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/peeledEffects.out peeledEffects.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    peeledEffects.unchecked.out.actual
    (run ./peeledEffects.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/peeledEffects.out peeledEffects.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    peeledEffects.optimized.checked.out.actual
    (run ./peeledEffects.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/peeledEffects.out peeledEffects.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    peeledEffects.optimized.unchecked.out.actual
    (run ./peeledEffects.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/peeledEffects.out peeledEffects.optimized.unchecked.out.actual)))

(rule
 (deps peeledEffects.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./peeledEffects.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    peeledEffects.tiered.checked.out.actual
    (run ./peeledEffects.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/peeledEffects.out peeledEffects.tiered.checked.out.actual)))

(rule
 (deps peeledEffects.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./peeledEffects.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    peeledEffects.tiered.unchecked.out.actual
    (run ./peeledEffects.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/peeledEffects.out peeledEffects.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/probed))
 (targets probed.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build probed.exe --package fixtures/probed)))

(rule
 (deps (source_tree fixtures/probed))
 (targets probed.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build probed.optimized.exe --optimize --package fixtures/probed)))

(rule
 (deps (source_tree fixtures/probed))
 (targets probed.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build probed.tiered.exe --tiered --package fixtures/probed)))

(rule
 (deps (source_tree fixtures/probed))
 (targets probed.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up probed.tier1 --package fixtures/probed)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    probed.checked.out.actual
    (run ./probed.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/probed.out probed.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    probed.unchecked.out.actual
    (run ./probed.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/probed.out probed.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    probed.optimized.checked.out.actual
    (run ./probed.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/probed.out probed.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    probed.optimized.unchecked.out.actual
    (run ./probed.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/probed.out probed.optimized.unchecked.out.actual)))

(rule
 (deps probed.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./probed.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    probed.tiered.checked.out.actual
    (run ./probed.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/probed.out probed.tiered.checked.out.actual)))

(rule
 (deps probed.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./probed.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    probed.tiered.unchecked.out.actual
    (run ./probed.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/probed.out probed.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/pushRuns))
 (targets pushRuns.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build pushRuns.exe --package fixtures/pushRuns)))

(rule
 (deps (source_tree fixtures/pushRuns))
 (targets pushRuns.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build pushRuns.optimized.exe --optimize --package fixtures/pushRuns)))

(rule
 (deps (source_tree fixtures/pushRuns))
 (targets pushRuns.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build pushRuns.tiered.exe --tiered --package fixtures/pushRuns)))

(rule
 (deps (source_tree fixtures/pushRuns))
 (targets pushRuns.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up pushRuns.tier1 --package fixtures/pushRuns)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    pushRuns.checked.out.actual
    (run ./pushRuns.exe "3")))))

(rule
 (alias runtest)
 (action
  (diff golden/pushRuns.out pushRuns.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    pushRuns.unchecked.out.actual
    (run ./pushRuns.exe "3")))))

(rule
 (alias runtest)
 (action
  (diff golden/pushRuns.out pushRuns.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    pushRuns.optimized.checked.out.actual
    (run ./pushRuns.optimized.exe "3")))))

(rule
 (alias runtest)
 (action
  (diff golden/pushRuns.out pushRuns.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    pushRuns.optimized.unchecked.out.actual
    (run ./pushRuns.optimized.exe "3")))))

(rule
 (alias runtest)
 (action
  (diff golden/pushRuns.out pushRuns.optimized.unchecked.out.actual)))

(rule
 (deps pushRuns.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./pushRuns.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    pushRuns.tiered.checked.out.actual
    (run ./pushRuns.tiered.exe "3")))))))

(rule
 (alias runtest)
 (action
  (diff golden/pushRuns.out pushRuns.tiered.checked.out.actual)))

(rule
 (deps pushRuns.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./pushRuns.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    pushRuns.tiered.unchecked.out.actual
    (run ./pushRuns.tiered.exe "3")))))))

(rule
 (alias runtest)
 (action
  (diff golden/pushRuns.out pushRuns.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/range))
 (targets range.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build range.exe --package fixtures/range)))

(rule
 (deps (source_tree fixtures/range))
 (targets range.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build range.optimized.exe --optimize --package fixtures/range)))

(rule
 (deps (source_tree fixtures/range))
 (targets range.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build range.tiered.exe --tiered --package fixtures/range)))

(rule
 (deps (source_tree fixtures/range))
 (targets range.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up range.tier1 --package fixtures/range)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    range.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./range.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/range.out range.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    range.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./range.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/range.out range.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    range.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./range.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/range.out range.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    range.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./range.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/range.out range.optimized.unchecked.out.actual)))

(rule
 (deps range.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./range.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    range.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./range.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/range.out range.tiered.checked.out.actual)))

(rule
 (deps range.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./range.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    range.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./range.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/range.out range.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/rangeZero))
 (targets rangeZero.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build rangeZero.exe --package fixtures/rangeZero)))

(rule
 (deps (source_tree fixtures/rangeZero))
 (targets rangeZero.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build rangeZero.optimized.exe --optimize --package fixtures/rangeZero)))

(rule
 (deps (source_tree fixtures/rangeZero))
 (targets rangeZero.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build rangeZero.tiered.exe --tiered --package fixtures/rangeZero)))

(rule
 (deps (source_tree fixtures/rangeZero))
 (targets rangeZero.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up rangeZero.tier1 --package fixtures/rangeZero)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    rangeZero.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./rangeZero.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/rangeZero.out rangeZero.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    rangeZero.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./rangeZero.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/rangeZero.out rangeZero.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    rangeZero.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./rangeZero.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/rangeZero.out rangeZero.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    rangeZero.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./rangeZero.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/rangeZero.out rangeZero.optimized.unchecked.out.actual)))

(rule
 (deps rangeZero.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./rangeZero.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    rangeZero.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./rangeZero.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/rangeZero.out rangeZero.tiered.checked.out.actual)))

(rule
 (deps rangeZero.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./rangeZero.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    rangeZero.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./rangeZero.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/rangeZero.out rangeZero.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/recursion))
 (targets recursion.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build recursion.exe --package fixtures/recursion)))

(rule
 (deps (source_tree fixtures/recursion))
 (targets recursion.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build recursion.optimized.exe --optimize --package fixtures/recursion)))

(rule
 (deps (source_tree fixtures/recursion))
 (targets recursion.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build recursion.tiered.exe --tiered --package fixtures/recursion)))

(rule
 (deps (source_tree fixtures/recursion))
 (targets recursion.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up recursion.tier1 --package fixtures/recursion)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    recursion.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./recursion.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/recursion.out recursion.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    recursion.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./recursion.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/recursion.out recursion.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    recursion.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./recursion.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/recursion.out recursion.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    recursion.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./recursion.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/recursion.out recursion.optimized.unchecked.out.actual)))

(rule
 (deps recursion.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./recursion.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    recursion.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./recursion.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/recursion.out recursion.tiered.checked.out.actual)))

(rule
 (deps recursion.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./recursion.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    recursion.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./recursion.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/recursion.out recursion.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/referenceBinders))
 (targets referenceBinders.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build referenceBinders.exe --package fixtures/referenceBinders)))

(rule
 (deps (source_tree fixtures/referenceBinders))
 (targets referenceBinders.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build referenceBinders.optimized.exe --optimize --package fixtures/referenceBinders)))

(rule
 (deps (source_tree fixtures/referenceBinders))
 (targets referenceBinders.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build referenceBinders.tiered.exe --tiered --package fixtures/referenceBinders)))

(rule
 (deps (source_tree fixtures/referenceBinders))
 (targets referenceBinders.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up referenceBinders.tier1 --package fixtures/referenceBinders)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    referenceBinders.checked.out.actual
    (run ./referenceBinders.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/referenceBinders.out referenceBinders.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    referenceBinders.unchecked.out.actual
    (run ./referenceBinders.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/referenceBinders.out referenceBinders.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    referenceBinders.optimized.checked.out.actual
    (run ./referenceBinders.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/referenceBinders.out referenceBinders.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    referenceBinders.optimized.unchecked.out.actual
    (run ./referenceBinders.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/referenceBinders.out referenceBinders.optimized.unchecked.out.actual)))

(rule
 (deps referenceBinders.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./referenceBinders.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    referenceBinders.tiered.checked.out.actual
    (run ./referenceBinders.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/referenceBinders.out referenceBinders.tiered.checked.out.actual)))

(rule
 (deps referenceBinders.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./referenceBinders.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    referenceBinders.tiered.unchecked.out.actual
    (run ./referenceBinders.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/referenceBinders.out referenceBinders.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/references))
 (action
  (with-stdout-to
   references.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/references))))

(rule
 (alias runtest)
 (action
  (diff golden/references.cgt references.cgt.actual)))

(rule
 (deps (source_tree fixtures/references))
 (targets references.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build references.exe --package fixtures/references)))

(rule
 (deps (source_tree fixtures/references))
 (targets references.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build references.optimized.exe --optimize --package fixtures/references)))

(rule
 (deps (source_tree fixtures/references))
 (targets references.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build references.tiered.exe --tiered --package fixtures/references)))

(rule
 (deps (source_tree fixtures/references))
 (targets references.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up references.tier1 --package fixtures/references)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    references.checked.out.actual
    (run ./references.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/references.out references.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    references.unchecked.out.actual
    (run ./references.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/references.out references.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    references.optimized.checked.out.actual
    (run ./references.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/references.out references.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    references.optimized.unchecked.out.actual
    (run ./references.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/references.out references.optimized.unchecked.out.actual)))

(rule
 (deps references.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./references.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    references.tiered.checked.out.actual
    (run ./references.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/references.out references.tiered.checked.out.actual)))

(rule
 (deps references.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./references.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    references.tiered.unchecked.out.actual
    (run ./references.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/references.out references.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/reflists))
 (targets reflists.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build reflists.exe --package fixtures/reflists)))

(rule
 (deps (source_tree fixtures/reflists))
 (targets reflists.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build reflists.optimized.exe --optimize --package fixtures/reflists)))

(rule
 (deps (source_tree fixtures/reflists))
 (targets reflists.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build reflists.tiered.exe --tiered --package fixtures/reflists)))

(rule
 (deps (source_tree fixtures/reflists))
 (targets reflists.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up reflists.tier1 --package fixtures/reflists)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    reflists.checked.out.actual
    (run ./reflists.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/reflists.out reflists.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    reflists.unchecked.out.actual
    (run ./reflists.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/reflists.out reflists.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    reflists.optimized.checked.out.actual
    (run ./reflists.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/reflists.out reflists.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    reflists.optimized.unchecked.out.actual
    (run ./reflists.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/reflists.out reflists.optimized.unchecked.out.actual)))

(rule
 (deps reflists.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./reflists.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    reflists.tiered.checked.out.actual
    (run ./reflists.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/reflists.out reflists.tiered.checked.out.actual)))

(rule
 (deps reflists.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./reflists.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    reflists.tiered.unchecked.out.actual
    (run ./reflists.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/reflists.out reflists.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/regions))
 (targets regions.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build regions.exe --package fixtures/regions)))

(rule
 (deps (source_tree fixtures/regions))
 (targets regions.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build regions.optimized.exe --optimize --package fixtures/regions)))

(rule
 (deps (source_tree fixtures/regions))
 (targets regions.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build regions.tiered.exe --tiered --package fixtures/regions)))

(rule
 (deps (source_tree fixtures/regions))
 (targets regions.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up regions.tier1 --package fixtures/regions)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    regions.checked.out.actual
    (run ./regions.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/regions.out regions.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    regions.unchecked.out.actual
    (run ./regions.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/regions.out regions.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    regions.optimized.checked.out.actual
    (run ./regions.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/regions.out regions.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    regions.optimized.unchecked.out.actual
    (run ./regions.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/regions.out regions.optimized.unchecked.out.actual)))

(rule
 (deps regions.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./regions.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    regions.tiered.checked.out.actual
    (run ./regions.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/regions.out regions.tiered.checked.out.actual)))

(rule
 (deps regions.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./regions.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    regions.tiered.unchecked.out.actual
    (run ./regions.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/regions.out regions.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/removal))
 (targets removal.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build removal.exe --package fixtures/removal)))

(rule
 (deps (source_tree fixtures/removal))
 (targets removal.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build removal.optimized.exe --optimize --package fixtures/removal)))

(rule
 (deps (source_tree fixtures/removal))
 (targets removal.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build removal.tiered.exe --tiered --package fixtures/removal)))

(rule
 (deps (source_tree fixtures/removal))
 (targets removal.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up removal.tier1 --package fixtures/removal)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    removal.checked.out.actual
    (run ./removal.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/removal.out removal.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    removal.unchecked.out.actual
    (run ./removal.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/removal.out removal.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    removal.optimized.checked.out.actual
    (run ./removal.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/removal.out removal.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    removal.optimized.unchecked.out.actual
    (run ./removal.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/removal.out removal.optimized.unchecked.out.actual)))

(rule
 (deps removal.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./removal.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    removal.tiered.checked.out.actual
    (run ./removal.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/removal.out removal.tiered.checked.out.actual)))

(rule
 (deps removal.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./removal.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    removal.tiered.unchecked.out.actual
    (run ./removal.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/removal.out removal.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/removalFolded))
 (action
  (with-stdout-to
   removalFolded.optimized.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --optimize --package fixtures/removalFolded))))

(rule
 (alias runtest)
 (action
  (diff golden/removalFolded.optimized.cgt removalFolded.optimized.cgt.actual)))

(rule
 (deps (source_tree fixtures/removalFolded))
 (targets removalFolded.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build removalFolded.exe --package fixtures/removalFolded)))

(rule
 (deps (source_tree fixtures/removalFolded))
 (targets removalFolded.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build removalFolded.optimized.exe --optimize --package fixtures/removalFolded)))

(rule
 (deps (source_tree fixtures/removalFolded))
 (targets removalFolded.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build removalFolded.tiered.exe --tiered --package fixtures/removalFolded)))

(rule
 (deps (source_tree fixtures/removalFolded))
 (targets removalFolded.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up removalFolded.tier1 --package fixtures/removalFolded)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    removalFolded.checked.out.actual
    (run ./removalFolded.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/removalFolded.out removalFolded.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    removalFolded.unchecked.out.actual
    (run ./removalFolded.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/removalFolded.out removalFolded.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    removalFolded.optimized.checked.out.actual
    (run ./removalFolded.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/removalFolded.out removalFolded.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    removalFolded.optimized.unchecked.out.actual
    (run ./removalFolded.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/removalFolded.out removalFolded.optimized.unchecked.out.actual)))

(rule
 (deps removalFolded.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./removalFolded.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    removalFolded.tiered.checked.out.actual
    (run ./removalFolded.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/removalFolded.out removalFolded.tiered.checked.out.actual)))

(rule
 (deps removalFolded.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./removalFolded.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    removalFolded.tiered.unchecked.out.actual
    (run ./removalFolded.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/removalFolded.out removalFolded.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/removeRange))
 (targets removeRange.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build removeRange.exe --package fixtures/removeRange)))

(rule
 (deps (source_tree fixtures/removeRange))
 (targets removeRange.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build removeRange.optimized.exe --optimize --package fixtures/removeRange)))

(rule
 (deps (source_tree fixtures/removeRange))
 (targets removeRange.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build removeRange.tiered.exe --tiered --package fixtures/removeRange)))

(rule
 (deps (source_tree fixtures/removeRange))
 (targets removeRange.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up removeRange.tier1 --package fixtures/removeRange)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    removeRange.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./removeRange.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/removeRange.out removeRange.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    removeRange.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./removeRange.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/removeRange.out removeRange.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    removeRange.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./removeRange.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/removeRange.out removeRange.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    removeRange.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./removeRange.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/removeRange.out removeRange.optimized.unchecked.out.actual)))

(rule
 (deps removeRange.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./removeRange.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    removeRange.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./removeRange.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/removeRange.out removeRange.tiered.checked.out.actual)))

(rule
 (deps removeRange.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./removeRange.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    removeRange.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./removeRange.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/removeRange.out removeRange.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/replayed))
 (action
  (with-stdout-to
   replayed.optimized.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --optimize --package fixtures/replayed))))

(rule
 (alias runtest)
 (action
  (diff golden/replayed.optimized.cgt replayed.optimized.cgt.actual)))

(rule
 (deps (source_tree fixtures/replayed))
 (targets replayed.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build replayed.exe --package fixtures/replayed)))

(rule
 (deps (source_tree fixtures/replayed))
 (targets replayed.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build replayed.optimized.exe --optimize --package fixtures/replayed)))

(rule
 (deps (source_tree fixtures/replayed))
 (targets replayed.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build replayed.tiered.exe --tiered --package fixtures/replayed)))

(rule
 (deps (source_tree fixtures/replayed))
 (targets replayed.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up replayed.tier1 --package fixtures/replayed)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    replayed.checked.out.actual
    (run ./replayed.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/replayed.out replayed.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    replayed.unchecked.out.actual
    (run ./replayed.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/replayed.out replayed.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    replayed.optimized.checked.out.actual
    (run ./replayed.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/replayed.out replayed.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    replayed.optimized.unchecked.out.actual
    (run ./replayed.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/replayed.out replayed.optimized.unchecked.out.actual)))

(rule
 (deps replayed.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./replayed.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    replayed.tiered.checked.out.actual
    (run ./replayed.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/replayed.out replayed.tiered.checked.out.actual)))

(rule
 (deps replayed.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./replayed.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    replayed.tiered.unchecked.out.actual
    (run ./replayed.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/replayed.out replayed.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/resolvedReferences))
 (targets resolvedReferences.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build resolvedReferences.exe --package fixtures/resolvedReferences)))

(rule
 (deps (source_tree fixtures/resolvedReferences))
 (targets resolvedReferences.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build resolvedReferences.optimized.exe --optimize --package fixtures/resolvedReferences)))

(rule
 (deps (source_tree fixtures/resolvedReferences))
 (targets resolvedReferences.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build resolvedReferences.tiered.exe --tiered --package fixtures/resolvedReferences)))

(rule
 (deps (source_tree fixtures/resolvedReferences))
 (targets resolvedReferences.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up resolvedReferences.tier1 --package fixtures/resolvedReferences)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    resolvedReferences.checked.out.actual
    (run ./resolvedReferences.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/resolvedReferences.out resolvedReferences.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    resolvedReferences.unchecked.out.actual
    (run ./resolvedReferences.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/resolvedReferences.out resolvedReferences.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    resolvedReferences.optimized.checked.out.actual
    (run ./resolvedReferences.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/resolvedReferences.out resolvedReferences.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    resolvedReferences.optimized.unchecked.out.actual
    (run ./resolvedReferences.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/resolvedReferences.out resolvedReferences.optimized.unchecked.out.actual)))

(rule
 (deps resolvedReferences.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./resolvedReferences.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    resolvedReferences.tiered.checked.out.actual
    (run ./resolvedReferences.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/resolvedReferences.out resolvedReferences.tiered.checked.out.actual)))

(rule
 (deps resolvedReferences.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./resolvedReferences.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    resolvedReferences.tiered.unchecked.out.actual
    (run ./resolvedReferences.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/resolvedReferences.out resolvedReferences.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/runs))
 (action
  (with-stdout-to
   runs.optimized.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --optimize --package fixtures/runs))))

(rule
 (alias runtest)
 (action
  (diff golden/runs.optimized.cgt runs.optimized.cgt.actual)))

(rule
 (deps (source_tree fixtures/runs))
 (targets runs.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build runs.exe --package fixtures/runs)))

(rule
 (deps (source_tree fixtures/runs))
 (targets runs.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build runs.optimized.exe --optimize --package fixtures/runs)))

(rule
 (deps (source_tree fixtures/runs))
 (targets runs.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build runs.tiered.exe --tiered --package fixtures/runs)))

(rule
 (deps (source_tree fixtures/runs))
 (targets runs.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up runs.tier1 --package fixtures/runs)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    runs.checked.out.actual
    (run ./runs.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/runs.out runs.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    runs.unchecked.out.actual
    (run ./runs.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/runs.out runs.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    runs.optimized.checked.out.actual
    (run ./runs.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/runs.out runs.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    runs.optimized.unchecked.out.actual
    (run ./runs.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/runs.out runs.optimized.unchecked.out.actual)))

(rule
 (deps runs.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./runs.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    runs.tiered.checked.out.actual
    (run ./runs.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/runs.out runs.tiered.checked.out.actual)))

(rule
 (deps runs.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./runs.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    runs.tiered.unchecked.out.actual
    (run ./runs.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/runs.out runs.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/scalarTexts))
 (targets scalarTexts.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build scalarTexts.exe --package fixtures/scalarTexts)))

(rule
 (deps (source_tree fixtures/scalarTexts))
 (targets scalarTexts.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build scalarTexts.optimized.exe --optimize --package fixtures/scalarTexts)))

(rule
 (deps (source_tree fixtures/scalarTexts))
 (targets scalarTexts.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build scalarTexts.tiered.exe --tiered --package fixtures/scalarTexts)))

(rule
 (deps (source_tree fixtures/scalarTexts))
 (targets scalarTexts.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up scalarTexts.tier1 --package fixtures/scalarTexts)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    scalarTexts.checked.out.actual
    (run ./scalarTexts.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/scalarTexts.out scalarTexts.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    scalarTexts.unchecked.out.actual
    (run ./scalarTexts.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/scalarTexts.out scalarTexts.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    scalarTexts.optimized.checked.out.actual
    (run ./scalarTexts.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/scalarTexts.out scalarTexts.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    scalarTexts.optimized.unchecked.out.actual
    (run ./scalarTexts.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/scalarTexts.out scalarTexts.optimized.unchecked.out.actual)))

(rule
 (deps scalarTexts.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./scalarTexts.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    scalarTexts.tiered.checked.out.actual
    (run ./scalarTexts.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/scalarTexts.out scalarTexts.tiered.checked.out.actual)))

(rule
 (deps scalarTexts.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./scalarTexts.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    scalarTexts.tiered.unchecked.out.actual
    (run ./scalarTexts.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/scalarTexts.out scalarTexts.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/scalars))
 (action
  (with-stdout-to
   scalars.optimized.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --optimize --package fixtures/scalars))))

(rule
 (alias runtest)
 (action
  (diff golden/scalars.optimized.cgt scalars.optimized.cgt.actual)))

(rule
 (deps (source_tree fixtures/scalars))
 (targets scalars.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build scalars.exe --package fixtures/scalars)))

(rule
 (deps (source_tree fixtures/scalars))
 (targets scalars.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build scalars.optimized.exe --optimize --package fixtures/scalars)))

(rule
 (deps (source_tree fixtures/scalars))
 (targets scalars.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build scalars.tiered.exe --tiered --package fixtures/scalars)))

(rule
 (deps (source_tree fixtures/scalars))
 (targets scalars.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up scalars.tier1 --package fixtures/scalars)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    scalars.checked.out.actual
    (run ./scalars.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/scalars.out scalars.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    scalars.unchecked.out.actual
    (run ./scalars.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/scalars.out scalars.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    scalars.optimized.checked.out.actual
    (run ./scalars.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/scalars.out scalars.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    scalars.optimized.unchecked.out.actual
    (run ./scalars.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/scalars.out scalars.optimized.unchecked.out.actual)))

(rule
 (deps scalars.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./scalars.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    scalars.tiered.checked.out.actual
    (run ./scalars.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/scalars.out scalars.tiered.checked.out.actual)))

(rule
 (deps scalars.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./scalars.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    scalars.tiered.unchecked.out.actual
    (run ./scalars.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/scalars.out scalars.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/settled))
 (action
  (with-stdout-to
   settled.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/settled))))

(rule
 (alias runtest)
 (action
  (diff golden/settled.cgt settled.cgt.actual)))

(rule
 (deps (source_tree fixtures/settled))
 (targets settled.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build settled.exe --package fixtures/settled)))

(rule
 (deps (source_tree fixtures/settled))
 (targets settled.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build settled.optimized.exe --optimize --package fixtures/settled)))

(rule
 (deps (source_tree fixtures/settled))
 (targets settled.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build settled.tiered.exe --tiered --package fixtures/settled)))

(rule
 (deps (source_tree fixtures/settled))
 (targets settled.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up settled.tier1 --package fixtures/settled)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    settled.checked.out.actual
    (run ./settled.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/settled.out settled.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    settled.unchecked.out.actual
    (run ./settled.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/settled.out settled.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    settled.optimized.checked.out.actual
    (run ./settled.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/settled.out settled.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    settled.optimized.unchecked.out.actual
    (run ./settled.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/settled.out settled.optimized.unchecked.out.actual)))

(rule
 (deps settled.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./settled.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    settled.tiered.checked.out.actual
    (run ./settled.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/settled.out settled.tiered.checked.out.actual)))

(rule
 (deps settled.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./settled.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    settled.tiered.unchecked.out.actual
    (run ./settled.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/settled.out settled.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/shapes))
 (action
  (with-stdout-to
   shapes.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/shapes))))

(rule
 (alias runtest)
 (action
  (diff golden/shapes.cgt shapes.cgt.actual)))

(rule
 (deps (source_tree fixtures/shapes))
 (targets shapes.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build shapes.exe --package fixtures/shapes)))

(rule
 (deps (source_tree fixtures/shapes))
 (targets shapes.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build shapes.optimized.exe --optimize --package fixtures/shapes)))

(rule
 (deps (source_tree fixtures/shapes))
 (targets shapes.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build shapes.tiered.exe --tiered --package fixtures/shapes)))

(rule
 (deps (source_tree fixtures/shapes))
 (targets shapes.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up shapes.tier1 --package fixtures/shapes)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    shapes.checked.out.actual
    (run ./shapes.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/shapes.out shapes.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    shapes.unchecked.out.actual
    (run ./shapes.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/shapes.out shapes.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    shapes.optimized.checked.out.actual
    (run ./shapes.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/shapes.out shapes.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    shapes.optimized.unchecked.out.actual
    (run ./shapes.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/shapes.out shapes.optimized.unchecked.out.actual)))

(rule
 (deps shapes.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./shapes.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    shapes.tiered.checked.out.actual
    (run ./shapes.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/shapes.out shapes.tiered.checked.out.actual)))

(rule
 (deps shapes.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./shapes.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    shapes.tiered.unchecked.out.actual
    (run ./shapes.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/shapes.out shapes.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/sortByRange))
 (targets sortByRange.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build sortByRange.exe --package fixtures/sortByRange)))

(rule
 (deps (source_tree fixtures/sortByRange))
 (targets sortByRange.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build sortByRange.optimized.exe --optimize --package fixtures/sortByRange)))

(rule
 (deps (source_tree fixtures/sortByRange))
 (targets sortByRange.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build sortByRange.tiered.exe --tiered --package fixtures/sortByRange)))

(rule
 (deps (source_tree fixtures/sortByRange))
 (targets sortByRange.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up sortByRange.tier1 --package fixtures/sortByRange)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    sortByRange.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./sortByRange.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/sortByRange.out sortByRange.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    sortByRange.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./sortByRange.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/sortByRange.out sortByRange.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    sortByRange.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./sortByRange.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/sortByRange.out sortByRange.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    sortByRange.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./sortByRange.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/sortByRange.out sortByRange.optimized.unchecked.out.actual)))

(rule
 (deps sortByRange.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./sortByRange.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    sortByRange.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./sortByRange.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/sortByRange.out sortByRange.tiered.checked.out.actual)))

(rule
 (deps sortByRange.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./sortByRange.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    sortByRange.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./sortByRange.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/sortByRange.out sortByRange.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/spawnGrouping))
 (action
  (with-stdout-to
   spawnGrouping.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/spawnGrouping))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnGrouping.cgt spawnGrouping.cgt.actual)))

(rule
 (deps (source_tree fixtures/spawnGrouping))
 (targets spawnGrouping.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build spawnGrouping.exe --package fixtures/spawnGrouping)))

(rule
 (deps (source_tree fixtures/spawnGrouping))
 (targets spawnGrouping.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build spawnGrouping.optimized.exe --optimize --package fixtures/spawnGrouping)))

(rule
 (deps (source_tree fixtures/spawnGrouping))
 (targets spawnGrouping.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build spawnGrouping.tiered.exe --tiered --package fixtures/spawnGrouping)))

(rule
 (deps (source_tree fixtures/spawnGrouping))
 (targets spawnGrouping.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up spawnGrouping.tier1 --package fixtures/spawnGrouping)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    spawnGrouping.checked.out.actual
    (run ./spawnGrouping.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnGrouping.out spawnGrouping.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    spawnGrouping.unchecked.out.actual
    (run ./spawnGrouping.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnGrouping.out spawnGrouping.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    spawnGrouping.optimized.checked.out.actual
    (run ./spawnGrouping.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnGrouping.out spawnGrouping.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    spawnGrouping.optimized.unchecked.out.actual
    (run ./spawnGrouping.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnGrouping.out spawnGrouping.optimized.unchecked.out.actual)))

(rule
 (deps spawnGrouping.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./spawnGrouping.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    spawnGrouping.tiered.checked.out.actual
    (run ./spawnGrouping.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnGrouping.out spawnGrouping.tiered.checked.out.actual)))

(rule
 (deps spawnGrouping.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./spawnGrouping.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    spawnGrouping.tiered.unchecked.out.actual
    (run ./spawnGrouping.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnGrouping.out spawnGrouping.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/spawnSubjects))
 (action
  (with-stdout-to
   spawnSubjects.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/spawnSubjects))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnSubjects.cgt spawnSubjects.cgt.actual)))

(rule
 (deps (source_tree fixtures/spawnSubjects))
 (targets spawnSubjects.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build spawnSubjects.exe --package fixtures/spawnSubjects)))

(rule
 (deps (source_tree fixtures/spawnSubjects))
 (targets spawnSubjects.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build spawnSubjects.optimized.exe --optimize --package fixtures/spawnSubjects)))

(rule
 (deps (source_tree fixtures/spawnSubjects))
 (targets spawnSubjects.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build spawnSubjects.tiered.exe --tiered --package fixtures/spawnSubjects)))

(rule
 (deps (source_tree fixtures/spawnSubjects))
 (targets spawnSubjects.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up spawnSubjects.tier1 --package fixtures/spawnSubjects)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    spawnSubjects.checked.out.actual
    (run ./spawnSubjects.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnSubjects.out spawnSubjects.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    spawnSubjects.unchecked.out.actual
    (run ./spawnSubjects.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnSubjects.out spawnSubjects.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    spawnSubjects.optimized.checked.out.actual
    (run ./spawnSubjects.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnSubjects.out spawnSubjects.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    spawnSubjects.optimized.unchecked.out.actual
    (run ./spawnSubjects.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnSubjects.out spawnSubjects.optimized.unchecked.out.actual)))

(rule
 (deps spawnSubjects.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./spawnSubjects.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    spawnSubjects.tiered.checked.out.actual
    (run ./spawnSubjects.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnSubjects.out spawnSubjects.tiered.checked.out.actual)))

(rule
 (deps spawnSubjects.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./spawnSubjects.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    spawnSubjects.tiered.unchecked.out.actual
    (run ./spawnSubjects.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnSubjects.out spawnSubjects.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/spawned))
 (action
  (with-stdout-to
   spawned.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/spawned))))

(rule
 (alias runtest)
 (action
  (diff golden/spawned.cgt spawned.cgt.actual)))

(rule
 (deps (source_tree fixtures/spawned))
 (targets spawned.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build spawned.exe --package fixtures/spawned)))

(rule
 (deps (source_tree fixtures/spawned))
 (targets spawned.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build spawned.optimized.exe --optimize --package fixtures/spawned)))

(rule
 (deps (source_tree fixtures/spawned))
 (targets spawned.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build spawned.tiered.exe --tiered --package fixtures/spawned)))

(rule
 (deps (source_tree fixtures/spawned))
 (targets spawned.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up spawned.tier1 --package fixtures/spawned)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    spawned.checked.out.actual
    (run ./spawned.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawned.out spawned.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    spawned.unchecked.out.actual
    (run ./spawned.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawned.out spawned.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    spawned.optimized.checked.out.actual
    (run ./spawned.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawned.out spawned.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    spawned.optimized.unchecked.out.actual
    (run ./spawned.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawned.out spawned.optimized.unchecked.out.actual)))

(rule
 (deps spawned.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./spawned.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    spawned.tiered.checked.out.actual
    (run ./spawned.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/spawned.out spawned.tiered.checked.out.actual)))

(rule
 (deps spawned.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./spawned.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    spawned.tiered.unchecked.out.actual
    (run ./spawned.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/spawned.out spawned.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/spawnedFrames))
 (targets spawnedFrames.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build spawnedFrames.exe "--spawned-fixed-region" "2097152" --package fixtures/spawnedFrames)))

(rule
 (deps (source_tree fixtures/spawnedFrames))
 (targets spawnedFrames.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build spawnedFrames.optimized.exe --optimize "--spawned-fixed-region" "2097152" --package fixtures/spawnedFrames)))

(rule
 (deps (source_tree fixtures/spawnedFrames))
 (targets spawnedFrames.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build spawnedFrames.tiered.exe --tiered "--spawned-fixed-region" "2097152" --package fixtures/spawnedFrames)))

(rule
 (deps (source_tree fixtures/spawnedFrames))
 (targets spawnedFrames.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up spawnedFrames.tier1 "--spawned-fixed-region" "2097152" --package fixtures/spawnedFrames)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    spawnedFrames.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./spawnedFrames.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnedFrames.out spawnedFrames.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    spawnedFrames.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./spawnedFrames.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnedFrames.out spawnedFrames.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    spawnedFrames.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./spawnedFrames.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnedFrames.out spawnedFrames.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    spawnedFrames.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./spawnedFrames.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnedFrames.out spawnedFrames.optimized.unchecked.out.actual)))

(rule
 (deps spawnedFrames.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./spawnedFrames.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    spawnedFrames.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./spawnedFrames.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnedFrames.out spawnedFrames.tiered.checked.out.actual)))

(rule
 (deps spawnedFrames.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./spawnedFrames.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    spawnedFrames.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./spawnedFrames.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/spawnedFrames.out spawnedFrames.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/spawns))
 (action
  (with-stdout-to
   spawns.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/spawns))))

(rule
 (alias runtest)
 (action
  (diff golden/spawns.cgt spawns.cgt.actual)))

(rule
 (deps (source_tree fixtures/spawns))
 (targets spawns.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build spawns.exe --package fixtures/spawns)))

(rule
 (deps (source_tree fixtures/spawns))
 (targets spawns.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build spawns.optimized.exe --optimize --package fixtures/spawns)))

(rule
 (deps (source_tree fixtures/spawns))
 (targets spawns.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build spawns.tiered.exe --tiered --package fixtures/spawns)))

(rule
 (deps (source_tree fixtures/spawns))
 (targets spawns.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up spawns.tier1 --package fixtures/spawns)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    spawns.checked.out.actual
    (run ./spawns.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawns.out spawns.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    spawns.unchecked.out.actual
    (run ./spawns.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawns.out spawns.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    spawns.optimized.checked.out.actual
    (run ./spawns.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawns.out spawns.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    spawns.optimized.unchecked.out.actual
    (run ./spawns.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/spawns.out spawns.optimized.unchecked.out.actual)))

(rule
 (deps spawns.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./spawns.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    spawns.tiered.checked.out.actual
    (run ./spawns.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/spawns.out spawns.tiered.checked.out.actual)))

(rule
 (deps spawns.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./spawns.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    spawns.tiered.unchecked.out.actual
    (run ./spawns.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/spawns.out spawns.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/stackPop))
 (targets stackPop.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build stackPop.exe --package fixtures/stackPop)))

(rule
 (deps (source_tree fixtures/stackPop))
 (targets stackPop.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build stackPop.optimized.exe --optimize --package fixtures/stackPop)))

(rule
 (deps (source_tree fixtures/stackPop))
 (targets stackPop.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build stackPop.tiered.exe --tiered --package fixtures/stackPop)))

(rule
 (deps (source_tree fixtures/stackPop))
 (targets stackPop.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up stackPop.tier1 --package fixtures/stackPop)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    stackPop.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackPop.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackPop.out stackPop.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    stackPop.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackPop.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackPop.out stackPop.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    stackPop.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackPop.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackPop.out stackPop.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    stackPop.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackPop.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackPop.out stackPop.optimized.unchecked.out.actual)))

(rule
 (deps stackPop.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./stackPop.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    stackPop.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackPop.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackPop.out stackPop.tiered.checked.out.actual)))

(rule
 (deps stackPop.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./stackPop.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    stackPop.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackPop.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackPop.out stackPop.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/stackPush))
 (targets stackPush.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build stackPush.exe --package fixtures/stackPush)))

(rule
 (deps (source_tree fixtures/stackPush))
 (targets stackPush.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build stackPush.optimized.exe --optimize --package fixtures/stackPush)))

(rule
 (deps (source_tree fixtures/stackPush))
 (targets stackPush.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build stackPush.tiered.exe --tiered --package fixtures/stackPush)))

(rule
 (deps (source_tree fixtures/stackPush))
 (targets stackPush.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up stackPush.tier1 --package fixtures/stackPush)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    stackPush.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackPush.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackPush.out stackPush.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    stackPush.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackPush.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackPush.out stackPush.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    stackPush.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackPush.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackPush.out stackPush.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    stackPush.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackPush.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackPush.out stackPush.optimized.unchecked.out.actual)))

(rule
 (deps stackPush.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./stackPush.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    stackPush.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackPush.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackPush.out stackPush.tiered.checked.out.actual)))

(rule
 (deps stackPush.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./stackPush.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    stackPush.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackPush.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackPush.out stackPush.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/stackShrink))
 (targets stackShrink.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build stackShrink.exe --package fixtures/stackShrink)))

(rule
 (deps (source_tree fixtures/stackShrink))
 (targets stackShrink.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build stackShrink.optimized.exe --optimize --package fixtures/stackShrink)))

(rule
 (deps (source_tree fixtures/stackShrink))
 (targets stackShrink.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build stackShrink.tiered.exe --tiered --package fixtures/stackShrink)))

(rule
 (deps (source_tree fixtures/stackShrink))
 (targets stackShrink.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up stackShrink.tier1 --package fixtures/stackShrink)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    stackShrink.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackShrink.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackShrink.out stackShrink.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    stackShrink.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackShrink.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackShrink.out stackShrink.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    stackShrink.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackShrink.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackShrink.out stackShrink.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    stackShrink.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackShrink.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackShrink.out stackShrink.optimized.unchecked.out.actual)))

(rule
 (deps stackShrink.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./stackShrink.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    stackShrink.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackShrink.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackShrink.out stackShrink.tiered.checked.out.actual)))

(rule
 (deps stackShrink.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./stackShrink.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    stackShrink.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./stackShrink.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/stackShrink.out stackShrink.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/stringArrays))
 (targets stringArrays.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build stringArrays.exe --package fixtures/stringArrays)))

(rule
 (deps (source_tree fixtures/stringArrays))
 (targets stringArrays.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build stringArrays.optimized.exe --optimize --package fixtures/stringArrays)))

(rule
 (deps (source_tree fixtures/stringArrays))
 (targets stringArrays.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build stringArrays.tiered.exe --tiered --package fixtures/stringArrays)))

(rule
 (deps (source_tree fixtures/stringArrays))
 (targets stringArrays.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up stringArrays.tier1 --package fixtures/stringArrays)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    stringArrays.checked.out.actual
    (run ./stringArrays.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/stringArrays.out stringArrays.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    stringArrays.unchecked.out.actual
    (run ./stringArrays.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/stringArrays.out stringArrays.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    stringArrays.optimized.checked.out.actual
    (run ./stringArrays.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/stringArrays.out stringArrays.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    stringArrays.optimized.unchecked.out.actual
    (run ./stringArrays.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/stringArrays.out stringArrays.optimized.unchecked.out.actual)))

(rule
 (deps stringArrays.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./stringArrays.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    stringArrays.tiered.checked.out.actual
    (run ./stringArrays.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/stringArrays.out stringArrays.tiered.checked.out.actual)))

(rule
 (deps stringArrays.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./stringArrays.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    stringArrays.tiered.unchecked.out.actual
    (run ./stringArrays.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/stringArrays.out stringArrays.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/texts))
 (action
  (with-stdout-to
   texts.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/texts))))

(rule
 (alias runtest)
 (action
  (diff golden/texts.cgt texts.cgt.actual)))

(rule
 (deps (source_tree fixtures/texts))
 (targets texts.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build texts.exe --package fixtures/texts)))

(rule
 (deps (source_tree fixtures/texts))
 (targets texts.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build texts.optimized.exe --optimize --package fixtures/texts)))

(rule
 (deps (source_tree fixtures/texts))
 (targets texts.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build texts.tiered.exe --tiered --package fixtures/texts)))

(rule
 (deps (source_tree fixtures/texts))
 (targets texts.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up texts.tier1 --package fixtures/texts)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    texts.checked.out.actual
    (run ./texts.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/texts.out texts.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    texts.unchecked.out.actual
    (run ./texts.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/texts.out texts.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    texts.optimized.checked.out.actual
    (run ./texts.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/texts.out texts.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    texts.optimized.unchecked.out.actual
    (run ./texts.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/texts.out texts.optimized.unchecked.out.actual)))

(rule
 (deps texts.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./texts.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    texts.tiered.checked.out.actual
    (run ./texts.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/texts.out texts.tiered.checked.out.actual)))

(rule
 (deps texts.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./texts.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    texts.tiered.unchecked.out.actual
    (run ./texts.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/texts.out texts.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/typeOperands))
 (targets typeOperands.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build typeOperands.exe --package fixtures/typeOperands)))

(rule
 (deps (source_tree fixtures/typeOperands))
 (targets typeOperands.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build typeOperands.optimized.exe --optimize --package fixtures/typeOperands)))

(rule
 (deps (source_tree fixtures/typeOperands))
 (targets typeOperands.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build typeOperands.tiered.exe --tiered --package fixtures/typeOperands)))

(rule
 (deps (source_tree fixtures/typeOperands))
 (targets typeOperands.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up typeOperands.tier1 --package fixtures/typeOperands)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    typeOperands.checked.out.actual
    (run ./typeOperands.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/typeOperands.out typeOperands.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    typeOperands.unchecked.out.actual
    (run ./typeOperands.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/typeOperands.out typeOperands.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    typeOperands.optimized.checked.out.actual
    (run ./typeOperands.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/typeOperands.out typeOperands.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    typeOperands.optimized.unchecked.out.actual
    (run ./typeOperands.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/typeOperands.out typeOperands.optimized.unchecked.out.actual)))

(rule
 (deps typeOperands.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./typeOperands.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    typeOperands.tiered.checked.out.actual
    (run ./typeOperands.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/typeOperands.out typeOperands.tiered.checked.out.actual)))

(rule
 (deps typeOperands.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./typeOperands.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    typeOperands.tiered.unchecked.out.actual
    (run ./typeOperands.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/typeOperands.out typeOperands.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/typeValues))
 (action
  (with-stdout-to
   typeValues.cgt.actual
   (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/typeValues))))

(rule
 (alias runtest)
 (action
  (diff golden/typeValues.cgt typeValues.cgt.actual)))

(rule
 (deps (source_tree fixtures/typeValues))
 (targets typeValues.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build typeValues.exe --package fixtures/typeValues)))

(rule
 (deps (source_tree fixtures/typeValues))
 (targets typeValues.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build typeValues.optimized.exe --optimize --package fixtures/typeValues)))

(rule
 (deps (source_tree fixtures/typeValues))
 (targets typeValues.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build typeValues.tiered.exe --tiered --package fixtures/typeValues)))

(rule
 (deps (source_tree fixtures/typeValues))
 (targets typeValues.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up typeValues.tier1 --package fixtures/typeValues)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    typeValues.checked.out.actual
    (run ./typeValues.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/typeValues.out typeValues.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    typeValues.unchecked.out.actual
    (run ./typeValues.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/typeValues.out typeValues.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    typeValues.optimized.checked.out.actual
    (run ./typeValues.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/typeValues.out typeValues.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    typeValues.optimized.unchecked.out.actual
    (run ./typeValues.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/typeValues.out typeValues.optimized.unchecked.out.actual)))

(rule
 (deps typeValues.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./typeValues.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    typeValues.tiered.checked.out.actual
    (run ./typeValues.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/typeValues.out typeValues.tiered.checked.out.actual)))

(rule
 (deps typeValues.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./typeValues.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    typeValues.tiered.unchecked.out.actual
    (run ./typeValues.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/typeValues.out typeValues.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/veiledValues))
 (targets veiledValues.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build veiledValues.exe --package fixtures/veiledValues)))

(rule
 (deps (source_tree fixtures/veiledValues))
 (targets veiledValues.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build veiledValues.optimized.exe --optimize --package fixtures/veiledValues)))

(rule
 (deps (source_tree fixtures/veiledValues))
 (targets veiledValues.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build veiledValues.tiered.exe --tiered --package fixtures/veiledValues)))

(rule
 (deps (source_tree fixtures/veiledValues))
 (targets veiledValues.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up veiledValues.tier1 --package fixtures/veiledValues)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    veiledValues.checked.out.actual
    (run ./veiledValues.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/veiledValues.out veiledValues.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    veiledValues.unchecked.out.actual
    (run ./veiledValues.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/veiledValues.out veiledValues.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    veiledValues.optimized.checked.out.actual
    (run ./veiledValues.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/veiledValues.out veiledValues.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    veiledValues.optimized.unchecked.out.actual
    (run ./veiledValues.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/veiledValues.out veiledValues.optimized.unchecked.out.actual)))

(rule
 (deps veiledValues.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./veiledValues.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    veiledValues.tiered.checked.out.actual
    (run ./veiledValues.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/veiledValues.out veiledValues.tiered.checked.out.actual)))

(rule
 (deps veiledValues.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./veiledValues.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    veiledValues.tiered.unchecked.out.actual
    (run ./veiledValues.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/veiledValues.out veiledValues.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/waits))
 (targets waits.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build waits.exe --package fixtures/waits)))

(rule
 (deps (source_tree fixtures/waits))
 (targets waits.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build waits.optimized.exe --optimize --package fixtures/waits)))

(rule
 (deps (source_tree fixtures/waits))
 (targets waits.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build waits.tiered.exe --tiered --package fixtures/waits)))

(rule
 (deps (source_tree fixtures/waits))
 (targets waits.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up waits.tier1 --package fixtures/waits)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    waits.checked.out.actual
    (run ./waits.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/waits.out waits.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    waits.unchecked.out.actual
    (run ./waits.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/waits.out waits.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    waits.optimized.checked.out.actual
    (run ./waits.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/waits.out waits.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    waits.optimized.unchecked.out.actual
    (run ./waits.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/waits.out waits.optimized.unchecked.out.actual)))

(rule
 (deps waits.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./waits.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    waits.tiered.checked.out.actual
    (run ./waits.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/waits.out waits.tiered.checked.out.actual)))

(rule
 (deps waits.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./waits.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    waits.tiered.unchecked.out.actual
    (run ./waits.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/waits.out waits.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/walks))
 (targets walks.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build walks.exe --package fixtures/walks)))

(rule
 (deps (source_tree fixtures/walks))
 (targets walks.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build walks.optimized.exe --optimize --package fixtures/walks)))

(rule
 (deps (source_tree fixtures/walks))
 (targets walks.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build walks.tiered.exe --tiered --package fixtures/walks)))

(rule
 (deps (source_tree fixtures/walks))
 (targets walks.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up walks.tier1 --package fixtures/walks)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    walks.checked.out.actual
    (run ./walks.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/walks.out walks.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    walks.unchecked.out.actual
    (run ./walks.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/walks.out walks.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    walks.optimized.checked.out.actual
    (run ./walks.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/walks.out walks.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    walks.optimized.unchecked.out.actual
    (run ./walks.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/walks.out walks.optimized.unchecked.out.actual)))

(rule
 (deps walks.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./walks.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    walks.tiered.checked.out.actual
    (run ./walks.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/walks.out walks.tiered.checked.out.actual)))

(rule
 (deps walks.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./walks.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    walks.tiered.unchecked.out.actual
    (run ./walks.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/walks.out walks.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/wideFrames))
 (targets wideFrames.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build wideFrames.exe "--fixed-region" "2097152" --package fixtures/wideFrames)))

(rule
 (deps (source_tree fixtures/wideFrames))
 (targets wideFrames.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build wideFrames.optimized.exe --optimize "--fixed-region" "2097152" --package fixtures/wideFrames)))

(rule
 (deps (source_tree fixtures/wideFrames))
 (targets wideFrames.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build wideFrames.tiered.exe --tiered "--fixed-region" "2097152" --package fixtures/wideFrames)))

(rule
 (deps (source_tree fixtures/wideFrames))
 (targets wideFrames.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up wideFrames.tier1 "--fixed-region" "2097152" --package fixtures/wideFrames)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    wideFrames.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./wideFrames.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/wideFrames.out wideFrames.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    wideFrames.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./wideFrames.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/wideFrames.out wideFrames.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    wideFrames.optimized.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./wideFrames.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/wideFrames.out wideFrames.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    wideFrames.optimized.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./wideFrames.optimized.exe))))))

(rule
 (alias runtest)
 (action
  (diff golden/wideFrames.out wideFrames.optimized.unchecked.out.actual)))

(rule
 (deps wideFrames.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./wideFrames.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-outputs-to
    wideFrames.tiered.checked.out.actual
    (with-accepted-exit-codes
     1
     (run ./wideFrames.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/wideFrames.out wideFrames.tiered.checked.out.actual)))

(rule
 (deps wideFrames.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./wideFrames.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-outputs-to
    wideFrames.tiered.unchecked.out.actual
    (with-accepted-exit-codes
     1
     (run ./wideFrames.tiered.exe))))))))

(rule
 (alias runtest)
 (action
  (diff golden/wideFrames.out wideFrames.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/wideSum))
 (targets wideSum.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build wideSum.exe --package fixtures/wideSum)))

(rule
 (deps (source_tree fixtures/wideSum))
 (targets wideSum.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build wideSum.optimized.exe --optimize --package fixtures/wideSum)))

(rule
 (deps (source_tree fixtures/wideSum))
 (targets wideSum.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build wideSum.tiered.exe --tiered --package fixtures/wideSum)))

(rule
 (deps (source_tree fixtures/wideSum))
 (targets wideSum.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up wideSum.tier1 --package fixtures/wideSum)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    wideSum.checked.out.actual
    (run ./wideSum.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/wideSum.out wideSum.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    wideSum.unchecked.out.actual
    (run ./wideSum.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/wideSum.out wideSum.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    wideSum.optimized.checked.out.actual
    (run ./wideSum.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/wideSum.out wideSum.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    wideSum.optimized.unchecked.out.actual
    (run ./wideSum.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/wideSum.out wideSum.optimized.unchecked.out.actual)))

(rule
 (deps wideSum.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./wideSum.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    wideSum.tiered.checked.out.actual
    (run ./wideSum.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/wideSum.out wideSum.tiered.checked.out.actual)))

(rule
 (deps wideSum.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./wideSum.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    wideSum.tiered.unchecked.out.actual
    (run ./wideSum.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/wideSum.out wideSum.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/workerPools))
 (targets workerPools.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build workerPools.exe --package fixtures/workerPools)))

(rule
 (deps (source_tree fixtures/workerPools))
 (targets workerPools.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build workerPools.optimized.exe --optimize --package fixtures/workerPools)))

(rule
 (deps (source_tree fixtures/workerPools))
 (targets workerPools.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build workerPools.tiered.exe --tiered --package fixtures/workerPools)))

(rule
 (deps (source_tree fixtures/workerPools))
 (targets workerPools.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up workerPools.tier1 --package fixtures/workerPools)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    workerPools.checked.out.actual
    (run ./workerPools.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/workerPools.out workerPools.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    workerPools.unchecked.out.actual
    (run ./workerPools.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/workerPools.out workerPools.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    workerPools.optimized.checked.out.actual
    (run ./workerPools.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/workerPools.out workerPools.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    workerPools.optimized.unchecked.out.actual
    (run ./workerPools.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/workerPools.out workerPools.optimized.unchecked.out.actual)))

(rule
 (deps workerPools.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./workerPools.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    workerPools.tiered.checked.out.actual
    (run ./workerPools.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/workerPools.out workerPools.tiered.checked.out.actual)))

(rule
 (deps workerPools.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./workerPools.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    workerPools.tiered.unchecked.out.actual
    (run ./workerPools.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/workerPools.out workerPools.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/workers))
 (targets workers.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build workers.exe --package fixtures/workers)))

(rule
 (deps (source_tree fixtures/workers))
 (targets workers.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build workers.optimized.exe --optimize --package fixtures/workers)))

(rule
 (deps (source_tree fixtures/workers))
 (targets workers.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build workers.tiered.exe --tiered --package fixtures/workers)))

(rule
 (deps (source_tree fixtures/workers))
 (targets workers.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up workers.tier1 --package fixtures/workers)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    workers.checked.out.actual
    (run ./workers.exe "1000")))))

(rule
 (alias runtest)
 (action
  (diff golden/workers.out workers.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    workers.unchecked.out.actual
    (run ./workers.exe "1000")))))

(rule
 (alias runtest)
 (action
  (diff golden/workers.out workers.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    workers.optimized.checked.out.actual
    (run ./workers.optimized.exe "1000")))))

(rule
 (alias runtest)
 (action
  (diff golden/workers.out workers.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    workers.optimized.unchecked.out.actual
    (run ./workers.optimized.exe "1000")))))

(rule
 (alias runtest)
 (action
  (diff golden/workers.out workers.optimized.unchecked.out.actual)))

(rule
 (deps workers.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./workers.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    workers.tiered.checked.out.actual
    (run ./workers.tiered.exe "1000")))))))

(rule
 (alias runtest)
 (action
  (diff golden/workers.out workers.tiered.checked.out.actual)))

(rule
 (deps workers.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./workers.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    workers.tiered.unchecked.out.actual
    (run ./workers.tiered.exe "1000")))))))

(rule
 (alias runtest)
 (action
  (diff golden/workers.out workers.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/wrapperForms))
 (targets wrapperForms.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build wrapperForms.exe --package fixtures/wrapperForms)))

(rule
 (deps (source_tree fixtures/wrapperForms))
 (targets wrapperForms.optimized.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build wrapperForms.optimized.exe --optimize --package fixtures/wrapperForms)))

(rule
 (deps (source_tree fixtures/wrapperForms))
 (targets wrapperForms.tiered.exe)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --build wrapperForms.tiered.exe --tiered --package fixtures/wrapperForms)))

(rule
 (deps (source_tree fixtures/wrapperForms))
 (targets wrapperForms.tier1)
 (action
  (run %{exe:../../bin/zanec/zanec.exe} --tier-up wrapperForms.tier1 --package fixtures/wrapperForms)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    wrapperForms.checked.out.actual
    (run ./wrapperForms.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/wrapperForms.out wrapperForms.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    wrapperForms.unchecked.out.actual
    (run ./wrapperForms.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/wrapperForms.out wrapperForms.unchecked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    wrapperForms.optimized.checked.out.actual
    (run ./wrapperForms.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/wrapperForms.out wrapperForms.optimized.checked.out.actual)))

(rule
 (action
  (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    wrapperForms.optimized.unchecked.out.actual
    (run ./wrapperForms.optimized.exe)))))

(rule
 (alias runtest)
 (action
  (diff golden/wrapperForms.out wrapperForms.optimized.unchecked.out.actual)))

(rule
 (deps wrapperForms.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./wrapperForms.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   1
   (with-stdout-to
    wrapperForms.tiered.checked.out.actual
    (run ./wrapperForms.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/wrapperForms.out wrapperForms.tiered.checked.out.actual)))

(rule
 (deps wrapperForms.tier1)
 (action
  (setenv
   ZANE_TIER_UP
   ./wrapperForms.tier1
   (setenv
    ZANE_TIER_WAIT
    1
    (setenv
   ZANE_CHECK
   0
   (with-stdout-to
    wrapperForms.tiered.unchecked.out.actual
    (run ./wrapperForms.tiered.exe)))))))

(rule
 (alias runtest)
 (action
  (diff golden/wrapperForms.out wrapperForms.tiered.unchecked.out.actual)))

(rule
 (deps (source_tree fixtures/reject/appendOwners))
 (action
  (with-stderr-to
   reject.appendOwners.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/reject/appendOwners)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.appendOwners.err reject.appendOwners.err.actual)))

(rule
 (deps (source_tree fixtures/reject/beyondLimit))
 (action
  (with-stderr-to
   reject.beyondLimit.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/reject/beyondLimit)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.beyondLimit.err reject.beyondLimit.err.actual)))

(rule
 (deps (source_tree fixtures/reject/beyondLimitField))
 (action
  (with-stderr-to
   reject.beyondLimitField.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/reject/beyondLimitField)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.beyondLimitField.err reject.beyondLimitField.err.actual)))

(rule
 (deps (source_tree fixtures/reject/comptimeRefused))
 (action
  (with-stderr-to
   reject.comptimeRefused.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/reject/comptimeRefused)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.comptimeRefused.err reject.comptimeRefused.err.actual)))

(rule
 (deps (source_tree fixtures/reject/hugeArray))
 (action
  (with-stderr-to
   reject.hugeArray.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/reject/hugeArray)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.hugeArray.err reject.hugeArray.err.actual)))

(rule
 (deps (source_tree fixtures/reject/literalRange))
 (action
  (with-stderr-to
   reject.literalRange.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/reject/literalRange)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.literalRange.err reject.literalRange.err.actual)))

(rule
 (deps (source_tree fixtures/reject/nestedArray))
 (action
  (with-stderr-to
   reject.nestedArray.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/reject/nestedArray)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.nestedArray.err reject.nestedArray.err.actual)))

(rule
 (deps (source_tree fixtures/reject/rangeFloats))
 (action
  (with-stderr-to
   reject.rangeFloats.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/reject/rangeFloats)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.rangeFloats.err reject.rangeFloats.err.actual)))

(rule
 (deps (source_tree fixtures/reject/refusedInBlock))
 (action
  (with-stderr-to
   reject.refusedInBlock.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/reject/refusedInBlock)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.refusedInBlock.err reject.refusedInBlock.err.actual)))

(rule
 (deps (source_tree fixtures/reject/refusedInInstance))
 (action
  (with-stderr-to
   reject.refusedInInstance.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/reject/refusedInInstance)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.refusedInInstance.err reject.refusedInInstance.err.actual)))

(rule
 (deps (source_tree fixtures/reject/refusedInLambda))
 (action
  (with-stderr-to
   reject.refusedInLambda.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/reject/refusedInLambda)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.refusedInLambda.err reject.refusedInLambda.err.actual)))

(rule
 (deps (source_tree fixtures/reject/sortFloats))
 (action
  (with-stderr-to
   reject.sortFloats.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/reject/sortFloats)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.sortFloats.err reject.sortFloats.err.actual)))

(rule
 (deps (source_tree fixtures/reject/textOfInts))
 (action
  (with-stderr-to
   reject.textOfInts.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/reject/textOfInts)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.textOfInts.err reject.textOfInts.err.actual)))

(rule
 (deps (source_tree fixtures/reject/unitFuture))
 (action
  (with-stderr-to
   reject.unitFuture.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/reject/unitFuture)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.unitFuture.err reject.unitFuture.err.actual)))

(rule
 (deps (source_tree fixtures/reject/valueFlow))
 (action
  (with-stderr-to
   reject.valueFlow.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --cgt --package fixtures/reject/valueFlow)))))

(rule
 (alias runtest)
 (action
  (diff golden/reject.valueFlow.err reject.valueFlow.err.actual)))

