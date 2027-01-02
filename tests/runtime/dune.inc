; Written by tests/gen/gen_rules.ml. Promote a change with `dune promote`.

(rule
 (deps accesses.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets accesses.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o accesses.exe accesses.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   accesses.out.actual
   (run ./accesses.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/accesses.out accesses.out.actual)))

(rule
 (deps arenas.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets arenas.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o arenas.exe arenas.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   arenas.out.actual
   (run ./arenas.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/arenas.out arenas.out.actual)))

(rule
 (deps blocks.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets blocks.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o blocks.exe blocks.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   blocks.out.actual
   (run ./blocks.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/blocks.out blocks.out.actual)))

(rule
 (deps cycles.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets cycles.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o cycles.exe cycles.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   cycles.out.actual
   (run ./cycles.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/cycles.out cycles.out.actual)))

(rule
 (deps faults.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets faults.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o faults.exe faults.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   faults.out.actual
   (run ./faults.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/faults.out faults.out.actual)))

(rule
 (deps filesystem.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets filesystem.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o filesystem.exe filesystem.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   filesystem.out.actual
   (run ./filesystem.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/filesystem.out filesystem.out.actual)))

(rule
 (deps growth.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets growth.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o growth.exe growth.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   growth.out.actual
   (run ./growth.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/growth.out growth.out.actual)))

(rule
 (deps long_lists.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets long_lists.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -DZANE_FRAME_REFS -pthread -I ../../runtime -o long_lists.exe long_lists.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   long_lists.out.actual
   (run ./long_lists.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/long_lists.out long_lists.out.actual)))

(rule
 (deps numbers.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets numbers.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o numbers.exe numbers.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   numbers.out.actual
   (run ./numbers.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/numbers.out numbers.out.actual)))

(rule
 (deps output.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets output.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o output.exe output.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   output.out.actual
   (run ./output.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/output.out output.out.actual)))

(rule
 (deps scalar_lists.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets scalar_lists.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o scalar_lists.exe scalar_lists.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   scalar_lists.out.actual
   (run ./scalar_lists.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/scalar_lists.out scalar_lists.out.actual)))

(rule
 (deps spares.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets spares.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o spares.exe spares.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   spares.out.actual
   (run ./spares.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/spares.out spares.out.actual)))

(rule
 (deps spawns.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets spawns.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o spawns.exe spawns.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   spawns.out.actual
   (run ./spawns.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/spawns.out spawns.out.actual)))

(rule
 (deps texts.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets texts.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o texts.exe texts.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   texts.out.actual
   (run ./texts.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/texts.out texts.out.actual)))

(rule
 (deps turns.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets turns.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o turns.exe turns.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   turns.out.actual
   (run ./turns.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/turns.out turns.out.actual)))

(rule
 (deps unaligned.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets unaligned.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -fsanitize=alignment -fsanitize-trap=alignment -pthread -I ../../runtime -o unaligned.exe unaligned.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   unaligned.out.actual
   (run ./unaligned.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/unaligned.out unaligned.out.actual)))

(rule
 (deps waits.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets waits.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o waits.exe waits.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   waits.out.actual
   (run ./waits.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/waits.out waits.out.actual)))

(rule
 (deps work.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets work.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o work.exe work.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   work.out.actual
   (run ./work.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/work.out work.out.actual)))

(rule
 (deps workers.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets workers.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o workers.exe workers.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   workers.out.actual
   (run ./workers.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/workers.out workers.out.actual)))

(rule
 (deps writeback.c walks.h scopes.h system.h ../../runtime/zane.h ../../runtime/zane_abi.h ../../runtime/zane_internal.h ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)
 (targets writeback.exe)
 (action
  (run %{exe:../gen/host_cc.exe} -std=c11 -Wall -Wextra -Werror -O2 -pthread -I ../../runtime -o writeback.exe writeback.c
   ../../runtime/main.c ../../runtime/arena.c ../../runtime/region.c ../../runtime/ryu.c ../../runtime/block.c ../../runtime/value.c ../../runtime/list.c ../../runtime/slot.c ../../runtime/handle.c ../../runtime/spawn.c ../../runtime/workers.c ../../runtime/snapshot.c ../../runtime/held.c ../../runtime/access.c ../../runtime/files.c ../../runtime/tier.c ../../runtime/system.c)))

(rule
 (action
  (with-stdout-to
   writeback.out.actual
   (run ./writeback.exe))))

(rule
 (alias runtest)
 (action
  (diff golden/writeback.out writeback.out.actual)))

