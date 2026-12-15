└── program:
    ├── packages[0] > package:
    │   ├── name: app
    │   ├── decls[0] > verb:
    │   │   ├── signature: @primitives$I64 summed(@primitives$I64) #1
    │   │   ├── params[0]: count #1 : @primitives$I64
    │   │   ├── body[0] > let:
    │   │   │   ├── local: tally #2 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 0 : @concepts$Int
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #93
    │   │   │   ├── args[0]: count #1 : @primitives$I64
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: pass #3 : @primitives$I64
    │   │   │       └── body[0] > assign:
    │   │   │           ├── target: tally #2 : @primitives$I64
    │   │   │           └── value > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: @operators$add
    │   │   │               ├── args[0]: tally #2 : @primitives$I64
    │   │   │               └── args[1]: pass #3 : @primitives$I64
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #93
    │   │   │   ├── args[0]: count #1 : @primitives$I64
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: pass #4 : @primitives$I64
    │   │   │       └── body[0] > assign:
    │   │   │           ├── target: tally #2 : @primitives$I64
    │   │   │           └── value > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: @operators$add
    │   │   │               ├── args[0]: tally #2 : @primitives$I64
    │   │   │               └── args[1]: pass #4 : @primitives$I64
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #93
    │   │   │   ├── args[0]: count #1 : @primitives$I64
    │   │   │   └── args[1] > block[0] > assign:
    │   │   │       ├── target: tally #2 : @primitives$I64
    │   │   │       └── value > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0]: tally #2 : @primitives$I64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   └── body[4] > return: tally #2 : @primitives$I64
    │   ├── decls[1] > type:
    │   │   ├── name: Lamp #2
    │   │   ├── kind: reference
    │   │   └── struct[0]: watts : @primitives$I64
    │   ├── decls[2] > verb:
    │   │   ├── signature: Lamp(@primitives$I64) #3
    │   │   ├── params[0]: watts #5 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Lamp
    │   │       └── fields[0] > field:
    │   │           ├── name: watts (slot 0)
    │   │           └── value: watts #5 : @primitives$I64
    │   ├── decls[3] > verb:
    │   │   ├── signature: @primitives$Unit each(&@primitives$ListRef[T], @concepts$Block[T]) #4
    │   │   └── body: checked per instance
    │   ├── decls[4] > verb:
    │   │   ├── signature: @primitives$I64 lit() #5
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: lamps #6 : @primitives$ListRef[app$Lamp]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[app$Lamp]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Lamp
    │   │   │       └── args[0]: type app$Lamp : Type
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Lamp
    │   │   │   ├── args[0]: lamps #6 : @primitives$ListRef[app$Lamp]
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: app$Lamp
    │   │   │       ├── ctor: Lamp #3
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 40 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: total #7 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 0 : @concepts$Int
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: each #4 with T = app$Lamp
    │   │   │   ├── args[0]: lamps #6 : @primitives$ListRef[app$Lamp]
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: lamp #8 : app$Lamp
    │   │   │       └── body[0] > assign:
    │   │   │           ├── target: total #7 : @primitives$I64
    │   │   │           └── value > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: @operators$add
    │   │   │               ├── args[0]: total #7 : @primitives$I64
    │   │   │               └── args[1] > field:
    │   │   │                   ├── type: @primitives$I64
    │   │   │                   ├── target: lamp #8 : app$Lamp
    │   │   │                   └── field: watts (slot 0)
    │   │   ├── body[4] > let:
    │   │   │   ├── local: views #9 : @primitives$ListRef[&app$Lamp]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[&app$Lamp]
    │   │   │       ├── ctor: @primitives$ListRef with T = &app$Lamp
    │   │   │       └── args[0]: type &app$Lamp : Type
    │   │   ├── body[5] > let:
    │   │   │   ├── local: desk #10 : app$Lamp
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Lamp
    │   │   │       ├── ctor: Lamp #3
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 60 : @concepts$Int
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = &app$Lamp
    │   │   │   ├── args[0]: views #9 : @primitives$ListRef[&app$Lamp]
    │   │   │   └── args[1]: desk #10 : app$Lamp
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: each #4 with T = &app$Lamp
    │   │   │   ├── args[0]: views #9 : @primitives$ListRef[&app$Lamp]
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: view #11 : &app$Lamp
    │   │   │       └── body[0] > assign:
    │   │   │           ├── target: total #7 : @primitives$I64
    │   │   │           └── value > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: @operators$add
    │   │   │               ├── args[0]: total #7 : @primitives$I64
    │   │   │               └── args[1] > field:
    │   │   │                   ├── type: @primitives$I64
    │   │   │                   ├── target: view #11 : &app$Lamp
    │   │   │                   └── field: watts (slot 0)
    │   │   └── body[8] > return: total #7 : @primitives$I64
    │   ├── decls[5] > verb:
    │   │   ├── signature: &app$Lamp brightest(&@primitives$ListRef[&app$Lamp], &app$Lamp) #6
    │   │   ├── params[0]: views #12 : &@primitives$ListRef[&app$Lamp]
    │   │   ├── params[1]: fallback #13 : &app$Lamp
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: each #4 with T = &app$Lamp
    │   │   │   ├── args[0]: views #12 : &@primitives$ListRef[&app$Lamp]
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: view #14 : &app$Lamp
    │   │   │       └── body[0] > return: view #14 : &app$Lamp
    │   │   └── body[1] > return: fallback #13 : &app$Lamp
    │   ├── decls[6] > verb:
    │   │   ├── signature: @primitives$I64 passedOn(@primitives$I64) #7
    │   │   ├── params[0]: n #15 : @primitives$I64
    │   │   └── body[0] > return: n #15 : @primitives$I64
    │   ├── decls[7] > verb:
    │   │   ├── signature: @primitives$I64 tallied() #8
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: total #16 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 0 : @concepts$Int
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 3 : @concepts$Int
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: step #17 : @primitives$I64
    │   │   │       └── body[0] > assign:
    │   │   │           ├── target: total #16 : @primitives$I64
    │   │   │           └── value > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: @operators$add
    │   │   │               ├── args[0]: total #16 : @primitives$I64
    │   │   │               └── args[1]: step #17 : @primitives$I64
    │   │   └── body[2] > return > comptime:
    │   │       ├── type: @primitives$I64
    │   │       └── call > call:
    │   │           ├── type: @primitives$I64
    │   │           ├── callee: passedOn #7
    │   │           └── args[0]: total #16 : @primitives$I64
    │   ├── decls[8] > type:
    │   │   ├── name: Gauge #13
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[9] > verb:
    │   │   ├── signature: Gauge(@primitives$I64) #14
    │   │   ├── params[0]: level #18 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Gauge
    │   │       └── fields[0] > field:
    │   │           ├── name: level (slot 0)
    │   │           └── value: level #18 : @primitives$I64
    │   ├── decls[10] > type:
    │   │   ├── name: Crate #15
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[11] > verb:
    │   │   ├── signature: Crate(^T) #16
    │   │   └── body: checked per instance
    │   ├── decls[12] > type:
    │   │   ├── name: Slot #17
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[13] > verb:
    │   │   ├── signature: Slot(T) #18
    │   │   └── body: checked per instance
    │   ├── decls[14] > type:
    │   │   ├── name: Pointer #19
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[15] > verb:
    │   │   ├── signature: Pointer(&T) #20
    │   │   └── body: checked per instance
    │   ├── decls[16] > verb:
    │   │   ├── signature: ^app$Crate[T] packed(^T) #21
    │   │   └── body: checked per instance
    │   ├── decls[17] > verb:
    │   │   ├── signature: app$Slot[T] slotted(T) #22
    │   │   └── body: checked per instance
    │   ├── decls[18] > verb:
    │   │   ├── signature: @primitives$I64 touched(&T) #23
    │   │   └── body: checked per instance
    │   ├── decls[19] > verb:
    │   │   ├── signature: ^app$Crate[T] widened(T) #24
    │   │   └── body: checked per instance
    │   ├── decls[20] > verb:
    │   │   ├── signature: @primitives$I64 forwarded(&T) #25
    │   │   └── body: checked per instance
    │   ├── decls[21] > verb:
    │   │   ├── signature: @primitives$I64 anywhere(&T) #26
    │   │   └── body: checked per instance
    │   ├── decls[22] > verb:
    │   │   ├── signature: @primitives$I64 counted(T) #27
    │   │   └── body: checked per instance
    │   ├── decls[23] > verb:
    │   │   ├── signature: @primitives$I64 weighed(this S) #28
    │   │   └── body: checked per instance
    │   ├── decls[24] > verb:
    │   │   ├── signature: @primitives$Unit kinds() #29
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: gauge #19 : app$Gauge
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Gauge
    │   │   │       ├── ctor: Gauge #14
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: a #20 : ^app$Crate[app$Gauge]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Crate[app$Gauge]
    │   │   │       ├── callee: packed #21 with T = app$Gauge
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Gauge
    │   │   │           ├── ctor: Gauge #14
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: b #21 : ^app$Crate[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Crate[@primitives$I64]
    │   │   │       ├── callee: packed #21 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: c #22 : app$Slot[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Slot[@primitives$I64]
    │   │   │       ├── callee: slotted #22 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: d #23 : app$Pointer[app$Gauge]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pointer[app$Gauge]
    │   │   │       ├── ctor: Pointer #20 with T = app$Gauge
    │   │   │       └── args[0]: gauge #19 : app$Gauge
    │   │   ├── body[5] > let:
    │   │   │   ├── local: e #24 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: touched #23 with T = app$Gauge
    │   │   │       └── args[0]: gauge #19 : app$Gauge
    │   │   ├── body[6] > let:
    │   │   │   ├── local: f #25 : ^app$Crate[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Crate[@primitives$I64]
    │   │   │       ├── callee: widened #24 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[7] > let:
    │   │   │   ├── local: g #26 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: forwarded #25 with T = app$Gauge
    │   │   │       └── args[0]: gauge #19 : app$Gauge
    │   │   ├── body[8] > let:
    │   │   │   ├── local: h #27 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: anywhere #26 with T = app$Gauge
    │   │   │       └── args[0]: gauge #19 : app$Gauge
    │   │   ├── body[9] > let:
    │   │   │   ├── local: i #28 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: weighed #28 with S = app$Gauge
    │   │   │       └── args[0]: gauge #19 : app$Gauge
    │   │   ├── body[10] > let:
    │   │   │   ├── local: j #29 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: weighed #28 with S = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   └── body[11] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[25] > alias:
    │   │   ├── name: Int #30
    │   │   └── target: @primitives$I64
    │   ├── decls[26] > alias:
    │   │   ├── name: Float #31
    │   │   └── target: @primitives$F64
    │   ├── decls[27] > alias:
    │   │   ├── name: Bool #32
    │   │   └── target: @primitives$Bool
    │   ├── decls[28] > alias:
    │   │   ├── name: Unit #33
    │   │   └── target: @primitives$Unit
    │   ├── decls[29] > alias:
    │   │   ├── name: String #34
    │   │   └── target: @primitives$String
    │   ├── decls[30] > alias:
    │   │   ├── name: Array #35
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[31] > verb:
    │   │   ├── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #36
    │   │   ├── params[0]: condition #30 : @primitives$Bool
    │   │   ├── params[1]: body #31 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: condition #30 : @primitives$Bool
    │   │   │   └── args[1]: body #31 : @concepts$Block[@primitives$Unit]
    │   │   └── body[1] > return: condition #30 : @primitives$Bool
    │   ├── decls[32] > verb:
    │   │   ├── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #37
    │   │   ├── params[0]: this #32 : @primitives$Bool
    │   │   ├── params[1]: condition #33 : @primitives$Bool
    │   │   ├── params[2]: body #34 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$conjoin
    │   │   │   │   ├── args[0] > call:
    │   │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   │   ├── callee: @operators$not
    │   │   │   │   │   └── args[0]: this #32 : @primitives$Bool
    │   │   │   │   └── args[1]: condition #33 : @primitives$Bool
    │   │   │   └── args[1]: body #34 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[1] > assign:
    │   │   │   ├── target: this #32 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$disjoin
    │   │   │       ├── args[0]: this #32 : @primitives$Bool
    │   │   │       └── args[1]: condition #33 : @primitives$Bool
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[33] > verb:
    │   │   ├── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #38
    │   │   ├── params[0]: this #35 : @primitives$Bool
    │   │   ├── params[1]: body #36 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$not
    │   │   │   │   └── args[0]: this #35 : @primitives$Bool
    │   │   │   └── args[1]: body #36 : @concepts$Block[@primitives$Unit]
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[34] > verb:
    │   │   ├── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #39
    │   │   ├── params[0]: this #37 : @primitives$I64
    │   │   ├── params[1]: end #38 : @primitives$I64
    │   │   ├── params[2]: body #39 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── callee: @operators$add
    │   │   │   │   ├── args[0] > call:
    │   │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   │   ├── callee: @operators$add
    │   │   │   │   │   ├── args[0]: end #38 : @primitives$I64
    │   │   │   │   │   └── args[1] > call:
    │   │   │   │   │       ├── type: @primitives$I64
    │   │   │   │   │       ├── callee: @operators$negate
    │   │   │   │   │       └── args[0]: this #37 : @primitives$I64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 1 : @concepts$Int
    │   │   │   ├── args[1] > block[0] > do > call:
    │   │   │   │   ├── type: @primitives$Unit
    │   │   │   │   ├── callee: @controlflow$branch
    │   │   │   │   ├── args[0]: true : @primitives$Bool
    │   │   │   │   └── args[1]: body #39 : @concepts$Block[@primitives$Unit]
    │   │   │   └── args[1] > block[1] > assign:
    │   │   │       ├── target: this #37 : @primitives$I64
    │   │   │       └── value > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0]: this #37 : @primitives$I64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[35] > verb:
    │   │   ├── signature: @primitives$Unit say(@primitives$String) #40
    │   │   ├── params[0]: text #40 : @primitives$String
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @runtime$print
    │   │   │   ├── args[0]: @program$console : @runtime$Console
    │   │   │   └── args[1]: text #40 : @primitives$String
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[36] > verb:
    │   │   ├── signature: T pick(T, T, @primitives$Bool) #41
    │   │   └── body: checked per instance
    │   ├── decls[37] > type:
    │   │   ├── name: Pair #42
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[38] > verb:
    │   │   ├── signature: Pair(T, T) #43
    │   │   └── body: checked per instance
    │   ├── decls[39] > verb:
    │   │   ├── signature: T sum(app$Pair[T]) #44
    │   │   └── body: checked per instance
    │   ├── decls[40] > verb:
    │   │   ├── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #45
    │   │   └── body: checked per instance
    │   ├── decls[41] > verb:
    │   │   ├── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #46
    │   │   └── body: checked per instance
    │   ├── decls[42] > verb:
    │   │   ├── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #47
    │   │   └── body: checked per instance
    │   ├── decls[43] > verb:
    │   │   ├── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #48
    │   │   └── body: checked per instance
    │   ├── decls[44] > verb:
    │   │   ├── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #49
    │   │   └── body: checked per instance
    │   ├── decls[45] > verb:
    │   │   ├── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #50
    │   │   ├── params[0]: x #41 : @concepts$Int
    │   │   ├── params[1]: y #42 : @concepts$Int
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$I64]
    │   │       ├── ctor: Pair #43 with T = @primitives$I64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── ctor: @primitives$I64
    │   │       │   └── args[0]: x #41 : @concepts$Int
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: y #42 : @concepts$Int
    │   ├── decls[46] > verb:
    │   │   ├── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #51
    │   │   ├── params[0]: x #43 : @concepts$Float
    │   │   ├── params[1]: y #44 : @concepts$Float
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$F64]
    │   │       ├── ctor: Pair #43 with T = @primitives$F64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── ctor: @primitives$F64
    │   │       │   └── args[0]: x #43 : @concepts$Float
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: y #44 : @concepts$Float
    │   ├── decls[47] > verb:
    │   │   ├── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #52
    │   │   ├── params[0]: numerator #45 : @primitives$F64
    │   │   ├── params[1]: denominator #46 : @primitives$F64
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Bool
    │   │   │   ├── callee: if #36
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$equal
    │   │   │   │   ├── args[0]: denominator #46 : @primitives$F64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$F64
    │   │   │   │       ├── ctor: @primitives$F64
    │   │   │   │       └── args[0]: 0.0 : @concepts$Float
    │   │   │   └── args[1] > block[0] > abort > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "zero" : @concepts$String
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Bool
    │   │   │   ├── callee: if #36
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$lessThan
    │   │   │   │   ├── args[0]: denominator #46 : @primitives$F64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$F64
    │   │   │   │       ├── ctor: @primitives$F64
    │   │   │   │       └── args[0]: 0.0 : @concepts$Float
    │   │   │   └── args[1] > block[0] > abort > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "negative" : @concepts$String
    │   │   └── body[2] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$divide
    │   │       ├── args[0]: numerator #45 : @primitives$F64
    │   │       └── args[1]: denominator #46 : @primitives$F64
    │   ├── decls[48] > type:
    │   │   ├── name: Crew #53
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[49] > verb:
    │   │   ├── signature: Crew(^shapes$Shape, &shapes$Shape) #54
    │   │   ├── params[0]: lead #47 : ^shapes$Shape
    │   │   ├── params[1]: backup #48 : &shapes$Shape
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Crew
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: lead (slot 0)
    │   │       │   └── value: lead #47 : shapes$Shape
    │   │       └── fields[1] > field:
    │   │           ├── name: backup (slot 1)
    │   │           └── value: backup #48 : &shapes$Shape
    │   ├── decls[50] > verb:
    │   │   ├── signature: ^shapes$Shape grown(^shapes$Shape) #55
    │   │   ├── params[0]: shape #49 : ^shapes$Shape
    │   │   ├── body[0] > let:
    │   │   │   ├── local: kept #50 : ^shapes$Shape
    │   │   │   └── value: shape #49 : shapes$Shape
    │   │   └── body[1] > return: kept #50 : shapes$Shape
    │   ├── decls[51] > verb:
    │   │   ├── signature: &shapes$Shape leadOf(&app$Crew) #56
    │   │   ├── params[0]: crew #51 : &app$Crew
    │   │   └── body[0] > return > field:
    │   │       ├── type: shapes$Shape
    │   │       ├── target: crew #51 : &app$Crew
    │   │       └── field: lead (slot 0)
    │   ├── decls[52] > type:
    │   │   ├── name: Holder #57
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[53] > verb:
    │   │   ├── signature: Holder(T) #58
    │   │   └── body: checked per instance
    │   ├── decls[54] > verb:
    │   │   ├── signature: ^T relayed(^T) #59
    │   │   └── body: checked per instance
    │   ├── decls[55] > verb:
    │   │   ├── signature: ^T zeroed(T) #60
    │   │   └── body: checked per instance
    │   ├── decls[56] > verb:
    │   │   ├── signature: @primitives$String describe(shapes$Corner) #61
    │   │   ├── params[0]: corner #52 : shapes$Corner
    │   │   └── body[0] > return > match:
    │   │       ├── type: @primitives$String
    │   │       ├── scrutinees[0]: corner #52 : shapes$Corner
    │   │       ├── arms[0] > arm:
    │   │       │   ├── patterns[0]: topLeft
    │   │       │   └── body[0] > return > construct:
    │   │       │       ├── type: @primitives$String
    │   │       │       ├── ctor: @primitives$String
    │   │       │       └── args[0]: "top" : @concepts$String
    │   │       ├── arms[1] > arm:
    │   │       │   ├── patterns[0]: topRight
    │   │       │   └── body[0] > return > construct:
    │   │       │       ├── type: @primitives$String
    │   │       │       ├── ctor: @primitives$String
    │   │       │       └── args[0]: "top" : @concepts$String
    │   │       ├── arms[2] > arm:
    │   │       │   ├── patterns[0]: bottomLeft
    │   │       │   └── body[0] > return > construct:
    │   │       │       ├── type: @primitives$String
    │   │       │       ├── ctor: @primitives$String
    │   │       │       └── args[0]: "bottom" : @concepts$String
    │   │       └── arms[3] > arm:
    │   │           ├── patterns[0]: bottomRight
    │   │           └── body[0] > return > construct:
    │   │               ├── type: @primitives$String
    │   │               ├── ctor: @primitives$String
    │   │               └── args[0]: "bottom" : @concepts$String
    │   ├── decls[57] > verb:
    │   │   ├── signature: @primitives$Unit?@primitives$String main() #62
    │   │   ├── params:
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #40
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "hello" : @concepts$String
    │   │   ├── body[1] > let:
    │   │   │   ├── local: origin #53 : shapes$Vec2
    │   │   │   └── value > construct:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2.zero #115
    │   │   │       └── args:
    │   │   ├── body[2] > let:
    │   │   │   ├── local: moved #54 : shapes$Vec2
    │   │   │   └── value > op:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── op: +
    │   │   │       ├── impl: + #119
    │   │   │       ├── left: origin #53 : shapes$Vec2
    │   │   │       └── right: 3.0 : @concepts$Float
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: scale #121
    │   │   │   ├── args[0]: moved #54 : shapes$Vec2
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── ctor: @primitives$F64
    │   │   │       └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[4] > let:
    │   │   │   ├── local: flat #55 : shapes$Vec2
    │   │   │   └── value > construct_fields:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2 #116
    │   │   │       └── fields[0] > field:
    │   │   │           ├── name: x (slot 0)
    │   │   │           └── value > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 1.0 : @concepts$Float
    │   │   ├── body[5] > let:
    │   │   │   ├── local: size #56 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: length #120
    │   │   │       └── args[0]: moved #54 : shapes$Vec2
    │   │   ├── body[6] > let:
    │   │   │   ├── local: shape #57 : shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[7] > let:
    │   │   │   ├── local: covered #58 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: area #131
    │   │   │       └── args[0]: shape #57 : shapes$Shape
    │   │   ├── body[8] > let:
    │   │   │   ├── local: radius #59 : @primitives$F64
    │   │   │   └── value > case_read:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── target: shape #57 : shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── handler:
    │   │   │           ├── binder: none
    │   │   │           └── body[0] > resolve > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.0 : @concepts$Float
    │   │   ├── body[9] > let:
    │   │   │   ├── local: half #61 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: safeDivide #52
    │   │   │       ├── args[0]: covered #58 : @primitives$F64
    │   │   │       ├── args[1] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 2.0 : @concepts$Float
    │   │   │       └── handler:
    │   │   │           ├── binder: reason #60 : @primitives$String
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: say #40
    │   │   │           │   └── args[0]: reason #60 : @primitives$String
    │   │   │           └── body[1] > resolve > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.0 : @concepts$Float
    │   │   ├── body[10] > let:
    │   │   │   ├── local: picked #62 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: pick #41 with T = @primitives$I64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 1 : @concepts$Int
    │   │   │       ├── args[1] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 2 : @concepts$Int
    │   │   │       └── args[2]: true : @primitives$Bool
    │   │   ├── body[11] > let:
    │   │   │   ├── local: chance #63 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: pick #41 with T = @primitives$F64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 0.5 : @concepts$Float
    │   │   │       ├── args[1] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 1.5 : @concepts$Float
    │   │   │       └── args[2]: false : @primitives$Bool
    │   │   ├── body[12] > let:
    │   │   │   ├── local: pair #64 : app$Pair[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── ctor: Pair #43 with T = @primitives$I64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 3 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[13] > let:
    │   │   │   ├── local: total #65 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sum #44 with T = @primitives$I64
    │   │   │       └── args[0]: pair #64 : app$Pair[@primitives$I64]
    │   │   ├── body[14] > let:
    │   │   │   ├── local: floats #66 : app$Pair[@primitives$F64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── ctor: Pair #43 with T = @primitives$F64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 1.0 : @concepts$Float
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[15] > let:
    │   │   │   ├── local: both #67 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: sum #44 with T = @primitives$F64
    │   │   │       └── args[0]: floats #66 : app$Pair[@primitives$F64]
    │   │   ├── body[16] > let:
    │   │   │   ├── local: intZeros #68 : app$Pair[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── ctor: Pair.zeros #67 with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[17] > let:
    │   │   │   ├── local: smallZeros #69 : app$Pair[@primitives$I32]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$I32]
    │   │   │       ├── ctor: Pair.zeros #67 with T = @primitives$I32
    │   │   │       └── args[0]: type @primitives$I32 : Type
    │   │   ├── body[18] > let:
    │   │   │   ├── local: spare #70 : ^shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 1.0 : @concepts$Float
    │   │   ├── body[19] > assign:
    │   │   │   ├── target: spare #70 : shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── callee: grown #55
    │   │   │       └── args[0]: spare #70 : shapes$Shape
    │   │   ├── body[20] > let:
    │   │   │   ├── local: crew #71 : app$Crew
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Crew
    │   │   │       ├── ctor: Crew #54
    │   │   │       ├── args[0]: spare #70 : shapes$Shape
    │   │   │       └── args[1]: shape #57 : shapes$Shape
    │   │   ├── body[21] > let:
    │   │   │   ├── local: lead #72 : &shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: &shapes$Shape
    │   │   │       ├── callee: leadOf #56
    │   │   │       └── args[0]: crew #71 : app$Crew
    │   │   ├── body[22] > let:
    │   │   │   ├── local: shapes #73 : @primitives$ArrayRef[shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[shapes$Shape, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.roaming with T = shapes$Shape, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[shapes$Shape, 2]
    │   │   │           ├── items[0] > case:
    │   │   │           │   ├── type: shapes$Shape
    │   │   │           │   ├── case: circle
    │   │   │           │   └── payload > construct:
    │   │   │           │       ├── type: @primitives$F64
    │   │   │           │       ├── ctor: @primitives$F64
    │   │   │           │       └── args[0]: 3.0 : @concepts$Float
    │   │   │           └── items[1] > case:
    │   │   │               ├── type: shapes$Shape
    │   │   │               ├── case: circle
    │   │   │               └── payload > construct:
    │   │   │                   ├── type: @primitives$F64
    │   │   │                   ├── ctor: @primitives$F64
    │   │   │                   └── args[0]: 4.0 : @concepts$Float
    │   │   ├── body[23] > let:
    │   │   │   ├── local: second #74 : &shapes$Shape
    │   │   │   └── value > subscript:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── impl: @primitives$[] with T = shapes$Shape, n = 2
    │   │   │       ├── target: shapes #73 : @primitives$ArrayRef[shapes$Shape, 2]
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[24] > let:
    │   │   │   ├── local: tiles #77 : @primitives$ArrayRef[@primitives$I64, 4]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[@primitives$I64, 4]
    │   │   │       ├── ctor: @primitives$ArrayRef.fill with T = @primitives$I64, n = 4, I = @primitives$I64
    │   │   │       ├── args[0]: 4 : @concepts$Int
    │   │   │       ├── args[1] > lambda:
    │   │   │       │   ├── type: [@primitives$I64|@primitives$I64]
    │   │   │       │   ├── params[0]: n #75 : @primitives$I64
    │   │   │       │   └── body[0] > return > call:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── callee: @operators$multiply
    │   │   │       │       ├── args[0]: n #75 : @primitives$I64
    │   │   │       │       └── args[1]: n #75 : @primitives$I64
    │   │   │       └── args[2] > lambda:
    │   │   │           ├── type: [@primitives$I64|@primitives$I64]
    │   │   │           ├── params[0]: position #76 : @primitives$I64
    │   │   │           └── body[0] > return: position #76 : @primitives$I64
    │   │   ├── body[25] > let:
    │   │   │   ├── local: corners #78 : @primitives$ArrayRef[@primitives$I64, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[@primitives$I64, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef with T = @primitives$I64, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[@primitives$I64, 2]
    │   │   │           ├── items[0] > construct:
    │   │   │           │   ├── type: @primitives$I64
    │   │   │           │   ├── ctor: @primitives$I64
    │   │   │           │   └── args[0]: 1 : @concepts$Int
    │   │   │           └── items[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[26] > let:
    │   │   │   ├── local: leads #79 : @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef with T = &shapes$Shape, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[&shapes$Shape, 2]
    │   │   │           ├── items[0]: lead #72 : &shapes$Shape
    │   │   │           └── items[1]: second #74 : &shapes$Shape
    │   │   ├── body[27] > let:
    │   │   │   ├── local: pointed #80 : @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.refs with T = shapes$Shape, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[&shapes$Shape, 2]
    │   │   │           ├── items[0]: shape #57 : shapes$Shape
    │   │   │           └── items[1]: lead #72 : &shapes$Shape
    │   │   ├── body[28] > let:
    │   │   │   ├── local: numbers #81 : @primitives$Array[@primitives$I64, 3]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$Array[@primitives$I64, 3]
    │   │   │       ├── ctor: @primitives$Array with T = @primitives$I64, n = 3
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[@primitives$I64, 3]
    │   │   │           ├── items[0] > construct:
    │   │   │           │   ├── type: @primitives$I64
    │   │   │           │   ├── ctor: @primitives$I64
    │   │   │           │   └── args[0]: 1 : @concepts$Int
    │   │   │           ├── items[1] > construct:
    │   │   │           │   ├── type: @primitives$I64
    │   │   │           │   ├── ctor: @primitives$I64
    │   │   │           │   └── args[0]: 2 : @concepts$Int
    │   │   │           └── items[2] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[29] > let:
    │   │   │   ├── local: first #82 : @primitives$I64
    │   │   │   └── value > subscript:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── impl: @primitives$[] with T = @primitives$I64, n = 3
    │   │   │       ├── target: numbers #81 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[30] > let:
    │   │   │   ├── local: length #83 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: elementCount #45 with T = @primitives$I64, n = 3
    │   │   │       └── args[0]: numbers #81 : @primitives$Array[@primitives$I64, 3]
    │   │   ├── body[31] > let:
    │   │   │   ├── local: sized #84 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: measured #46 with n = 3
    │   │   │       ├── args[0]: numbers #81 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[32] > let:
    │   │   │   ├── local: like #85 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sizedLike #49 with n = 3
    │   │   │       ├── args[0]: numbers #81 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[33] > let:
    │   │   │   ├── local: passed #86 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: forwarded #48 with count = 3
    │   │   │       ├── args[0]: numbers #81 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[34] > let:
    │   │   │   ├── local: ints #87 : app$Pair[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── callee: pairOf #50
    │   │   │       ├── args[0]: 2 : @concepts$Int
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[35] > let:
    │   │   │   ├── local: decimals #88 : app$Pair[@primitives$F64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── callee: pairOf #51
    │   │   │       ├── args[0]: 2.5 : @concepts$Float
    │   │   │       └── args[1]: 3.5 : @concepts$Float
    │   │   ├── body[36] > let:
    │   │   │   ├── local: label #89 : @primitives$String
    │   │   │   └── value > map_read:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── target: .topLeft : shapes$Corner
    │   │   │       └── map: label #125
    │   │   ├── body[37] > let:
    │   │   │   ├── local: named #90 : @primitives$String
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String #133
    │   │   │       └── args[0]: moved #54 : shapes$Vec2
    │   │   ├── body[38] > let:
    │   │   │   ├── local: stopped #91 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: if #36
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$Bool
    │   │   │       │   ├── callee: @operators$not
    │   │   │       │   └── args[0]: true : @primitives$Bool
    │   │   │       └── args[1] > block[0] > abort: named #90 : @primitives$String
    │   │   ├── body[39] > let:
    │   │   │   ├── local: side #92 : @primitives$String
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── callee: describe #61
    │   │   │       └── args[0]: .bottomRight : shapes$Corner
    │   │   ├── body[40] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #40
    │   │   │   └── args[0]: side #92 : @primitives$String
    │   │   ├── body[41] > let:
    │   │   │   ├── local: i #93 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 1 : @concepts$Int
    │   │   ├── body[42] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: to #39
    │   │   │   ├── args[0]: i #93 : @primitives$I64
    │   │   │   ├── args[1] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 3 : @concepts$Int
    │   │   │   └── args[2] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #40
    │   │   │       └── args[0] > call:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── callee: describe #61
    │   │   │           └── args[0]: .topLeft : shapes$Corner
    │   │   ├── body[43] > let:
    │   │   │   ├── local: double #95 : [@primitives$F64|@primitives$F64]
    │   │   │   └── value > lambda:
    │   │   │       ├── type: [@primitives$F64|@primitives$F64]
    │   │   │       ├── params[0]: value #94 : @primitives$F64
    │   │   │       └── body[0] > return > call:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── callee: @operators$multiply
    │   │   │           ├── args[0]: value #94 : @primitives$F64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[44] > let:
    │   │   │   ├── local: doubled #96 : @primitives$F64
    │   │   │   └── value > call_value:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: double #95 : [@primitives$F64|@primitives$F64]
    │   │   │       └── args[0]: half #61 : @primitives$F64
    │   │   ├── body[45] > let:
    │   │   │   ├── local: chain #97 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: if #36
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$Bool
    │   │   │       │   ├── callee: @operators$lessThan
    │   │   │       │   ├── args[0]: total #65 : @primitives$I64
    │   │   │       │   └── args[1] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 5 : @concepts$Int
    │   │   │       └── args[1] > block[0] > do > call:
    │   │   │           ├── type: @primitives$Unit
    │   │   │           ├── callee: say #40
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$String
    │   │   │               ├── ctor: @primitives$String
    │   │   │               └── args[0]: "small" : @concepts$String
    │   │   ├── body[46] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: elif #37
    │   │   │   ├── args[0]: chain #97 : @primitives$Bool
    │   │   │   ├── args[1] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$equal
    │   │   │   │   ├── args[0]: total #65 : @primitives$I64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 7 : @concepts$Int
    │   │   │   └── args[2] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #40
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── ctor: @primitives$String
    │   │   │           └── args[0]: "seven" : @concepts$String
    │   │   ├── body[47] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: else #38
    │   │   │   ├── args[0]: chain #97 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #40
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── ctor: @primitives$String
    │   │   │           └── args[0]: "large" : @concepts$String
    │   │   ├── body[48] > let:
    │   │   │   ├── local: drawn #98 : ^shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 5.0 : @concepts$Float
    │   │   ├── body[49] > let:
    │   │   │   ├── local: team #99 : ^app$Crew
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Crew
    │   │   │       ├── ctor: Crew #54
    │   │   │       ├── args[0]: drawn #98 : shapes$Shape
    │   │   │       └── args[1]: shape #57 : shapes$Shape
    │   │   ├── body[50] > let:
    │   │   │   ├── local: kept #100 : app$Crew
    │   │   │   └── value: team #99 : app$Crew
    │   │   ├── body[51] > let:
    │   │   │   ├── local: boxed #101 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #58 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[52] > let:
    │   │   │   ├── local: spelled #102 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #58 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[53] > let:
    │   │   │   ├── local: shelf #103 : app$Holder[@primitives$I64]
    │   │   │   └── value: boxed #101 : app$Holder[@primitives$I64]
    │   │   ├── body[54] > let:
    │   │   │   ├── local: relayedInt #104 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: relayed #59 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[55] > let:
    │   │   │   ├── local: relayedShape #105 : shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── callee: relayed #59 with T = shapes$Shape
    │   │   │       └── args[0] > case:
    │   │   │           ├── type: shapes$Shape
    │   │   │           ├── case: circle
    │   │   │           └── payload > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 6.0 : @concepts$Float
    │   │   ├── body[56] > let:
    │   │   │   ├── local: nothing #106 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: zeroed #60 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 7 : @concepts$Int
    │   │   ├── body[57] > let:
    │   │   │   ├── local: who #107 : @primitives$String
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "world" : @concepts$String
    │   │   ├── body[58] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #40
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String.escaped
    │   │   │       └── args[0] > text:
    │   │   │           ├── type: @concepts$String
    │   │   │           ├── pieces[0]: "hello "
    │   │   │           ├── pieces[1]: who #107 : @primitives$String
    │   │   │           └── pieces[2]: "\\n"
    │   │   └── body[59] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[58] > verb:
    │   │   ├── signature: T twice(T) #63
    │   │   └── body: checked per instance
    │   ├── decls[59] > verb:
    │   │   ├── signature: @primitives$I64 lowByte(@primitives$I64) #64
    │   │   ├── params[0]: value #108 : @primitives$I64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: @math$bitAnd
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── callee: @math$shiftRightLogical
    │   │       │   ├── args[0]: value #108 : @primitives$I64
    │   │       │   └── args[1] > construct:
    │   │       │       ├── type: @primitives$I64
    │   │       │       ├── ctor: @primitives$I64
    │   │       │       └── args[0]: 8 : @concepts$Int
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 255 : @concepts$Int
    │   ├── decls[60] > verb:
    │   │   ├── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #65
    │   │   ├── params[0]: a #109 : @primitives$F64
    │   │   ├── params[1]: b #110 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @math$sqrt
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @math$fma
    │   │           ├── args[0]: a #109 : @primitives$F64
    │   │           ├── args[1]: a #109 : @primitives$F64
    │   │           └── args[2] > call:
    │   │               ├── type: @primitives$F64
    │   │               ├── callee: @operators$multiply
    │   │               ├── args[0]: b #110 : @primitives$F64
    │   │               └── args[1]: b #110 : @primitives$F64
    │   ├── decls[61] > verb:
    │   │   ├── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #66
    │   │   ├── params[0]: y #111 : @primitives$F64
    │   │   ├── params[1]: x #112 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @math$atan2
    │   │       ├── args[0]: y #111 : @primitives$F64
    │   │       └── args[1]: x #112 : @primitives$F64
    │   ├── decls[62] > verb:
    │   │   ├── signature: Pair.zeros(T Type) #67
    │   │   └── body: checked per instance
    │   ├── decls[63] > type:
    │   │   ├── name: Duo #68
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[64] > type:
    │   │   ├── name: Rack #69
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[app$Duo[T]]
    │   ├── decls[65] > type:
    │   │   ├── name: Tally #70
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[66] > verb:
    │   │   ├── signature: Rack(T Type) #71
    │   │   └── body: checked per instance
    │   ├── decls[67] > verb:
    │   │   ├── signature: Tally(T Type, n @concepts$Int) #72
    │   │   └── body: checked per instance
    │   ├── decls[68] > type:
    │   │   ├── name: Grid #73
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[69] > verb:
    │   │   ├── signature: Grid(T Type, n @concepts$Int) #74
    │   │   └── body: checked per instance
    │   ├── decls[70] > verb:
    │   │   ├── signature: @primitives$Unit racks() #75
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: ints #113 : app$Rack[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Rack[@primitives$I64]
    │   │   │       ├── ctor: Rack #71 with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: duos #114 : @primitives$ListRef[app$Duo[@primitives$F64]]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[app$Duo[@primitives$F64]]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$F64]
    │   │   │       └── args[0]: type app$Duo[@primitives$F64] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: pointed #115 : app$Tally[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[&shapes$Shape, 2]
    │   │   │       ├── ctor: Tally #72 with T = &shapes$Shape, n = 2
    │   │   │       ├── args[0]: type &shapes$Shape : Type
    │   │   │       └── args[1]: 2 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: paired #116 : app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │       ├── ctor: Tally #72 with T = app$Duo[&shapes$Shape], n = 3
    │   │   │       ├── args[0]: type app$Duo[&shapes$Shape] : Type
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: grid #117 : app$Grid[@primitives$I64, 4]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grid[@primitives$I64, 4]
    │   │   │       ├── ctor: Grid #74 with T = @primitives$I64, n = 4
    │   │   │       ├── args[0]: type @primitives$I64 : Type
    │   │   │       └── args[1]: 4 : @concepts$Int
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #118 : app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │       ├── ctor: Tally #72 with T = [@primitives$I64|@primitives$F64], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: failing #119 : app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │       ├── ctor: Tally #72 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[71] > verb:
    │   │   ├── signature: ^@primitives$ListRef[T] emptyOf(T Type) #76
    │   │   └── body: checked per instance
    │   ├── decls[72] > verb:
    │   │   ├── signature: T zeroOf(T Type) #77
    │   │   └── body: checked per instance
    │   ├── decls[73] > verb:
    │   │   ├── signature: @primitives$I64 sized(this @primitives$I64, T Type) #78
    │   │   └── body: checked per instance
    │   ├── decls[74] > verb:
    │   │   ├── signature: @primitives$Unit bump(this @primitives$I64, T Type) mut #79
    │   │   └── body: checked per instance
    │   ├── decls[75] > verb:
    │   │   ├── signature: T unusedZero(T Type) #80
    │   │   └── body: checked per instance
    │   ├── decls[76] > verb:
    │   │   ├── signature: @primitives$Unit takers() #81
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: duos #120 : ^@primitives$ListRef[app$Duo[@primitives$I64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[app$Duo[@primitives$I64]]
    │   │   │       ├── callee: emptyOf #76 with T = app$Duo[@primitives$I64]
    │   │   │       └── args[0]: type app$Duo[@primitives$I64] : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: pointed #121 : ^@primitives$ListRef[app$Duo[&shapes$Shape]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[app$Duo[&shapes$Shape]]
    │   │   │       ├── callee: emptyOf #76 with T = app$Duo[&shapes$Shape]
    │   │   │       └── args[0]: type app$Duo[&shapes$Shape] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: shapes #122 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #78 with T = &shapes$Shape
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 2 : @concepts$Int
    │   │   │       └── args[1]: type &shapes$Shape : Type
    │   │   ├── body[3] > let:
    │   │   │   ├── local: bumped #123 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 0 : @concepts$Int
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: bump #79 with T = app$Duo[@primitives$I64]
    │   │   │   ├── args[0]: bumped #123 : @primitives$I64
    │   │   │   └── args[1]: type app$Duo[@primitives$I64] : Type
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #124 : ^@primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │       ├── callee: emptyOf #76 with T = [@primitives$I64|@primitives$F64]
    │   │   │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   ├── body[6] > let:
    │   │   │   ├── local: zero #125 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: zeroOf #77 with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[7] > let:
    │   │   │   ├── local: small #126 : @primitives$I32
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I32
    │   │   │       ├── callee: zeroOf #77 with T = @primitives$I32
    │   │   │       └── args[0]: type @primitives$I32 : Type
    │   │   ├── body[8] > let:
    │   │   │   ├── local: read #127 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #78 with T = app$Duo[@primitives$F64]
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 3 : @concepts$Int
    │   │   │       └── args[1]: type app$Duo[@primitives$F64] : Type
    │   │   └── body[9] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[77] > type:
    │   │   ├── name: Steps #82
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[78] > verb:
    │   │   ├── signature: Steps() #83
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Steps
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[79] > verb:
    │   │   ├── signature: @primitives$Unit drives() #84
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: s #128 : app$Steps
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Steps
    │   │   │       ├── ctor: Steps #83
    │   │   │       └── args:
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: drive #132 with S = app$Steps
    │   │   │   ├── args[0]: s #128 : app$Steps
    │   │   │   └── args[1] > lambda:
    │   │   │       ├── type: [@primitives$Bool|this app$Steps] mut
    │   │   │       ├── params[0]: this #129 : app$Steps
    │   │   │       ├── body[0] > assign:
    │   │   │       │   ├── target > field:
    │   │   │       │   │   ├── type: @primitives$I64
    │   │   │       │   │   ├── target: this #129 : app$Steps
    │   │   │       │   │   └── field: n (slot 0)
    │   │   │       │   └── value > call:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── callee: @operators$add
    │   │   │       │       ├── args[0] > field:
    │   │   │       │       │   ├── type: @primitives$I64
    │   │   │       │       │   ├── target: this #129 : app$Steps
    │   │   │       │       │   └── field: n (slot 0)
    │   │   │       │       └── args[1] > construct:
    │   │   │       │           ├── type: @primitives$I64
    │   │   │       │           ├── ctor: @primitives$I64
    │   │   │       │           └── args[0]: 1 : @concepts$Int
    │   │   │       └── body[1] > return > call:
    │   │   │           ├── type: @primitives$Bool
    │   │   │           ├── callee: @operators$lessThan
    │   │   │           ├── args[0] > field:
    │   │   │           │   ├── type: @primitives$I64
    │   │   │           │   ├── target: this #129 : app$Steps
    │   │   │           │   └── field: n (slot 0)
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$register with S = app$Steps, R = @primitives$Bool
    │   │   │   ├── args[0]: s #128 : app$Steps
    │   │   │   ├── args[1] > construct:
    │   │   │   │   ├── type: @primitives$EventSource
    │   │   │   │   ├── ctor: @primitives$EventSource.every
    │   │   │   │   └── args[0] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 1000 : @concepts$Int
    │   │   │   ├── args[2] > lambda:
    │   │   │   │   ├── type: [@primitives$Bool|this app$Steps] mut
    │   │   │   │   ├── params[0]: this #130 : app$Steps
    │   │   │   │   └── body[0] > return: false : @primitives$Bool
    │   │   │   └── args[3] > lambda:
    │   │   │       ├── type: [@primitives$Bool|@primitives$Bool]
    │   │   │       ├── params[0]: result #131 : @primitives$Bool
    │   │   │       └── body[0] > return: result #131 : @primitives$Bool
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[80] > verb:
    │   │   ├── signature: @primitives$I64 spin(T Type, @primitives$I64) #85
    │   │   └── body: checked per instance
    │   ├── decls[81] > verb:
    │   │   ├── signature: @primitives$I64 spun() #86
    │   │   ├── params:
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: spin #85 with T = @primitives$I64
    │   │       ├── args[0]: type @primitives$I64 : Type
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 3 : @concepts$Int
    │   ├── decls[82] > type:
    │   │   ├── name: Level #87
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[83] > verb:
    │   │   ├── signature: Level(@primitives$I64) #88
    │   │   ├── params[0]: value #132 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Level
    │   │       └── fields[0] > field:
    │   │           ├── name: value (slot 0)
    │   │           └── value: value #132 : @primitives$I64
    │   ├── decls[84] > type:
    │   │   ├── name: Knob #89
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[85] > verb:
    │   │   ├── signature: Knob(app$Level) #90
    │   │   ├── params[0]: level #133 : app$Level
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Knob
    │   │       └── fields[0] > field:
    │   │           ├── name: level (slot 0)
    │   │           └── value: level #133 : app$Level
    │   ├── decls[86] > verb:
    │   │   ├── signature: @primitives$I64 sense(&app$Knob) #91
    │   │   ├── params[0]: knob #134 : &app$Knob
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target: knob #134 : &app$Knob
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[87] > verb:
    │   │   ├── signature: @primitives$Unit turn(this app$Level) mut #92
    │   │   ├── params[0]: this #135 : app$Level
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── target: this #135 : app$Level
    │   │   │   │   └── field: value (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: @operators$add
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── target: this #135 : app$Level
    │   │   │       │   └── field: value (slot 0)
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[88] > verb:
    │   │   ├── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #93
    │   │   ├── params[0]: count #136 : @primitives$I64
    │   │   ├── params[1]: body #137 : @concepts$Block[@primitives$I64]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0]: count #136 : @primitives$I64
    │   │   │   └── args[1]: body #137 : @concepts$Block[@primitives$I64]
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[89] > verb:
    │   │   ├── signature: @primitives$Unit branched(@primitives$Bool) #94
    │   │   ├── params[0]: flag #138 : @primitives$Bool
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #139 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #90
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #140 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #90
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #141 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #90
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #142 : &app$Knob
    │   │   │   └── value: knob #139 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #143 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #91
    │   │   │           └── args[0]: view #142 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #144 : &app$Knob
    │   │   │   └── value: spare #140 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: flag #138 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > assign:
    │   │   │       ├── target: other #144 : &app$Knob
    │   │   │       └── value: third #141 : app$Knob
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #92
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #144 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[8] > assign:
    │   │   │   ├── target: other #144 : &app$Knob
    │   │   │   └── value: view #142 : &app$Knob
    │   │   ├── body[9] > assign:
    │   │   │   ├── target: other #144 : &app$Knob
    │   │   │   └── value: spare #140 : app$Knob
    │   │   ├── body[10] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #92
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #144 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[11] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[90] > verb:
    │   │   ├── signature: @primitives$Unit looped() #95
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #145 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #90
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #146 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #90
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #147 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #90
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #148 : &app$Knob
    │   │   │   └── value: knob #145 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #149 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #91
    │   │   │           └── args[0]: view #148 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #150 : &app$Knob
    │   │   │   └── value: spare #146 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #93
    │   │   │   ├── args[0] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 2 : @concepts$Int
    │   │   │   ├── args[1] > block[0] > do > call:
    │   │   │   │   ├── type: @primitives$Unit
    │   │   │   │   ├── callee: turn #92
    │   │   │   │   └── args[0] > field:
    │   │   │   │       ├── type: app$Level
    │   │   │   │       ├── target: other #150 : &app$Knob
    │   │   │   │       └── field: level (slot 0)
    │   │   │   └── args[1] > block[1] > assign:
    │   │   │       ├── target: other #150 : &app$Knob
    │   │   │       └── value: third #147 : app$Knob
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[91] > type:
    │   │   ├── name: Grip #96
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[92] > verb:
    │   │   ├── signature: Grip(&app$Knob) #97
    │   │   ├── params[0]: knob #151 : &app$Knob
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Grip
    │   │       └── fields[0] > field:
    │   │           ├── name: knob (slot 0)
    │   │           └── value: knob #151 : &app$Knob
    │   ├── decls[93] > verb:
    │   │   ├── signature: @primitives$Unit squeeze(this app$Grip) mut #98
    │   │   ├── params[0]: this #152 : app$Grip
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #92
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: this #152 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[94] > verb:
    │   │   ├── signature: @primitives$Unit gripped() #99
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #153 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #90
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #154 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #90
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #155 : &app$Knob
    │   │   │   └── value: knob #153 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: grip #156 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #97
    │   │   │       └── args[0]: spare #154 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #157 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #91
    │   │   │           └── args[0]: view #155 : &app$Knob
    │   │   ├── body[5] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #92
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: grip #156 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: squeeze #98
    │   │   │   └── args[0]: grip #156 : app$Grip
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[95] > verb:
    │   │   ├── signature: @primitives$I64 feel(app$Grip) #100
    │   │   ├── params[0]: grip #158 : app$Grip
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target > field:
    │   │       │   │   ├── type: &app$Knob
    │   │       │   │   ├── target: grip #158 : app$Grip
    │   │       │   │   └── field: knob (slot 0)
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[96] > verb:
    │   │   ├── signature: @primitives$Unit felt() #101
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #159 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #90
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #160 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #90
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: grip #161 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #97
    │   │   │       └── args[0]: spare #160 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #162 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: feel #100
    │   │   │           └── args[0]: grip #161 : app$Grip
    │   │   ├── body[4] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: app$Level
    │   │   │   │   ├── target: knob #159 : app$Knob
    │   │   │   │   └── field: level (slot 0)
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Level
    │   │   │       ├── ctor: Level #88
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[97] > type:
    │   │   ├── name: Dock #102
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[98] > verb:
    │   │   ├── signature: @primitives$I64 docked(&app$Dock) #103
    │   │   ├── params[0]: dock #163 : &app$Dock
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 1 : @concepts$Int
    │   ├── decls[99] > verb:
    │   │   ├── signature: @primitives$Unit bound() #104
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: dock #164 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: other #165 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #166 : &app$Dock
    │   │   │   └── value: dock #164 : app$Dock
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #167 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: docked #103
    │   │   │           └── args[0]: view #166 : &app$Dock
    │   │   ├── body[4] > let:
    │   │   │   ├── local: n #170 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: other #165 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #168 : app$Level <- full
    │   │   │       │   ├── body[0] > do > call:
    │   │   │       │   │   ├── type: @primitives$Unit
    │   │   │       │   │   ├── callee: turn #92
    │   │   │       │   │   └── args[0]: l #168 : app$Level
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #169 : @primitives$I64 <- empty
    │   │   │           └── body[0] > return: u #169 : @primitives$I64
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[100] > verb:
    │   │   ├── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #105
    │   │   ├── params[0]: this #171 : app$Knob
    │   │   ├── params[1]: other #172 : &app$Knob
    │   │   ├── body[0] > let:
    │   │   │   ├── local: seen #173 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #91
    │   │   │           └── args[0]: other #172 : &app$Knob
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #92
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: this #171 : app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[101] > verb:
    │   │   ├── signature: @primitives$Unit shared() #106
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #174 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #90
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #175 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #90
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: share #105
    │   │   │   ├── args[0]: knob #174 : app$Knob
    │   │   │   └── args[1]: spare #175 : app$Knob
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[102] > verb:
    │   │   ├── signature: @primitives$Unit arms() #107
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #176 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #90
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #177 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #90
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #88
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #178 : &app$Knob
    │   │   │   └── value: knob #176 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #179 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #91
    │   │   │           └── args[0]: view #178 : &app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: other #180 : &app$Knob
    │   │   │   └── value: spare #177 : app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: dock #181 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: empty
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 0 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: n #184 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: dock #181 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #182 : app$Level <- full
    │   │   │       │   ├── body[0] > assign:
    │   │   │       │   │   ├── target: other #180 : &app$Knob
    │   │   │       │   │   └── value: view #178 : &app$Knob
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #183 : @primitives$I64 <- empty
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: turn #92
    │   │   │           │   └── args[0] > field:
    │   │   │           │       ├── type: app$Level
    │   │   │           │       ├── target: other #180 : &app$Knob
    │   │   │           │       └── field: level (slot 0)
    │   │   │           └── body[1] > return: u #183 : @primitives$I64
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[103] > verb:
    │   │   ├── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #108
    │   │   ├── params[0]: n #185 : @primitives$I64
    │   │   └── body[0] > return: n #185 : @primitives$I64
    │   └── decls[104] > verb:
    │       ├── signature: @primitives$Unit settledFirst() #109
    │       ├── params:
    │       ├── body[0] > let:
    │       │   ├── local: knob #186 : app$Knob
    │       │   └── value > construct:
    │       │       ├── type: app$Knob
    │       │       ├── ctor: Knob #90
    │       │       └── args[0] > construct:
    │       │           ├── type: app$Level
    │       │           ├── ctor: Level #88
    │       │           └── args[0] > construct:
    │       │               ├── type: @primitives$I64
    │       │               ├── ctor: @primitives$I64
    │       │               └── args[0]: 1 : @concepts$Int
    │       ├── body[1] > let:
    │       │   ├── local: view #187 : &app$Knob
    │       │   └── value: knob #186 : app$Knob
    │       ├── body[2] > let:
    │       │   ├── local: halved #189 : @primitives$I64
    │       │   └── value > spawn:
    │       │       ├── type: @primitives$I64
    │       │       └── call > call:
    │       │           ├── type: @primitives$I64
    │       │           ├── callee: halving #108
    │       │           ├── args[0] > construct:
    │       │           │   ├── type: @primitives$I64
    │       │           │   ├── ctor: @primitives$I64
    │       │           │   └── args[0]: 4 : @concepts$Int
    │       │           └── handler:
    │       │               ├── binder: e #188 : @primitives$String
    │       │               ├── body[0] > assign:
    │       │               │   ├── target > field:
    │       │               │   │   ├── type: app$Level
    │       │               │   │   ├── target: knob #186 : app$Knob
    │       │               │   │   └── field: level (slot 0)
    │       │               │   └── value > construct:
    │       │               │       ├── type: app$Level
    │       │               │       ├── ctor: Level #88
    │       │               │       └── args[0] > construct:
    │       │               │           ├── type: @primitives$I64
    │       │               │           ├── ctor: @primitives$I64
    │       │               │           └── args[0]: 0 : @concepts$Int
    │       │               └── body[1] > resolve > construct:
    │       │                   ├── type: @primitives$I64
    │       │                   ├── ctor: @primitives$I64
    │       │                   └── args[0]: 0 : @concepts$Int
    │       ├── body[3] > let:
    │       │   ├── local: n #190 : @primitives$I64
    │       │   └── value: halved #189 : @primitives$I64
    │       ├── body[4] > let:
    │       │   ├── local: seen #191 : @primitives$I64
    │       │   └── value > spawn:
    │       │       ├── type: @primitives$I64
    │       │       └── call > call:
    │       │           ├── type: @primitives$I64
    │       │           ├── callee: sense #91
    │       │           └── args[0]: view #187 : &app$Knob
    │       └── body[5] > return > construct:
    │           ├── type: @primitives$Unit
    │           ├── ctor: @primitives$Unit
    │           └── args:
    ├── packages[1] > package:
    │   ├── name: shapes
    │   ├── decls[0] > alias:
    │   │   ├── name: Float #110
    │   │   └── target: @primitives$F64
    │   ├── decls[1] > alias:
    │   │   ├── name: Unit #111
    │   │   └── target: @primitives$Unit
    │   ├── decls[2] > alias:
    │   │   ├── name: String #112
    │   │   └── target: @primitives$String
    │   ├── decls[3] > type:
    │   │   ├── name: Vec2 #113
    │   │   ├── kind: value
    │   │   ├── struct[0]: x : @primitives$F64
    │   │   └── struct[1]: y : @primitives$F64
    │   ├── decls[4] > verb:
    │   │   ├── signature: Vec2(@primitives$F64, @primitives$F64) #114
    │   │   ├── params[0]: x #192 : @primitives$F64
    │   │   ├── params[1]: y #193 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #192 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #193 : @primitives$F64
    │   ├── decls[5] > verb:
    │   │   ├── signature: Vec2.zero() #115
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value > construct:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── ctor: @primitives$F64
    │   │       │       └── args[0]: 0.0 : @concepts$Float
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: 0.0 : @concepts$Float
    │   ├── decls[6] > verb:
    │   │   ├── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #116
    │   │   ├── params[0]: x #196 : @primitives$F64
    │   │   ├── params[1]: y #197 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #196 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #197 : @primitives$F64
    │   ├── decls[7] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #117
    │   │   ├── params[0]: left #198 : shapes$Vec2
    │   │   ├── params[1]: right #199 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #114
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$add
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: left #198 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: right #199 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #198 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #199 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[8] > verb:
    │   │   ├── signature: shapes$Vec2 ~(shapes$Vec2) #118
    │   │   ├── params[0]: value #200 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #114
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$negate
    │   │       │   └── args[0] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: value #200 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$negate
    │   │           └── args[0] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: value #200 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[9] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #119
    │   │   ├── params[0]: left #201 : shapes$Vec2
    │   │   ├── params[1]: right #202 : @concepts$Float
    │   │   └── body[0] > return > op:
    │   │       ├── type: shapes$Vec2
    │   │       ├── op: +
    │   │       ├── impl: + #117
    │   │       ├── left: left #201 : shapes$Vec2
    │   │       └── right > construct:
    │   │           ├── type: shapes$Vec2
    │   │           ├── ctor: Vec2 #122
    │   │           └── args[0]: right #202 : @concepts$Float
    │   ├── decls[10] > verb:
    │   │   ├── signature: @primitives$F64 length(this shapes$Vec2) #120
    │   │   ├── params[0]: this #203 : shapes$Vec2
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$multiply
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: this #203 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: this #203 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$multiply
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: this #203 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: this #203 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[11] > verb:
    │   │   ├── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #121
    │   │   ├── params[0]: this #204 : shapes$Vec2
    │   │   ├── params[1]: by #205 : @primitives$F64
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #204 : shapes$Vec2
    │   │   │   │   └── field: x (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #204 : shapes$Vec2
    │   │   │       │   └── field: x (slot 0)
    │   │   │       └── args[1]: by #205 : @primitives$F64
    │   │   ├── body[1] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #204 : shapes$Vec2
    │   │   │   │   └── field: y (slot 1)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #204 : shapes$Vec2
    │   │   │       │   └── field: y (slot 1)
    │   │   │       └── args[1]: by #205 : @primitives$F64
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[12] > verb:
    │   │   ├── signature: implicit Vec2(@concepts$Float) #122
    │   │   ├── params[0]: value #206 : @concepts$Float
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value > construct:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── ctor: @primitives$F64
    │   │       │       └── args[0]: value #206 : @concepts$Float
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: value #206 : @concepts$Float
    │   ├── decls[13] > type:
    │   │   ├── name: Shape #123
    │   │   ├── kind: reference
    │   │   ├── variant[0]: circle : @primitives$F64
    │   │   ├── variant[1]: square : @primitives$F64
    │   │   └── variant[2]: point : shapes$Vec2
    │   ├── decls[14] > type:
    │   │   ├── name: Corner #124
    │   │   ├── kind: value
    │   │   ├── enum[0]: topLeft
    │   │   ├── enum[1]: topRight
    │   │   ├── enum[2]: bottomLeft
    │   │   └── enum[3]: bottomRight
    │   ├── decls[15] > enum_map:
    │   │   ├── map: shapes$Corner.label #125
    │   │   ├── type: @primitives$String
    │   │   ├── entries[0]:
    │   │   │   ├── member: topLeft
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "top left" : @concepts$String
    │   │   ├── entries[1]:
    │   │   │   ├── member: topRight
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "top right" : @concepts$String
    │   │   ├── entries[2]:
    │   │   │   ├── member: bottomLeft
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "bottom left" : @concepts$String
    │   │   └── entries[3]:
    │   │       ├── member: bottomRight
    │   │       └── value > construct:
    │   │           ├── type: @primitives$String
    │   │           ├── ctor: @primitives$String
    │   │           └── args[0]: "bottom right" : @concepts$String
    │   ├── decls[16] > type:
    │   │   ├── name: Meters #126
    │   │   ├── kind: value
    │   │   └── struct[0]: _value : @primitives$F64
    │   ├── decls[17] > verb:
    │   │   ├── signature: Meters(@primitives$F64) #127
    │   │   ├── params[0]: value #207 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Meters
    │   │       └── fields[0] > field:
    │   │           ├── name: _value (slot 0)
    │   │           └── value: value #207 : @primitives$F64
    │   ├── decls[18] > verb:
    │   │   ├── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #128
    │   │   ├── params[0]: left #208 : shapes$Meters
    │   │   ├── params[1]: right #209 : shapes$Meters
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Meters
    │   │       ├── ctor: Meters #127
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #208 : shapes$Meters
    │   │           │   └── field: _value (slot 0)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #209 : shapes$Meters
    │   │               └── field: _value (slot 0)
    │   ├── decls[19] > verb:
    │   │   ├── signature: @primitives$F64 inFeet(shapes$Meters) #129
    │   │   ├── params[0]: distance #210 : shapes$Meters
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$multiply
    │   │       ├── args[0] > field:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── target: distance #210 : shapes$Meters
    │   │       │   └── field: _value (slot 0)
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 3.28 : @concepts$Float
    │   ├── decls[20] > verb:
    │   │   ├── signature: @primitives$F64 _half(@primitives$F64) #130
    │   │   ├── params[0]: value #211 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$divide
    │   │       ├── args[0]: value #211 : @primitives$F64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 2.0 : @concepts$Float
    │   ├── decls[21] > verb:
    │   │   ├── signature: @primitives$F64 area(&shapes$Shape) #131
    │   │   ├── params[0]: shape #212 : &shapes$Shape
    │   │   └── body[0] > return > match:
    │   │       ├── type: @primitives$F64
    │   │       ├── scrutinees[0]: shape #212 : &shapes$Shape
    │   │       ├── arms[0] > arm:
    │   │       │   ├── patterns[0]: r #213 : @primitives$F64 <- circle
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: @operators$multiply
    │   │       │       ├── args[0]: r #213 : @primitives$F64
    │   │       │       └── args[1]: r #213 : @primitives$F64
    │   │       ├── arms[1] > arm:
    │   │       │   ├── patterns[0]: s #214 : @primitives$F64 <- square
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: _half #130
    │   │       │       └── args[0] > call:
    │   │       │           ├── type: @primitives$F64
    │   │       │           ├── callee: @operators$add
    │   │       │           ├── args[0]: s #214 : @primitives$F64
    │   │       │           └── args[1]: s #214 : @primitives$F64
    │   │       └── arms[2] > arm:
    │   │           ├── patterns[0]: point
    │   │           └── body[0] > return > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: 0.0 : @concepts$Float
    │   ├── decls[22] > verb:
    │   │   ├── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #132
    │   │   └── body: checked per instance
    │   └── decls[23] > verb:
    │       ├── signature: implicit @primitives$String(shapes$Vec2) #133
    │       ├── params[0]: v #215 : shapes$Vec2
    │       └── body[0] > return > construct:
    │           ├── type: @primitives$String
    │           ├── ctor: @primitives$String
    │           └── args[0]: "vec2" : @concepts$String
    ├── instances[0] > instance:
    │   ├── of: each #4 with T = &app$Lamp
    │   ├── params[0]: values #267 : &@primitives$ListRef[&app$Lamp]
    │   ├── params[1]: body #268 : @concepts$Block[&app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = &app$Lamp
    │   │   │   └── args[0]: values #267 : &@primitives$ListRef[&app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #269 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = &app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: &app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = &app$Lamp
    │   │           │   ├── target: values #267 : &@primitives$ListRef[&app$Lamp]
    │   │           │   └── args[0]: position #269 : @primitives$I64
    │   │           └── args[1]: body #268 : @concepts$Block[&app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[1] > instance:
    │   ├── of: each #4 with T = app$Lamp
    │   ├── params[0]: values #270 : &@primitives$ListRef[app$Lamp]
    │   ├── params[1]: body #271 : @concepts$Block[app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = app$Lamp
    │   │   │   └── args[0]: values #270 : &@primitives$ListRef[app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #272 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = app$Lamp
    │   │           │   ├── target: values #270 : &@primitives$ListRef[app$Lamp]
    │   │           │   └── args[0]: position #272 : @primitives$I64
    │   │           └── args[1]: body #271 : @concepts$Block[app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[2] > instance:
    │   ├── of: Crate #16 with T = @primitives$I64
    │   ├── params[0]: held #259 : ^@primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Crate[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #259 : @primitives$I64
    ├── instances[3] > instance:
    │   ├── of: Crate #16 with T = app$Gauge
    │   ├── params[0]: held #266 : ^app$Gauge
    │   └── body[0] > return > init:
    │       ├── type: app$Crate[app$Gauge]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #266 : app$Gauge
    ├── instances[4] > instance:
    │   ├── of: Slot #18 with T = @primitives$I64
    │   ├── params[0]: held #263 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Slot[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #263 : @primitives$I64
    ├── instances[5] > instance:
    │   ├── of: Pointer #20 with T = app$Gauge
    │   ├── params[0]: at #261 : &app$Gauge
    │   └── body[0] > return > init:
    │       ├── type: app$Pointer[app$Gauge]
    │       └── fields[0] > field:
    │           ├── name: at (slot 0)
    │           └── value: at #261 : &app$Gauge
    ├── instances[6] > instance:
    │   ├── of: packed #21 with T = @primitives$I64
    │   ├── params[0]: held #264 : ^@primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[@primitives$I64]
    │       ├── ctor: Crate #16 with T = @primitives$I64
    │       └── args[0]: held #264 : @primitives$I64
    ├── instances[7] > instance:
    │   ├── of: packed #21 with T = app$Gauge
    │   ├── params[0]: held #265 : ^app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[app$Gauge]
    │       ├── ctor: Crate #16 with T = app$Gauge
    │       └── args[0]: held #265 : app$Gauge
    ├── instances[8] > instance:
    │   ├── of: slotted #22 with T = @primitives$I64
    │   ├── params[0]: held #262 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Slot[@primitives$I64]
    │       ├── ctor: Slot #18 with T = @primitives$I64
    │       └── args[0]: held #262 : @primitives$I64
    ├── instances[9] > instance:
    │   ├── of: touched #23 with T = app$Gauge
    │   ├── params[0]: at #260 : &app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[10] > instance:
    │   ├── of: widened #24 with T = @primitives$I64
    │   ├── params[0]: held #258 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[@primitives$I64]
    │       ├── ctor: Crate #16 with T = @primitives$I64
    │       └── args[0]: held #258 : @primitives$I64
    ├── instances[11] > instance:
    │   ├── of: forwarded #25 with T = app$Gauge
    │   ├── params[0]: at #257 : &app$Gauge
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: touched #23 with T = app$Gauge
    │       └── args[0]: at #257 : &app$Gauge
    ├── instances[12] > instance:
    │   ├── of: anywhere #26 with T = app$Gauge
    │   ├── params[0]: at #255 : &app$Gauge
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: counted #27 with T = app$Gauge
    │       └── args[0]: at #255 : &app$Gauge
    ├── instances[13] > instance:
    │   ├── of: counted #27 with T = app$Gauge
    │   ├── params[0]: x #256 : app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[14] > instance:
    │   ├── of: weighed #28 with S = @primitives$I64
    │   ├── params[0]: this #253 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[15] > instance:
    │   ├── of: weighed #28 with S = app$Gauge
    │   ├── params[0]: this #254 : app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[16] > instance:
    │   ├── of: pick #41 with T = @primitives$F64
    │   ├── params[0]: first #239 : @primitives$F64
    │   ├── params[1]: second #240 : @primitives$F64
    │   ├── params[2]: takeFirst #241 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #242 : @primitives$F64
    │   │   └── value: second #240 : @primitives$F64
    │   ├── body[1] > let:
    │   │   ├── local: ran #243 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #36
    │   │       ├── args[0]: takeFirst #241 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #242 : @primitives$F64
    │   │           └── value: first #239 : @primitives$F64
    │   └── body[2] > return: chosen #242 : @primitives$F64
    ├── instances[17] > instance:
    │   ├── of: pick #41 with T = @primitives$I64
    │   ├── params[0]: first #244 : @primitives$I64
    │   ├── params[1]: second #245 : @primitives$I64
    │   ├── params[2]: takeFirst #246 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #247 : @primitives$I64
    │   │   └── value: second #245 : @primitives$I64
    │   ├── body[1] > let:
    │   │   ├── local: ran #248 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #36
    │   │       ├── args[0]: takeFirst #246 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #247 : @primitives$I64
    │   │           └── value: first #244 : @primitives$I64
    │   └── body[2] > return: chosen #247 : @primitives$I64
    ├── instances[18] > instance:
    │   ├── of: Pair #43 with T = @primitives$F64
    │   ├── params[0]: left #249 : @primitives$F64
    │   ├── params[1]: right #250 : @primitives$F64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$F64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #249 : @primitives$F64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #250 : @primitives$F64
    ├── instances[19] > instance:
    │   ├── of: Pair #43 with T = @primitives$I64
    │   ├── params[0]: left #251 : @primitives$I64
    │   ├── params[1]: right #252 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$I64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #251 : @primitives$I64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #252 : @primitives$I64
    ├── instances[20] > instance:
    │   ├── of: sum #44 with T = @primitives$F64
    │   ├── params[0]: pair #237 : app$Pair[@primitives$F64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$F64
    │       ├── callee: @operators$add
    │       ├── args[0] > field:
    │       │   ├── type: @primitives$F64
    │       │   ├── target: pair #237 : app$Pair[@primitives$F64]
    │       │   └── field: left (slot 0)
    │       └── args[1] > field:
    │           ├── type: @primitives$F64
    │           ├── target: pair #237 : app$Pair[@primitives$F64]
    │           └── field: right (slot 1)
    ├── instances[21] > instance:
    │   ├── of: sum #44 with T = @primitives$I64
    │   ├── params[0]: pair #238 : app$Pair[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @operators$add
    │       ├── args[0] > field:
    │       │   ├── type: @primitives$I64
    │       │   ├── target: pair #238 : app$Pair[@primitives$I64]
    │       │   └── field: left (slot 0)
    │       └── args[1] > field:
    │           ├── type: @primitives$I64
    │           ├── target: pair #238 : app$Pair[@primitives$I64]
    │           └── field: right (slot 1)
    ├── instances[22] > instance:
    │   ├── of: elementCount #45 with T = @primitives$I64, n = 3
    │   ├── params[0]: values #236 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[23] > instance:
    │   ├── of: measured #46 with n = 3
    │   ├── params[0]: values #235 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[24] > instance:
    │   ├── of: relayed #47 with n = 3
    │   ├── params[0]: values #231 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: measured #46 with n = 3
    │       ├── args[0]: values #231 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: n = 3 : @concepts$Int
    ├── instances[25] > instance:
    │   ├── of: forwarded #48 with count = 3
    │   ├── params[0]: values #230 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: relayed #47 with n = 3
    │       ├── args[0]: values #230 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: count = 3 : @concepts$Int
    ├── instances[26] > instance:
    │   ├── of: sizedLike #49 with n = 3
    │   ├── params[0]: values #232 : @primitives$Array[@primitives$I64, 3]
    │   ├── body[0] > let:
    │   │   ├── local: measure #234 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │   └── value > lambda:
    │   │       ├── type: [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │       ├── params[0]: held #233 : @primitives$Array[@primitives$I64, 3]
    │   │       └── body[0] > return > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: n = 3 : @concepts$Int
    │   └── body[1] > return > call_value:
    │       ├── type: @primitives$I64
    │       ├── callee: measure #234 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │       └── args[0]: values #232 : @primitives$Array[@primitives$I64, 3]
    ├── instances[27] > instance:
    │   ├── of: Holder #58 with T = @primitives$I64
    │   ├── params[0]: item #229 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Holder[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: item (slot 0)
    │           └── value: item #229 : @primitives$I64
    ├── instances[28] > instance:
    │   ├── of: relayed #59 with T = @primitives$I64
    │   ├── params[0]: seed #227 : ^@primitives$I64
    │   ├── body[0] > let:
    │   │   ├── local: kept #228 : @primitives$I64
    │   │   └── value: seed #227 : @primitives$I64
    │   └── body[1] > return: kept #228 : @primitives$I64
    ├── instances[29] > instance:
    │   ├── of: relayed #59 with T = shapes$Shape
    │   ├── params[0]: seed #225 : ^shapes$Shape
    │   ├── body[0] > let:
    │   │   ├── local: kept #226 : ^shapes$Shape
    │   │   └── value: seed #225 : shapes$Shape
    │   └── body[1] > return: kept #226 : shapes$Shape
    ├── instances[30] > instance:
    │   ├── of: zeroed #60 with T = @primitives$I64
    │   ├── params[0]: like #223 : @primitives$I64
    │   ├── body[0] > let:
    │   │   ├── local: made #224 : @primitives$I64
    │   │   └── value > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 0 : @concepts$Int
    │   └── body[1] > return: made #224 : @primitives$I64
    ├── instances[31] > instance:
    │   ├── of: Pair.zeros #67 with T = @primitives$I32
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$I32]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value > construct:
    │       │       ├── type: @primitives$I32
    │       │       ├── ctor: @primitives$I32
    │       │       └── args[0]: 0 : @concepts$Int
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value > construct:
    │               ├── type: @primitives$I32
    │               ├── ctor: @primitives$I32
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[32] > instance:
    │   ├── of: Pair.zeros #67 with T = @primitives$I64
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$I64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value > construct:
    │       │       ├── type: @primitives$I64
    │       │       ├── ctor: @primitives$I64
    │       │       └── args[0]: 0 : @concepts$Int
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[33] > instance:
    │   ├── of: Rack #71 with T = @primitives$I64
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Rack[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: duos (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[app$Duo[@primitives$I64]]
    │               ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │               └── args[0]: type app$Duo[@primitives$I64] : Type
    ├── instances[34] > instance:
    │   ├── of: Tally #72 with T = &shapes$Shape, n = 2
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[&shapes$Shape, 2]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[35] > instance:
    │   ├── of: Tally #72 with T = @primitives$Array[@primitives$I64, 4], n = 4
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[@primitives$Array[@primitives$I64, 4], 4]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[36] > instance:
    │   ├── of: Tally #72 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[37] > instance:
    │   ├── of: Tally #72 with T = [@primitives$I64|@primitives$F64], n = 1
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[[@primitives$I64|@primitives$F64], 1]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[38] > instance:
    │   ├── of: Tally #72 with T = app$Duo[&shapes$Shape], n = 3
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[app$Duo[&shapes$Shape], 3]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[39] > instance:
    │   ├── of: Grid #74 with T = @primitives$I64, n = 4
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Grid[@primitives$I64, 4]
    │       └── fields[0] > field:
    │           ├── name: rows (slot 0)
    │           └── value > construct:
    │               ├── type: app$Tally[@primitives$Array[@primitives$I64, 4], 4]
    │               ├── ctor: Tally #72 with T = @primitives$Array[@primitives$I64, 4], n = 4
    │               ├── args[0]: type @primitives$Array[@primitives$I64, 4] : Type
    │               └── args[1]: n = 4 : @concepts$Int
    ├── instances[40] > instance:
    │   ├── of: emptyOf #76 with T = [@primitives$I64|@primitives$F64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │       ├── ctor: @primitives$ListRef with T = [@primitives$I64|@primitives$F64]
    │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    ├── instances[41] > instance:
    │   ├── of: emptyOf #76 with T = app$Duo[&shapes$Shape]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[app$Duo[&shapes$Shape]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[&shapes$Shape]
    │       └── args[0]: type app$Duo[&shapes$Shape] : Type
    ├── instances[42] > instance:
    │   ├── of: emptyOf #76 with T = app$Duo[@primitives$I64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[app$Duo[@primitives$I64]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │       └── args[0]: type app$Duo[@primitives$I64] : Type
    ├── instances[43] > instance:
    │   ├── of: zeroOf #77 with T = @primitives$I32
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I32
    │       ├── ctor: @primitives$I32
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[44] > instance:
    │   ├── of: zeroOf #77 with T = @primitives$I64
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[45] > instance:
    │   ├── of: sized #78 with T = &shapes$Shape
    │   ├── params[0]: this #222 : @primitives$I64
    │   └── body[0] > return: this #222 : @primitives$I64
    ├── instances[46] > instance:
    │   ├── of: sized #78 with T = app$Duo[@primitives$F64]
    │   ├── params[0]: this #220 : @primitives$I64
    │   └── body[0] > return: this #220 : @primitives$I64
    ├── instances[47] > instance:
    │   ├── of: bump #79 with T = app$Duo[@primitives$I64]
    │   ├── params[0]: this #221 : @primitives$I64
    │   ├── body[0] > assign:
    │   │   ├── target: this #221 : @primitives$I64
    │   │   └── value > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0]: this #221 : @primitives$I64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 1 : @concepts$Int
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[48] > instance:
    │   ├── of: spin #85 with T = @primitives$I64
    │   ├── params[0]: n #216 : @primitives$I64
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: spin #85 with T = @primitives$I64
    │       ├── args[0]: type @primitives$I64 : Type
    │       └── args[1]: n #216 : @primitives$I64
    └── instances[49] > instance:
        ├── of: drive #132 with S = app$Steps
        ├── params[0]: this #217 : app$Steps
        ├── params[1]: step #218 : [@primitives$Bool|this app$Steps] mut
        ├── body[0] > do > call:
        │   ├── type: @primitives$Unit
        │   ├── callee: @controlflow$work with S = app$Steps, R = @primitives$Bool
        │   ├── args[0]: this #217 : app$Steps
        │   ├── args[1]: step #218 : [@primitives$Bool|this app$Steps] mut
        │   └── args[2] > lambda:
        │       ├── type: [@primitives$Bool|@primitives$Bool]
        │       ├── params[0]: result #219 : @primitives$Bool
        │       └── body[0] > return: result #219 : @primitives$Bool
        └── body[1] > return > construct:
            ├── type: @primitives$Unit
            ├── ctor: @primitives$Unit
            └── args:
