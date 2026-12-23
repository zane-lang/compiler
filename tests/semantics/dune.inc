; Written by tests/gen/gen_rules.ml. Promote a change with `dune promote`.

(rule
 (deps (source_tree fixtures/typing/accept))
 (action
  (with-stdout-to
   typing.accept.decls.actual
   (run %{exe:../../bin/zanec/zanec.exe} --decls --package fixtures/typing/accept/app --package fixtures/typing/accept/shapes))))

(rule
 (alias runtest)
 (action
  (diff golden/typing.accept.decls typing.accept.decls.actual)))

(rule
 (deps (source_tree fixtures/typing/accept))
 (action
  (with-stdout-to
   typing.accept.tst.actual
   (run %{exe:../../bin/zanec/zanec.exe} --tst --package fixtures/typing/accept/app --package fixtures/typing/accept/shapes))))

(rule
 (alias runtest)
 (action
  (diff golden/typing.accept.tst typing.accept.tst.actual)))

(rule
 (deps (source_tree fixtures/typing/accept))
 (action
  (with-stdout-to
   typing.accept.tst.spans.actual
   (run %{exe:../../tools/inspect/span_dump.exe} --tst --package fixtures/typing/accept/app --package fixtures/typing/accept/shapes))))

(rule
 (alias runtest)
 (action
  (diff golden/typing.accept.tst.spans typing.accept.tst.spans.actual)))

(rule
 (deps (source_tree fixtures/typing/exiting))
 (action
  (with-stderr-to
   typing.exiting.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/typing/exiting/exiting)))))

(rule
 (alias runtest)
 (action
  (diff golden/typing.exiting.err typing.exiting.err.actual)))

(rule
 (deps (source_tree fixtures/typing/exportCycle))
 (action
  (with-stderr-to
   typing.exportCycle.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/typing/exportCycle/plugin --package fixtures/typing/exportCycle/synth)))))

(rule
 (alias runtest)
 (action
  (diff golden/typing.exportCycle.err typing.exportCycle.err.actual)))

(rule
 (deps (source_tree fixtures/typing/exports))
 (action
  (with-stderr-to
   typing.exports.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/typing/exports/app --package fixtures/typing/exports/lib)))))

(rule
 (alias runtest)
 (action
  (diff golden/typing.exports.err typing.exports.err.actual)))

(rule
 (deps (source_tree fixtures/typing/packageDuplicate))
 (action
  (with-stderr-to
   typing.packageDuplicate.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/typing/packageDuplicate/app --package fixtures/typing/packageDuplicate/twice)))))

(rule
 (alias runtest)
 (action
  (diff golden/typing.packageDuplicate.err typing.packageDuplicate.err.actual)))

(rule
 (deps (source_tree fixtures/typing/packageHeaders))
 (action
  (with-stderr-to
   typing.packageHeaders.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/typing/packageHeaders/app --package fixtures/typing/packageHeaders/hdr --package fixtures/typing/packageHeaders/spaced)))))

(rule
 (alias runtest)
 (action
  (diff golden/typing.packageHeaders.err typing.packageHeaders.err.actual)))

(rule
 (deps (source_tree fixtures/typing/packageInstances))
 (action
  (with-stderr-to
   typing.packageInstances.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/typing/packageInstances/app --package fixtures/typing/packageInstances/bad --package fixtures/typing/packageInstances/clap --package fixtures/typing/packageInstances/cyclea --package fixtures/typing/packageInstances/cycleb --package fixtures/typing/packageInstances/good --package fixtures/typing/packageInstances/nums --package fixtures/typing/packageInstances/plain --package fixtures/typing/packageInstances/selfish --package fixtures/typing/packageInstances/shadowed)))))

(rule
 (alias runtest)
 (action
  (diff golden/typing.packageInstances.err typing.packageInstances.err.actual)))

(rule
 (deps (source_tree fixtures/typing/packageRoot))
 (action
  (with-stderr-to
   typing.packageRoot.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/typing/packageRoot/app)))))

(rule
 (alias runtest)
 (action
  (diff golden/typing.packageRoot.err typing.packageRoot.err.actual)))

(rule
 (deps (source_tree fixtures/typing/packageTemplates))
 (action
  (with-stderr-to
   typing.packageTemplates.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/typing/packageTemplates/app --package fixtures/typing/packageTemplates/inner --package fixtures/typing/packageTemplates/loose --package fixtures/typing/packageTemplates/outer --package fixtures/typing/packageTemplates/pairs --package fixtures/typing/packageTemplates/shared --package fixtures/typing/packageTemplates/synth)))))

(rule
 (alias runtest)
 (action
  (diff golden/typing.packageTemplates.err typing.packageTemplates.err.actual)))

(rule
 (deps (source_tree fixtures/typing/reject))
 (action
  (with-stderr-to
   typing.reject.err.actual
   (with-accepted-exit-codes
    1
    (run %{exe:../../bin/zanec/zanec.exe} --check --package fixtures/typing/reject/bad --package fixtures/typing/reject/lib)))))

(rule
 (alias runtest)
 (action
  (diff golden/typing.reject.err typing.reject.err.actual)))

