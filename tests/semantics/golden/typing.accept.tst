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
    │   │   │   ├── callee: times #155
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
    │   │   │   ├── callee: times #155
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
    │   │   │   ├── callee: times #155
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
    │   │   ├── signature: @primitives$Unit each(&@primitives$ListRef[^T], @concepts$Block[T]) #5
    │   │   └── body: checked per instance
    │   ├── decls[5] > verb:
    │   │   ├── signature: @primitives$Unit each(&@primitives$ListRef[&T], @concepts$Block[&T]) #6
    │   │   └── body: checked per instance
    │   ├── decls[6] > verb:
    │   │   ├── signature: @primitives$I64 lit() #7
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: lamps #6 : @primitives$ListRef[app$Lamp]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[app$Lamp]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Lamp
    │   │   │       └── args[0]: type ^app$Lamp : Type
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
    │   │   │   ├── callee: each #5 with T = app$Lamp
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
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Lamp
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
    │   │   │   ├── callee: @primitives$push with T = app$Lamp
    │   │   │   ├── args[0]: views #9 : @primitives$ListRef[&app$Lamp]
    │   │   │   └── args[1]: desk #10 : app$Lamp
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: each #6 with T = app$Lamp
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
    │   ├── decls[7] > verb:
    │   │   ├── signature: &app$Lamp brightest(&@primitives$ListRef[&app$Lamp], &app$Lamp) #8
    │   │   ├── params[0]: views #12 : &@primitives$ListRef[&app$Lamp]
    │   │   ├── params[1]: fallback #13 : &app$Lamp
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: each #6 with T = app$Lamp
    │   │   │   ├── args[0]: views #12 : &@primitives$ListRef[&app$Lamp]
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: view #14 : &app$Lamp
    │   │   │       └── body[0] > return: view #14 : &app$Lamp
    │   │   └── body[1] > return: fallback #13 : &app$Lamp
    │   ├── decls[8] > verb:
    │   │   ├── signature: @primitives$I64 passedOn(@primitives$I64) #9
    │   │   ├── params[0]: n #15 : @primitives$I64
    │   │   └── body[0] > return: n #15 : @primitives$I64
    │   ├── decls[9] > verb:
    │   │   ├── signature: @primitives$I64 tallied() #10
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
    │   │           ├── callee: passedOn #9
    │   │           └── args[0]: total #16 : @primitives$I64
    │   ├── decls[10] > type:
    │   │   ├── name: Gauge #15
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[11] > verb:
    │   │   ├── signature: Gauge(@primitives$I64) #16
    │   │   ├── params[0]: level #18 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Gauge
    │   │       └── fields[0] > field:
    │   │           ├── name: level (slot 0)
    │   │           └── value: level #18 : @primitives$I64
    │   ├── decls[12] > type:
    │   │   ├── name: Crate #17
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[13] > verb:
    │   │   ├── signature: Crate(^T) #18
    │   │   └── body: checked per instance
    │   ├── decls[14] > type:
    │   │   ├── name: Slot #19
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[15] > verb:
    │   │   ├── signature: Slot(T) #20
    │   │   └── body: checked per instance
    │   ├── decls[16] > type:
    │   │   ├── name: Pointer #21
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[17] > verb:
    │   │   ├── signature: Pointer(&T) #22
    │   │   └── body: checked per instance
    │   ├── decls[18] > verb:
    │   │   ├── signature: ^app$Crate[T] packed(^T) #23
    │   │   └── body: checked per instance
    │   ├── decls[19] > verb:
    │   │   ├── signature: app$Slot[T] slotted(T) #24
    │   │   └── body: checked per instance
    │   ├── decls[20] > verb:
    │   │   ├── signature: @primitives$I64 touched(&T) #25
    │   │   └── body: checked per instance
    │   ├── decls[21] > verb:
    │   │   ├── signature: ^app$Crate[T] widened(T) #26
    │   │   └── body: checked per instance
    │   ├── decls[22] > verb:
    │   │   ├── signature: @primitives$I64 forwarded(&T) #27
    │   │   └── body: checked per instance
    │   ├── decls[23] > verb:
    │   │   ├── signature: @primitives$I64 anywhere(&T) #28
    │   │   └── body: checked per instance
    │   ├── decls[24] > verb:
    │   │   ├── signature: @primitives$I64 counted(T) #29
    │   │   └── body: checked per instance
    │   ├── decls[25] > verb:
    │   │   ├── signature: @primitives$I64 weighed(this S) #30
    │   │   └── body: checked per instance
    │   ├── decls[26] > verb:
    │   │   ├── signature: @primitives$Unit kinds() #31
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: gauge #19 : app$Gauge
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Gauge
    │   │   │       ├── ctor: Gauge #16
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: a #20 : ^app$Crate[app$Gauge]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Crate[app$Gauge]
    │   │   │       ├── callee: packed #23 with T = app$Gauge
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Gauge
    │   │   │           ├── ctor: Gauge #16
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: b #21 : ^app$Crate[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Crate[@primitives$I64]
    │   │   │       ├── callee: packed #23 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: c #22 : app$Slot[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Slot[@primitives$I64]
    │   │   │       ├── callee: slotted #24 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: d #23 : app$Pointer[app$Gauge]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pointer[app$Gauge]
    │   │   │       ├── ctor: Pointer #22 with T = app$Gauge
    │   │   │       └── args[0]: gauge #19 : app$Gauge
    │   │   ├── body[5] > let:
    │   │   │   ├── local: e #24 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: touched #25 with T = app$Gauge
    │   │   │       └── args[0]: gauge #19 : app$Gauge
    │   │   ├── body[6] > let:
    │   │   │   ├── local: f #25 : ^app$Crate[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Crate[@primitives$I64]
    │   │   │       ├── callee: widened #26 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[7] > let:
    │   │   │   ├── local: g #26 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: forwarded #27 with T = app$Gauge
    │   │   │       └── args[0]: gauge #19 : app$Gauge
    │   │   ├── body[8] > let:
    │   │   │   ├── local: h #27 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: anywhere #28 with T = app$Gauge
    │   │   │       └── args[0]: gauge #19 : app$Gauge
    │   │   ├── body[9] > let:
    │   │   │   ├── local: i #28 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: weighed #30 with S = app$Gauge
    │   │   │       └── args[0]: gauge #19 : app$Gauge
    │   │   ├── body[10] > let:
    │   │   │   ├── local: j #29 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: weighed #30 with S = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   └── body[11] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[27] > alias:
    │   │   ├── name: Int #32
    │   │   └── target: @primitives$I64
    │   ├── decls[28] > alias:
    │   │   ├── name: Float #33
    │   │   └── target: @primitives$F64
    │   ├── decls[29] > alias:
    │   │   ├── name: Bool #34
    │   │   └── target: @primitives$Bool
    │   ├── decls[30] > alias:
    │   │   ├── name: Unit #35
    │   │   └── target: @primitives$Unit
    │   ├── decls[31] > alias:
    │   │   ├── name: String #36
    │   │   └── target: @primitives$String
    │   ├── decls[32] > alias:
    │   │   ├── name: Array #37
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[33] > verb:
    │   │   ├── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #38
    │   │   ├── params[0]: condition #30 : @primitives$Bool
    │   │   ├── params[1]: body #31 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: condition #30 : @primitives$Bool
    │   │   │   └── args[1]: body #31 : @concepts$Block[@primitives$Unit]
    │   │   └── body[1] > return: condition #30 : @primitives$Bool
    │   ├── decls[34] > verb:
    │   │   ├── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #39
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
    │   ├── decls[35] > verb:
    │   │   ├── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #40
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
    │   ├── decls[36] > verb:
    │   │   ├── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #41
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
    │   ├── decls[37] > verb:
    │   │   ├── signature: @primitives$Unit say(@primitives$String) #42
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
    │   ├── decls[38] > verb:
    │   │   ├── signature: T pick(T, T, @primitives$Bool) #43
    │   │   └── body: checked per instance
    │   ├── decls[39] > type:
    │   │   ├── name: Pair #44
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[40] > verb:
    │   │   ├── signature: Pair(T, T) #45
    │   │   └── body: checked per instance
    │   ├── decls[41] > verb:
    │   │   ├── signature: T sum(app$Pair[T]) #46
    │   │   └── body: checked per instance
    │   ├── decls[42] > verb:
    │   │   ├── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #47
    │   │   └── body: checked per instance
    │   ├── decls[43] > verb:
    │   │   ├── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #48
    │   │   └── body: checked per instance
    │   ├── decls[44] > verb:
    │   │   ├── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #49
    │   │   └── body: checked per instance
    │   ├── decls[45] > verb:
    │   │   ├── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #50
    │   │   └── body: checked per instance
    │   ├── decls[46] > verb:
    │   │   ├── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #51
    │   │   └── body: checked per instance
    │   ├── decls[47] > verb:
    │   │   ├── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #52
    │   │   ├── params[0]: x #41 : @concepts$Int
    │   │   ├── params[1]: y #42 : @concepts$Int
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$I64]
    │   │       ├── ctor: Pair #45 with T = @primitives$I64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── ctor: @primitives$I64
    │   │       │   └── args[0]: x #41 : @concepts$Int
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: y #42 : @concepts$Int
    │   ├── decls[48] > verb:
    │   │   ├── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #53
    │   │   ├── params[0]: x #43 : @concepts$Float
    │   │   ├── params[1]: y #44 : @concepts$Float
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$F64]
    │   │       ├── ctor: Pair #45 with T = @primitives$F64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── ctor: @primitives$F64
    │   │       │   └── args[0]: x #43 : @concepts$Float
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: y #44 : @concepts$Float
    │   ├── decls[49] > verb:
    │   │   ├── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #54
    │   │   ├── params[0]: numerator #45 : @primitives$F64
    │   │   ├── params[1]: denominator #46 : @primitives$F64
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Bool
    │   │   │   ├── callee: if #38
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
    │   │   │   ├── callee: if #38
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
    │   ├── decls[50] > type:
    │   │   ├── name: Crew #55
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[51] > verb:
    │   │   ├── signature: Crew(^shapes$Shape, &shapes$Shape) #56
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
    │   ├── decls[52] > verb:
    │   │   ├── signature: ^shapes$Shape grown(^shapes$Shape) #57
    │   │   ├── params[0]: shape #49 : ^shapes$Shape
    │   │   ├── body[0] > let:
    │   │   │   ├── local: kept #50 : ^shapes$Shape
    │   │   │   └── value: shape #49 : shapes$Shape
    │   │   └── body[1] > return: kept #50 : shapes$Shape
    │   ├── decls[53] > verb:
    │   │   ├── signature: &shapes$Shape leadOf(&app$Crew) #58
    │   │   ├── params[0]: crew #51 : &app$Crew
    │   │   └── body[0] > return > field:
    │   │       ├── type: shapes$Shape
    │   │       ├── target: crew #51 : &app$Crew
    │   │       └── field: lead (slot 0)
    │   ├── decls[54] > type:
    │   │   ├── name: Holder #59
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[55] > verb:
    │   │   ├── signature: Holder(T) #60
    │   │   └── body: checked per instance
    │   ├── decls[56] > verb:
    │   │   ├── signature: ^T relayed(^T) #61
    │   │   └── body: checked per instance
    │   ├── decls[57] > verb:
    │   │   ├── signature: ^T zeroed(T) #62
    │   │   └── body: checked per instance
    │   ├── decls[58] > verb:
    │   │   ├── signature: @primitives$String describe(shapes$Corner) #63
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
    │   ├── decls[59] > verb:
    │   │   ├── signature: @primitives$Unit?@primitives$String main() #64
    │   │   ├── params:
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #42
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "hello" : @concepts$String
    │   │   ├── body[1] > let:
    │   │   │   ├── local: origin #53 : shapes$Vec2
    │   │   │   └── value > construct:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2.zero #177
    │   │   │       └── args:
    │   │   ├── body[2] > let:
    │   │   │   ├── local: moved #54 : shapes$Vec2
    │   │   │   └── value > op:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── op: +
    │   │   │       ├── impl: + #181
    │   │   │       ├── left: origin #53 : shapes$Vec2
    │   │   │       └── right: 3.0 : @concepts$Float
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: scale #183
    │   │   │   ├── args[0]: moved #54 : shapes$Vec2
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── ctor: @primitives$F64
    │   │   │       └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[4] > let:
    │   │   │   ├── local: flat #55 : shapes$Vec2
    │   │   │   └── value > construct_fields:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2 #178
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
    │   │   │       ├── callee: length #182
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
    │   │   │       ├── callee: area #193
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
    │   │   │       ├── callee: safeDivide #54
    │   │   │       ├── args[0]: covered #58 : @primitives$F64
    │   │   │       ├── args[1] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 2.0 : @concepts$Float
    │   │   │       └── handler:
    │   │   │           ├── binder: reason #60 : @primitives$String
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: say #42
    │   │   │           │   └── args[0]: reason #60 : @primitives$String
    │   │   │           └── body[1] > resolve > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.0 : @concepts$Float
    │   │   ├── body[10] > let:
    │   │   │   ├── local: picked #62 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: pick #43 with T = @primitives$I64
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
    │   │   │       ├── callee: pick #43 with T = @primitives$F64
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
    │   │   │       ├── ctor: Pair #45 with T = @primitives$I64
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
    │   │   │       ├── callee: sum #46 with T = @primitives$I64
    │   │   │       └── args[0]: pair #64 : app$Pair[@primitives$I64]
    │   │   ├── body[14] > let:
    │   │   │   ├── local: floats #66 : app$Pair[@primitives$F64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── ctor: Pair #45 with T = @primitives$F64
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
    │   │   │       ├── callee: sum #46 with T = @primitives$F64
    │   │   │       └── args[0]: floats #66 : app$Pair[@primitives$F64]
    │   │   ├── body[16] > let:
    │   │   │   ├── local: intZeros #68 : app$Pair[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── ctor: Pair.zeros #71 with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[17] > let:
    │   │   │   ├── local: smallZeros #69 : app$Pair[@primitives$I32]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$I32]
    │   │   │       ├── ctor: Pair.zeros #71 with T = @primitives$I32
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
    │   │   │       ├── callee: grown #57
    │   │   │       └── args[0]: spare #70 : shapes$Shape
    │   │   ├── body[20] > let:
    │   │   │   ├── local: crew #71 : app$Crew
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Crew
    │   │   │       ├── ctor: Crew #56
    │   │   │       ├── args[0]: spare #70 : shapes$Shape
    │   │   │       └── args[1]: shape #57 : shapes$Shape
    │   │   ├── body[21] > let:
    │   │   │   ├── local: lead #72 : &shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: &shapes$Shape
    │   │   │       ├── callee: leadOf #58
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
    │   │   │       ├── ctor: @primitives$ArrayRef.refs with T = shapes$Shape, n = 2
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
    │   │   │       ├── callee: elementCount #47 with T = @primitives$I64, n = 3
    │   │   │       └── args[0]: numbers #81 : @primitives$Array[@primitives$I64, 3]
    │   │   ├── body[31] > let:
    │   │   │   ├── local: sized #84 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: measured #48 with n = 3
    │   │   │       ├── args[0]: numbers #81 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[32] > let:
    │   │   │   ├── local: like #85 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sizedLike #51 with n = 3
    │   │   │       ├── args[0]: numbers #81 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[33] > let:
    │   │   │   ├── local: passed #86 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: forwarded #50 with count = 3
    │   │   │       ├── args[0]: numbers #81 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[34] > let:
    │   │   │   ├── local: ints #87 : app$Pair[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── callee: pairOf #52
    │   │   │       ├── args[0]: 2 : @concepts$Int
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[35] > let:
    │   │   │   ├── local: decimals #88 : app$Pair[@primitives$F64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── callee: pairOf #53
    │   │   │       ├── args[0]: 2.5 : @concepts$Float
    │   │   │       └── args[1]: 3.5 : @concepts$Float
    │   │   ├── body[36] > let:
    │   │   │   ├── local: label #89 : @primitives$String
    │   │   │   └── value > map_read:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── target: .topLeft : shapes$Corner
    │   │   │       └── map: label #187
    │   │   ├── body[37] > let:
    │   │   │   ├── local: named #90 : @primitives$String
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String #195
    │   │   │       └── args[0]: moved #54 : shapes$Vec2
    │   │   ├── body[38] > let:
    │   │   │   ├── local: stopped #91 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: if #38
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$Bool
    │   │   │       │   ├── callee: @operators$not
    │   │   │       │   └── args[0]: true : @primitives$Bool
    │   │   │       └── args[1] > block[0] > abort: named #90 : @primitives$String
    │   │   ├── body[39] > let:
    │   │   │   ├── local: side #92 : @primitives$String
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── callee: describe #63
    │   │   │       └── args[0]: .bottomRight : shapes$Corner
    │   │   ├── body[40] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #42
    │   │   │   └── args[0]: side #92 : @primitives$String
    │   │   ├── body[41] > let:
    │   │   │   ├── local: i #93 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 1 : @concepts$Int
    │   │   ├── body[42] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: to #41
    │   │   │   ├── args[0]: i #93 : @primitives$I64
    │   │   │   ├── args[1] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 3 : @concepts$Int
    │   │   │   └── args[2] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #42
    │   │   │       └── args[0] > call:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── callee: describe #63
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
    │   │   │       ├── callee: if #38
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
    │   │   │           ├── callee: say #42
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$String
    │   │   │               ├── ctor: @primitives$String
    │   │   │               └── args[0]: "small" : @concepts$String
    │   │   ├── body[46] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: elif #39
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
    │   │   │       ├── callee: say #42
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── ctor: @primitives$String
    │   │   │           └── args[0]: "seven" : @concepts$String
    │   │   ├── body[47] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: else #40
    │   │   │   ├── args[0]: chain #97 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #42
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
    │   │   │       ├── ctor: Crew #56
    │   │   │       ├── args[0]: drawn #98 : shapes$Shape
    │   │   │       └── args[1]: shape #57 : shapes$Shape
    │   │   ├── body[50] > let:
    │   │   │   ├── local: kept #100 : app$Crew
    │   │   │   └── value: team #99 : app$Crew
    │   │   ├── body[51] > let:
    │   │   │   ├── local: boxed #101 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #60 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[52] > let:
    │   │   │   ├── local: spelled #102 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #60 with T = @primitives$I64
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
    │   │   │       ├── callee: relayed #61 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[55] > let:
    │   │   │   ├── local: relayedShape #105 : shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── callee: relayed #61 with T = shapes$Shape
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
    │   │   │       ├── callee: zeroed #62 with T = @primitives$I64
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
    │   │   │   ├── callee: say #42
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
    │   ├── decls[60] > verb:
    │   │   ├── signature: T twice(T) #67
    │   │   └── body: checked per instance
    │   ├── decls[61] > verb:
    │   │   ├── signature: @primitives$I64 lowByte(@primitives$I64) #68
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
    │   ├── decls[62] > verb:
    │   │   ├── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #69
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
    │   ├── decls[63] > verb:
    │   │   ├── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #70
    │   │   ├── params[0]: y #111 : @primitives$F64
    │   │   ├── params[1]: x #112 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @math$atan2
    │   │       ├── args[0]: y #111 : @primitives$F64
    │   │       └── args[1]: x #112 : @primitives$F64
    │   ├── decls[64] > verb:
    │   │   ├── signature: Pair.zeros(T Type) #71
    │   │   └── body: checked per instance
    │   ├── decls[65] > type:
    │   │   ├── name: Duo #72
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[66] > type:
    │   │   ├── name: Rack #73
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[67] > type:
    │   │   ├── name: Tally #74
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[68] > verb:
    │   │   ├── signature: Rack(T Type) #75
    │   │   └── body: checked per instance
    │   ├── decls[69] > verb:
    │   │   ├── signature: Tally(T Type or #Type, n @concepts$Int) #76
    │   │   └── body: checked per instance
    │   ├── decls[70] > verb:
    │   │   ├── signature: Tally(&T #Type, n @concepts$Int) #77
    │   │   └── body: checked per instance
    │   ├── decls[71] > type:
    │   │   ├── name: Grid #78
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[72] > verb:
    │   │   ├── signature: Grid(T Type, n @concepts$Int) #79
    │   │   └── body: checked per instance
    │   ├── decls[73] > verb:
    │   │   ├── signature: @primitives$Unit racks() #80
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: ints #113 : app$Rack[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Rack[@primitives$I64]
    │   │   │       ├── ctor: Rack #75 with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: duos #114 : @primitives$ListRef[app$Duo[@primitives$F64]]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[app$Duo[@primitives$F64]]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$F64]
    │   │   │       └── args[0]: type ^app$Duo[@primitives$F64] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: pointed #115 : app$Tally[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[&shapes$Shape, 2]
    │   │   │       ├── ctor: Tally #77 with T = shapes$Shape, n = 2
    │   │   │       ├── args[0]: type &shapes$Shape : Type
    │   │   │       └── args[1]: 2 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: paired #116 : app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │       ├── ctor: Tally #76 with T = app$Duo[&shapes$Shape], n = 3
    │   │   │       ├── args[0]: type app$Duo[&shapes$Shape] : Type
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: grid #117 : app$Grid[@primitives$I64, 4]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grid[@primitives$I64, 4]
    │   │   │       ├── ctor: Grid #79 with T = @primitives$I64, n = 4
    │   │   │       ├── args[0]: type @primitives$I64 : Type
    │   │   │       └── args[1]: 4 : @concepts$Int
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #118 : app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │       ├── ctor: Tally #76 with T = [@primitives$I64|@primitives$F64], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: failing #119 : app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │       ├── ctor: Tally #76 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[74] > verb:
    │   │   ├── signature: ^@primitives$ListRef[T] emptyOf(T Type) #81
    │   │   └── body: checked per instance
    │   ├── decls[75] > verb:
    │   │   ├── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #82
    │   │   └── body: checked per instance
    │   ├── decls[76] > verb:
    │   │   ├── signature: T zeroOf(T Type) #83
    │   │   └── body: checked per instance
    │   ├── decls[77] > verb:
    │   │   ├── signature: @primitives$I64 sized(this @primitives$I64, T Type or #Type) #84
    │   │   └── body: checked per instance
    │   ├── decls[78] > verb:
    │   │   ├── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #85
    │   │   └── body: checked per instance
    │   ├── decls[79] > verb:
    │   │   ├── signature: @primitives$Unit bump(this @primitives$I64, T Type or #Type) mut #86
    │   │   └── body: checked per instance
    │   ├── decls[80] > verb:
    │   │   ├── signature: T unusedZero(T Type) #87
    │   │   └── body: checked per instance
    │   ├── decls[81] > verb:
    │   │   ├── signature: @primitives$Unit takers() #88
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: duos #120 : ^@primitives$ListRef[app$Duo[@primitives$I64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[app$Duo[@primitives$I64]]
    │   │   │       ├── callee: emptyOf #82 with T = app$Duo[@primitives$I64]
    │   │   │       └── args[0]: type ^app$Duo[@primitives$I64] : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: pointed #121 : ^@primitives$ListRef[app$Duo[&shapes$Shape]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[app$Duo[&shapes$Shape]]
    │   │   │       ├── callee: emptyOf #82 with T = app$Duo[&shapes$Shape]
    │   │   │       └── args[0]: type ^app$Duo[&shapes$Shape] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: shapes #122 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #85 with T = shapes$Shape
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
    │   │   │   ├── callee: bump #86 with T = app$Duo[@primitives$I64]
    │   │   │   ├── args[0]: bumped #123 : @primitives$I64
    │   │   │   └── args[1]: type app$Duo[@primitives$I64] : Type
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #124 : ^@primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │       ├── callee: emptyOf #81 with T = [@primitives$I64|@primitives$F64]
    │   │   │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   ├── body[6] > let:
    │   │   │   ├── local: zero #125 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: zeroOf #83 with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[7] > let:
    │   │   │   ├── local: small #126 : @primitives$I32
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I32
    │   │   │       ├── callee: zeroOf #83 with T = @primitives$I32
    │   │   │       └── args[0]: type @primitives$I32 : Type
    │   │   ├── body[8] > let:
    │   │   │   ├── local: read #127 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #84 with T = app$Duo[@primitives$F64]
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 3 : @concepts$Int
    │   │   │       └── args[1]: type app$Duo[@primitives$F64] : Type
    │   │   └── body[9] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[82] > type:
    │   │   ├── name: Steps #89
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[83] > verb:
    │   │   ├── signature: Steps() #90
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Steps
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[84] > verb:
    │   │   ├── signature: @primitives$Unit drives() #91
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: s #128 : app$Steps
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Steps
    │   │   │       ├── ctor: Steps #90
    │   │   │       └── args:
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: drive #194 with S = app$Steps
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
    │   ├── decls[85] > verb:
    │   │   ├── signature: @primitives$I64 spin(T Type, @primitives$I64) #92
    │   │   └── body: checked per instance
    │   ├── decls[86] > verb:
    │   │   ├── signature: @primitives$I64 spun() #93
    │   │   ├── params:
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: spin #92 with T = @primitives$I64
    │   │       ├── args[0]: type @primitives$I64 : Type
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 3 : @concepts$Int
    │   ├── decls[87] > type:
    │   │   ├── name: Mark #94
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[88] > verb:
    │   │   ├── signature: Mark(@primitives$I64) #95
    │   │   ├── params[0]: n #132 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Mark
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value: n #132 : @primitives$I64
    │   ├── decls[89] > verb:
    │   │   ├── signature: @primitives$I64 markOf(T) #96
    │   │   └── body: checked per instance
    │   ├── decls[90] > verb:
    │   │   ├── signature: @primitives$I64 keptOf(&T) #97
    │   │   └── body: checked per instance
    │   ├── decls[91] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(T Type or #Type) #98
    │   │   └── body: checked per instance
    │   ├── decls[92] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(^T #Type) #99
    │   │   └── body: checked per instance
    │   ├── decls[93] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(&T #Type) #100
    │   │   └── body: checked per instance
    │   ├── decls[94] > verb:
    │   │   ├── signature: @primitives$I64 storedBy(T) #101
    │   │   └── body: checked per instance
    │   ├── decls[95] > verb:
    │   │   ├── signature: @primitives$I64 storedBy(^T) #102
    │   │   └── body: checked per instance
    │   ├── decls[96] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #103
    │   │   └── body: checked per instance
    │   ├── decls[97] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #104
    │   │   └── body: checked per instance
    │   ├── decls[98] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #105
    │   │   └── body: checked per instance
    │   ├── decls[99] > verb:
    │   │   ├── signature: @primitives$Unit modes() #106
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: mark #133 : app$Mark
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Mark
    │   │   │       ├── ctor: Mark #95
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: held #134 : &app$Mark
    │   │   │   └── value: mark #133 : app$Mark
    │   │   ├── body[2] > let:
    │   │   │   ├── local: byOwner #135 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: markOf #96 with T = app$Mark
    │   │   │       └── args[0]: mark #133 : app$Mark
    │   │   ├── body[3] > let:
    │   │   │   ├── local: byRef #136 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: markOf #96 with T = app$Mark
    │   │   │       └── args[0]: held #134 : &app$Mark
    │   │   ├── body[4] > let:
    │   │   │   ├── local: kept #137 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: keptOf #97 with T = app$Mark
    │   │   │       └── args[0]: held #134 : &app$Mark
    │   │   ├── body[5] > let:
    │   │   │   ├── local: plain #138 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #98 with T = app$Mark
    │   │   │       └── args[0]: type app$Mark : Type
    │   │   ├── body[6] > let:
    │   │   │   ├── local: roaming #139 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #99 with T = app$Mark
    │   │   │       └── args[0]: type ^app$Mark : Type
    │   │   ├── body[7] > let:
    │   │   │   ├── local: lent #140 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #100 with T = app$Mark
    │   │   │       └── args[0]: type &app$Mark : Type
    │   │   ├── body[8] > let:
    │   │   │   ├── local: value #141 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: storedBy #101 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[9] > let:
    │   │   │   ├── local: owner #142 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: storedBy #102 with T = app$Mark
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Mark
    │   │   │           ├── ctor: Mark #95
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[10] > let:
    │   │   │   ├── local: marks #143 : @primitives$ListRef[app$Mark]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[app$Mark]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Mark
    │   │   │       └── args[0]: type ^app$Mark : Type
    │   │   ├── body[11] > let:
    │   │   │   ├── local: refs #144 : @primitives$ListRef[&app$Mark]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[&app$Mark]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Mark
    │   │   │       └── args[0]: type &app$Mark : Type
    │   │   ├── body[12] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Mark
    │   │   │   ├── args[0]: refs #144 : @primitives$ListRef[&app$Mark]
    │   │   │   └── args[1]: mark #133 : app$Mark
    │   │   ├── body[13] > let:
    │   │   │   ├── local: owners #145 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: listed #104 with T = app$Mark
    │   │   │       └── args[0]: marks #143 : @primitives$ListRef[app$Mark]
    │   │   ├── body[14] > let:
    │   │   │   ├── local: pointers #146 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: listed #105 with T = app$Mark
    │   │   │       └── args[0]: refs #144 : @primitives$ListRef[&app$Mark]
    │   │   ├── body[15] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$run with T = app$Mark
    │   │   │   ├── args[0]: mark #133 : app$Mark
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: seen #147 : app$Mark
    │   │   │       └── body[0] > let:
    │   │   │           ├── local: n #148 : @primitives$I64
    │   │   │           └── value > field:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── target: seen #147 : app$Mark
    │   │   │               └── field: n (slot 0)
    │   │   ├── body[16] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$run with T = app$Mark
    │   │   │   ├── args[0]: held #134 : &app$Mark
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: again #149 : &app$Mark
    │   │   │       └── body[0] > let:
    │   │   │           ├── local: stays #150 : &app$Mark
    │   │   │           └── value: again #149 : &app$Mark
    │   │   └── body[17] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[100] > type:
    │   │   ├── name: Arrow #107
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[101] > verb:
    │   │   ├── signature: Arrow(@primitives$I64) #108
    │   │   ├── params[0]: tip #151 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Arrow
    │   │       └── fields[0] > field:
    │   │           ├── name: tip (slot 0)
    │   │           └── value: tip #151 : @primitives$I64
    │   ├── decls[102] > type:
    │   │   ├── name: Armory #109
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[103] > verb:
    │   │   ├── signature: Armory(^T #Type) #110
    │   │   └── body: checked per instance
    │   ├── decls[104] > verb:
    │   │   ├── signature: Armory(&T #Type) #111
    │   │   └── body: checked per instance
    │   ├── decls[105] > alias:
    │   │   ├── name: Stocked #112
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[106] > alias:
    │   │   ├── name: Lent #113
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[107] > type:
    │   │   ├── name: Vault #114
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[108] > type:
    │   │   ├── name: Quiver #115
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[109] > verb:
    │   │   ├── signature: Quiver() #116
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Quiver
    │   │       └── fields[0] > field:
    │   │           ├── name: arrows (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$ArrayRef[app$Arrow, 2]
    │   │               ├── ctor: @primitives$ArrayRef.roaming with T = app$Arrow, n = 2
    │   │               └── args[0] > array:
    │   │                   ├── type: @concepts$Array[app$Arrow, 2]
    │   │                   ├── items[0] > construct:
    │   │                   │   ├── type: app$Arrow
    │   │                   │   ├── ctor: Arrow #108
    │   │                   │   └── args[0] > construct:
    │   │                   │       ├── type: @primitives$I64
    │   │                   │       ├── ctor: @primitives$I64
    │   │                   │       └── args[0]: 1 : @concepts$Int
    │   │                   └── items[1] > construct:
    │   │                       ├── type: app$Arrow
    │   │                       ├── ctor: Arrow #108
    │   │                       └── args[0] > construct:
    │   │                           ├── type: @primitives$I64
    │   │                           ├── ctor: @primitives$I64
    │   │                           └── args[0]: 2 : @concepts$Int
    │   ├── decls[110] > type:
    │   │   ├── name: Sheath #117
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[111] > type:
    │   │   ├── name: Pin #118
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[112] > alias:
    │   │   ├── name: Lending #119
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[113] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #120
    │   │   └── body: checked per instance
    │   ├── decls[114] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #121
    │   │   └── body: checked per instance
    │   ├── decls[115] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #122
    │   │   └── body: checked per instance
    │   ├── decls[116] > verb:
    │   │   ├── signature: @primitives$Unit ownerLists() #123
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: kept #152 : app$Armory[app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Armory[app$Arrow]
    │   │   │       ├── ctor: Armory #110 with T = app$Arrow
    │   │   │       └── args[0]: type ^app$Arrow : Type
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0] > field:
    │   │   │   │   ├── type: @primitives$ListRef[app$Arrow]
    │   │   │   │   ├── target: kept #152 : app$Armory[app$Arrow]
    │   │   │   │   └── field: racks (slot 0)
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #108
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: first #153 : app$Arrow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #108
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 6 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: lent #154 : app$Armory[&app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Armory[&app$Arrow]
    │   │   │       ├── ctor: Armory #111 with T = app$Arrow
    │   │   │       └── args[0]: type &app$Arrow : Type
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0] > field:
    │   │   │   │   ├── type: @primitives$ListRef[&app$Arrow]
    │   │   │   │   ├── target: lent #154 : app$Armory[&app$Arrow]
    │   │   │   │   └── field: racks (slot 0)
    │   │   │   └── args[1]: first #153 : app$Arrow
    │   │   ├── body[5] > let:
    │   │   │   ├── local: values #155 : @primitives$ListRef[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[@primitives$I64]
    │   │   │       ├── ctor: @primitives$ListRef with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = @primitives$I64
    │   │   │   ├── args[0]: values #155 : @primitives$ListRef[@primitives$I64]
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 4 : @concepts$Int
    │   │   ├── body[7] > let:
    │   │   │   ├── local: owned #156 : @primitives$ListRef[app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[app$Arrow]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Arrow
    │   │   │       └── args[0]: type ^app$Arrow : Type
    │   │   ├── body[8] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0]: owned #156 : @primitives$ListRef[app$Arrow]
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #108
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[9] > let:
    │   │   │   ├── local: taken #157 : ^app$Arrow
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── callee: @primitives$remove with T = app$Arrow
    │   │   │       ├── args[0]: owned #156 : @primitives$ListRef[app$Arrow]
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[10] > let:
    │   │   │   ├── local: total #158 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: @operators$add
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── callee: tallied #120 with T = @primitives$I64
    │   │   │       │   └── args[0]: values #155 : @primitives$ListRef[@primitives$I64]
    │   │   │       └── args[1] > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0] > call:
    │   │   │           │   ├── type: @primitives$I64
    │   │   │           │   ├── callee: tallied #121 with T = app$Arrow
    │   │   │           │   └── args[0] > field:
    │   │   │           │       ├── type: @primitives$ListRef[app$Arrow]
    │   │   │           │       ├── target: kept #152 : app$Armory[app$Arrow]
    │   │   │           │       └── field: racks (slot 0)
    │   │   │           └── args[1] > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: tallied #122 with T = app$Arrow
    │   │   │               └── args[0] > field:
    │   │   │                   ├── type: @primitives$ListRef[&app$Arrow]
    │   │   │                   ├── target: lent #154 : app$Armory[&app$Arrow]
    │   │   │                   └── field: racks (slot 0)
    │   │   ├── body[11] > let:
    │   │   │   ├── local: quiver #159 : app$Quiver
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Quiver
    │   │   │       ├── ctor: Quiver #116
    │   │   │       └── args:
    │   │   └── body[12] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[117] > type:
    │   │   ├── name: Bow #126
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[118] > verb:
    │   │   ├── signature: Bow() #127
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Bow
    │   │       └── fields[0] > field:
    │   │           ├── name: _arrows (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 3 : @concepts$Int
    │   ├── decls[119] > verb:
    │   │   ├── signature: @primitives$Unit fire(this app$Bow) mut #128
    │   │   ├── params[0]: this #160 : app$Bow
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── target: this #160 : app$Bow
    │   │   │   │   └── field: _arrows (slot 0)
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 2 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[120] > verb:
    │   │   ├── signature: @primitives$Unit volley(this T) mut #129
    │   │   └── body: checked per instance
    │   ├── decls[121] > type:
    │   │   ├── name: Gunrack #130
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[122] > alias:
    │   │   ├── name: Arrayed #131
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[123] > alias:
    │   │   ├── name: Pointed #132
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[124] > type:
    │   │   ├── name: Scoreboard #136
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[125] > verb:
    │   │   ├── signature: Scoreboard() #137
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Scoreboard
    │   │       └── fields[0] > field:
    │   │           ├── name: count (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[126] > verb:
    │   │   ├── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #138
    │   │   ├── params[0]: left #161 : app$Scoreboard
    │   │   ├── params[1]: right #162 : app$Scoreboard
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Scoreboard
    │   │       ├── ctor: Scoreboard #137
    │   │       └── args:
    │   ├── decls[127] > verb:
    │   │   ├── signature: T merged(T) #139
    │   │   └── body: checked per instance
    │   ├── decls[128] > verb:
    │   │   ├── signature: @primitives$Unit salvo(this T) mut #141
    │   │   └── body: checked per instance
    │   ├── decls[129] > type:
    │   │   ├── name: Medal #144
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[130] > verb:
    │   │   ├── signature: Medal(T) #145
    │   │   └── body: checked per instance
    │   ├── decls[131] > verb:
    │   │   ├── signature: @primitives$Unit shine(this app$Medal[T]) #146
    │   │   └── body: checked per instance
    │   ├── decls[132] > verb:
    │   │   ├── signature: @primitives$Unit buffed(T) #147
    │   │   └── body: checked per instance
    │   ├── decls[133] > verb:
    │   │   ├── signature: @primitives$Unit armed() #148
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: bow #163 : app$Bow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Bow
    │   │   │       ├── ctor: Bow #127
    │   │   │       └── args:
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volley #129 with T = app$Bow
    │   │   │   └── args[0]: bow #163 : app$Bow
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: salvo #141 with T = app$Bow
    │   │   │   └── args[0]: bow #163 : app$Bow
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: app$Scoreboard
    │   │   │   ├── callee: merged #139 with T = app$Scoreboard
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Scoreboard
    │   │   │       ├── ctor: Scoreboard #137
    │   │   │       └── args:
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: buffed #147 with T = app$Medal[@primitives$I64]
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Medal[@primitives$I64]
    │   │   │       ├── ctor: Medal #145 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[134] > type:
    │   │   ├── name: Level #149
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[135] > verb:
    │   │   ├── signature: Level(@primitives$I64) #150
    │   │   ├── params[0]: value #164 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Level
    │   │       └── fields[0] > field:
    │   │           ├── name: value (slot 0)
    │   │           └── value: value #164 : @primitives$I64
    │   ├── decls[136] > type:
    │   │   ├── name: Knob #151
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[137] > verb:
    │   │   ├── signature: Knob(app$Level) #152
    │   │   ├── params[0]: level #165 : app$Level
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Knob
    │   │       └── fields[0] > field:
    │   │           ├── name: level (slot 0)
    │   │           └── value: level #165 : app$Level
    │   ├── decls[138] > verb:
    │   │   ├── signature: @primitives$I64 sense(&app$Knob) #153
    │   │   ├── params[0]: knob #166 : &app$Knob
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target: knob #166 : &app$Knob
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[139] > verb:
    │   │   ├── signature: @primitives$Unit turn(this app$Level) mut #154
    │   │   ├── params[0]: this #167 : app$Level
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── target: this #167 : app$Level
    │   │   │   │   └── field: value (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: @operators$add
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── target: this #167 : app$Level
    │   │   │       │   └── field: value (slot 0)
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[140] > verb:
    │   │   ├── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #155
    │   │   ├── params[0]: count #168 : @primitives$I64
    │   │   ├── params[1]: body #169 : @concepts$Block[@primitives$I64]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0]: count #168 : @primitives$I64
    │   │   │   └── args[1]: body #169 : @concepts$Block[@primitives$I64]
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[141] > verb:
    │   │   ├── signature: @primitives$Unit branched(@primitives$Bool) #156
    │   │   ├── params[0]: flag #170 : @primitives$Bool
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #171 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #152
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #172 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #152
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #173 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #152
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #174 : &app$Knob
    │   │   │   └── value: knob #171 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #175 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #153
    │   │   │           └── args[0]: view #174 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #176 : &app$Knob
    │   │   │   └── value: spare #172 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: flag #170 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > assign:
    │   │   │       ├── target: other #176 : &app$Knob
    │   │   │       └── value: third #173 : app$Knob
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #154
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #176 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[8] > assign:
    │   │   │   ├── target: other #176 : &app$Knob
    │   │   │   └── value: view #174 : &app$Knob
    │   │   ├── body[9] > assign:
    │   │   │   ├── target: other #176 : &app$Knob
    │   │   │   └── value: spare #172 : app$Knob
    │   │   ├── body[10] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #154
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #176 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[11] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[142] > verb:
    │   │   ├── signature: @primitives$Unit looped() #157
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #177 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #152
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #178 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #152
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #179 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #152
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #180 : &app$Knob
    │   │   │   └── value: knob #177 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #181 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #153
    │   │   │           └── args[0]: view #180 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #182 : &app$Knob
    │   │   │   └── value: spare #178 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #155
    │   │   │   ├── args[0] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 2 : @concepts$Int
    │   │   │   ├── args[1] > block[0] > do > call:
    │   │   │   │   ├── type: @primitives$Unit
    │   │   │   │   ├── callee: turn #154
    │   │   │   │   └── args[0] > field:
    │   │   │   │       ├── type: app$Level
    │   │   │   │       ├── target: other #182 : &app$Knob
    │   │   │   │       └── field: level (slot 0)
    │   │   │   └── args[1] > block[1] > assign:
    │   │   │       ├── target: other #182 : &app$Knob
    │   │   │       └── value: third #179 : app$Knob
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[143] > type:
    │   │   ├── name: Grip #158
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[144] > verb:
    │   │   ├── signature: Grip(&app$Knob) #159
    │   │   ├── params[0]: knob #183 : &app$Knob
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Grip
    │   │       └── fields[0] > field:
    │   │           ├── name: knob (slot 0)
    │   │           └── value: knob #183 : &app$Knob
    │   ├── decls[145] > verb:
    │   │   ├── signature: @primitives$Unit squeeze(this app$Grip) mut #160
    │   │   ├── params[0]: this #184 : app$Grip
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #154
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: this #184 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[146] > verb:
    │   │   ├── signature: @primitives$Unit gripped() #161
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #185 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #152
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #186 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #152
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #187 : &app$Knob
    │   │   │   └── value: knob #185 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: grip #188 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #159
    │   │   │       └── args[0]: spare #186 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #189 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #153
    │   │   │           └── args[0]: view #187 : &app$Knob
    │   │   ├── body[5] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #154
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: grip #188 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: squeeze #160
    │   │   │   └── args[0]: grip #188 : app$Grip
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[147] > verb:
    │   │   ├── signature: @primitives$I64 feel(app$Grip) #162
    │   │   ├── params[0]: grip #190 : app$Grip
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target > field:
    │   │       │   │   ├── type: &app$Knob
    │   │       │   │   ├── target: grip #190 : app$Grip
    │   │       │   │   └── field: knob (slot 0)
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[148] > verb:
    │   │   ├── signature: @primitives$Unit felt() #163
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #191 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #152
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #192 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #152
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: grip #193 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #159
    │   │   │       └── args[0]: spare #192 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #194 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: feel #162
    │   │   │           └── args[0]: grip #193 : app$Grip
    │   │   ├── body[4] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: app$Level
    │   │   │   │   ├── target: knob #191 : app$Knob
    │   │   │   │   └── field: level (slot 0)
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Level
    │   │   │       ├── ctor: Level #150
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[149] > type:
    │   │   ├── name: Dock #164
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[150] > verb:
    │   │   ├── signature: @primitives$I64 docked(&app$Dock) #165
    │   │   ├── params[0]: dock #195 : &app$Dock
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 1 : @concepts$Int
    │   ├── decls[151] > verb:
    │   │   ├── signature: @primitives$Unit bound() #166
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: dock #196 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: other #197 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #198 : &app$Dock
    │   │   │   └── value: dock #196 : app$Dock
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #199 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: docked #165
    │   │   │           └── args[0]: view #198 : &app$Dock
    │   │   ├── body[4] > let:
    │   │   │   ├── local: n #202 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: other #197 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #200 : app$Level <- full
    │   │   │       │   ├── body[0] > do > call:
    │   │   │       │   │   ├── type: @primitives$Unit
    │   │   │       │   │   ├── callee: turn #154
    │   │   │       │   │   └── args[0]: l #200 : app$Level
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #201 : @primitives$I64 <- empty
    │   │   │           └── body[0] > return: u #201 : @primitives$I64
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[152] > verb:
    │   │   ├── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #167
    │   │   ├── params[0]: this #203 : app$Knob
    │   │   ├── params[1]: other #204 : &app$Knob
    │   │   ├── body[0] > let:
    │   │   │   ├── local: seen #205 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #153
    │   │   │           └── args[0]: other #204 : &app$Knob
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #154
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: this #203 : app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[153] > verb:
    │   │   ├── signature: @primitives$Unit shared() #168
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #206 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #152
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #207 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #152
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: share #167
    │   │   │   ├── args[0]: knob #206 : app$Knob
    │   │   │   └── args[1]: spare #207 : app$Knob
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[154] > verb:
    │   │   ├── signature: @primitives$Unit arms() #169
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #208 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #152
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #209 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #152
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #150
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #210 : &app$Knob
    │   │   │   └── value: knob #208 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #211 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #153
    │   │   │           └── args[0]: view #210 : &app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: other #212 : &app$Knob
    │   │   │   └── value: spare #209 : app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: dock #213 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: empty
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 0 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: n #216 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: dock #213 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #214 : app$Level <- full
    │   │   │       │   ├── body[0] > assign:
    │   │   │       │   │   ├── target: other #212 : &app$Knob
    │   │   │       │   │   └── value: view #210 : &app$Knob
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #215 : @primitives$I64 <- empty
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: turn #154
    │   │   │           │   └── args[0] > field:
    │   │   │           │       ├── type: app$Level
    │   │   │           │       ├── target: other #212 : &app$Knob
    │   │   │           │       └── field: level (slot 0)
    │   │   │           └── body[1] > return: u #215 : @primitives$I64
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[155] > verb:
    │   │   ├── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #170
    │   │   ├── params[0]: n #217 : @primitives$I64
    │   │   └── body[0] > return: n #217 : @primitives$I64
    │   └── decls[156] > verb:
    │       ├── signature: @primitives$Unit settledFirst() #171
    │       ├── params:
    │       ├── body[0] > let:
    │       │   ├── local: knob #218 : app$Knob
    │       │   └── value > construct:
    │       │       ├── type: app$Knob
    │       │       ├── ctor: Knob #152
    │       │       └── args[0] > construct:
    │       │           ├── type: app$Level
    │       │           ├── ctor: Level #150
    │       │           └── args[0] > construct:
    │       │               ├── type: @primitives$I64
    │       │               ├── ctor: @primitives$I64
    │       │               └── args[0]: 1 : @concepts$Int
    │       ├── body[1] > let:
    │       │   ├── local: view #219 : &app$Knob
    │       │   └── value: knob #218 : app$Knob
    │       ├── body[2] > let:
    │       │   ├── local: halved #221 : @primitives$I64
    │       │   └── value > spawn:
    │       │       ├── type: @primitives$I64
    │       │       └── call > call:
    │       │           ├── type: @primitives$I64
    │       │           ├── callee: halving #170
    │       │           ├── args[0] > construct:
    │       │           │   ├── type: @primitives$I64
    │       │           │   ├── ctor: @primitives$I64
    │       │           │   └── args[0]: 4 : @concepts$Int
    │       │           └── handler:
    │       │               ├── binder: e #220 : @primitives$String
    │       │               ├── body[0] > assign:
    │       │               │   ├── target > field:
    │       │               │   │   ├── type: app$Level
    │       │               │   │   ├── target: knob #218 : app$Knob
    │       │               │   │   └── field: level (slot 0)
    │       │               │   └── value > construct:
    │       │               │       ├── type: app$Level
    │       │               │       ├── ctor: Level #150
    │       │               │       └── args[0] > construct:
    │       │               │           ├── type: @primitives$I64
    │       │               │           ├── ctor: @primitives$I64
    │       │               │           └── args[0]: 0 : @concepts$Int
    │       │               └── body[1] > resolve > construct:
    │       │                   ├── type: @primitives$I64
    │       │                   ├── ctor: @primitives$I64
    │       │                   └── args[0]: 0 : @concepts$Int
    │       ├── body[3] > let:
    │       │   ├── local: n #222 : @primitives$I64
    │       │   └── value: halved #221 : @primitives$I64
    │       ├── body[4] > let:
    │       │   ├── local: seen #223 : @primitives$I64
    │       │   └── value > spawn:
    │       │       ├── type: @primitives$I64
    │       │       └── call > call:
    │       │           ├── type: @primitives$I64
    │       │           ├── callee: sense #153
    │       │           └── args[0]: view #219 : &app$Knob
    │       └── body[5] > return > construct:
    │           ├── type: @primitives$Unit
    │           ├── ctor: @primitives$Unit
    │           └── args:
    ├── packages[1] > package:
    │   ├── name: shapes
    │   ├── decls[0] > alias:
    │   │   ├── name: Float #172
    │   │   └── target: @primitives$F64
    │   ├── decls[1] > alias:
    │   │   ├── name: Unit #173
    │   │   └── target: @primitives$Unit
    │   ├── decls[2] > alias:
    │   │   ├── name: String #174
    │   │   └── target: @primitives$String
    │   ├── decls[3] > type:
    │   │   ├── name: Vec2 #175
    │   │   ├── kind: value
    │   │   ├── struct[0]: x : @primitives$F64
    │   │   └── struct[1]: y : @primitives$F64
    │   ├── decls[4] > verb:
    │   │   ├── signature: Vec2(@primitives$F64, @primitives$F64) #176
    │   │   ├── params[0]: x #224 : @primitives$F64
    │   │   ├── params[1]: y #225 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #224 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #225 : @primitives$F64
    │   ├── decls[5] > verb:
    │   │   ├── signature: Vec2.zero() #177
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
    │   │   ├── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #178
    │   │   ├── params[0]: x #228 : @primitives$F64
    │   │   ├── params[1]: y #229 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #228 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #229 : @primitives$F64
    │   ├── decls[7] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #179
    │   │   ├── params[0]: left #230 : shapes$Vec2
    │   │   ├── params[1]: right #231 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #176
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$add
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: left #230 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: right #231 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #230 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #231 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[8] > verb:
    │   │   ├── signature: shapes$Vec2 ~(shapes$Vec2) #180
    │   │   ├── params[0]: value #232 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #176
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$negate
    │   │       │   └── args[0] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: value #232 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$negate
    │   │           └── args[0] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: value #232 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[9] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #181
    │   │   ├── params[0]: left #233 : shapes$Vec2
    │   │   ├── params[1]: right #234 : @concepts$Float
    │   │   └── body[0] > return > op:
    │   │       ├── type: shapes$Vec2
    │   │       ├── op: +
    │   │       ├── impl: + #179
    │   │       ├── left: left #233 : shapes$Vec2
    │   │       └── right > construct:
    │   │           ├── type: shapes$Vec2
    │   │           ├── ctor: Vec2 #184
    │   │           └── args[0]: right #234 : @concepts$Float
    │   ├── decls[10] > verb:
    │   │   ├── signature: @primitives$F64 length(this shapes$Vec2) #182
    │   │   ├── params[0]: this #235 : shapes$Vec2
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$multiply
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: this #235 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: this #235 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$multiply
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: this #235 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: this #235 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[11] > verb:
    │   │   ├── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #183
    │   │   ├── params[0]: this #236 : shapes$Vec2
    │   │   ├── params[1]: by #237 : @primitives$F64
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #236 : shapes$Vec2
    │   │   │   │   └── field: x (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #236 : shapes$Vec2
    │   │   │       │   └── field: x (slot 0)
    │   │   │       └── args[1]: by #237 : @primitives$F64
    │   │   ├── body[1] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #236 : shapes$Vec2
    │   │   │   │   └── field: y (slot 1)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #236 : shapes$Vec2
    │   │   │       │   └── field: y (slot 1)
    │   │   │       └── args[1]: by #237 : @primitives$F64
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[12] > verb:
    │   │   ├── signature: implicit Vec2(@concepts$Float) #184
    │   │   ├── params[0]: value #238 : @concepts$Float
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value > construct:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── ctor: @primitives$F64
    │   │       │       └── args[0]: value #238 : @concepts$Float
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: value #238 : @concepts$Float
    │   ├── decls[13] > type:
    │   │   ├── name: Shape #185
    │   │   ├── kind: reference
    │   │   ├── variant[0]: circle : @primitives$F64
    │   │   ├── variant[1]: square : @primitives$F64
    │   │   └── variant[2]: point : shapes$Vec2
    │   ├── decls[14] > type:
    │   │   ├── name: Corner #186
    │   │   ├── kind: value
    │   │   ├── enum[0]: topLeft
    │   │   ├── enum[1]: topRight
    │   │   ├── enum[2]: bottomLeft
    │   │   └── enum[3]: bottomRight
    │   ├── decls[15] > enum_map:
    │   │   ├── map: shapes$Corner.label #187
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
    │   │   ├── name: Meters #188
    │   │   ├── kind: value
    │   │   └── struct[0]: _value : @primitives$F64
    │   ├── decls[17] > verb:
    │   │   ├── signature: Meters(@primitives$F64) #189
    │   │   ├── params[0]: value #239 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Meters
    │   │       └── fields[0] > field:
    │   │           ├── name: _value (slot 0)
    │   │           └── value: value #239 : @primitives$F64
    │   ├── decls[18] > verb:
    │   │   ├── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #190
    │   │   ├── params[0]: left #240 : shapes$Meters
    │   │   ├── params[1]: right #241 : shapes$Meters
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Meters
    │   │       ├── ctor: Meters #189
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #240 : shapes$Meters
    │   │           │   └── field: _value (slot 0)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #241 : shapes$Meters
    │   │               └── field: _value (slot 0)
    │   ├── decls[19] > verb:
    │   │   ├── signature: @primitives$F64 inFeet(shapes$Meters) #191
    │   │   ├── params[0]: distance #242 : shapes$Meters
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$multiply
    │   │       ├── args[0] > field:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── target: distance #242 : shapes$Meters
    │   │       │   └── field: _value (slot 0)
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 3.28 : @concepts$Float
    │   ├── decls[20] > verb:
    │   │   ├── signature: @primitives$F64 _half(@primitives$F64) #192
    │   │   ├── params[0]: value #243 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$divide
    │   │       ├── args[0]: value #243 : @primitives$F64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 2.0 : @concepts$Float
    │   ├── decls[21] > verb:
    │   │   ├── signature: @primitives$F64 area(&shapes$Shape) #193
    │   │   ├── params[0]: shape #244 : &shapes$Shape
    │   │   └── body[0] > return > match:
    │   │       ├── type: @primitives$F64
    │   │       ├── scrutinees[0]: shape #244 : &shapes$Shape
    │   │       ├── arms[0] > arm:
    │   │       │   ├── patterns[0]: r #245 : @primitives$F64 <- circle
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: @operators$multiply
    │   │       │       ├── args[0]: r #245 : @primitives$F64
    │   │       │       └── args[1]: r #245 : @primitives$F64
    │   │       ├── arms[1] > arm:
    │   │       │   ├── patterns[0]: s #246 : @primitives$F64 <- square
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: _half #192
    │   │       │       └── args[0] > call:
    │   │       │           ├── type: @primitives$F64
    │   │       │           ├── callee: @operators$add
    │   │       │           ├── args[0]: s #246 : @primitives$F64
    │   │       │           └── args[1]: s #246 : @primitives$F64
    │   │       └── arms[2] > arm:
    │   │           ├── patterns[0]: point
    │   │           └── body[0] > return > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: 0.0 : @concepts$Float
    │   ├── decls[22] > verb:
    │   │   ├── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #194
    │   │   └── body: checked per instance
    │   └── decls[23] > verb:
    │       ├── signature: implicit @primitives$String(shapes$Vec2) #195
    │       ├── params[0]: v #247 : shapes$Vec2
    │       └── body[0] > return > construct:
    │           ├── type: @primitives$String
    │           ├── ctor: @primitives$String
    │           └── args[0]: "vec2" : @concepts$String
    ├── instances[0] > instance:
    │   ├── of: each #5 with T = app$Lamp
    │   ├── params[0]: values #317 : &@primitives$ListRef[app$Lamp]
    │   ├── params[1]: body #318 : @concepts$Block[app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = app$Lamp
    │   │   │   └── args[0]: values #317 : &@primitives$ListRef[app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #319 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = app$Lamp
    │   │           │   ├── target: values #317 : &@primitives$ListRef[app$Lamp]
    │   │           │   └── args[0]: position #319 : @primitives$I64
    │   │           └── args[1]: body #318 : @concepts$Block[app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[1] > instance:
    │   ├── of: each #6 with T = app$Lamp
    │   ├── params[0]: values #314 : &@primitives$ListRef[&app$Lamp]
    │   ├── params[1]: body #315 : @concepts$Block[&app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = app$Lamp
    │   │   │   └── args[0]: values #314 : &@primitives$ListRef[&app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #316 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: &app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = app$Lamp
    │   │           │   ├── target: values #314 : &@primitives$ListRef[&app$Lamp]
    │   │           │   └── args[0]: position #316 : @primitives$I64
    │   │           └── args[1]: body #315 : @concepts$Block[&app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[2] > instance:
    │   ├── of: Crate #18 with T = @primitives$I64
    │   ├── params[0]: held #306 : ^@primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Crate[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #306 : @primitives$I64
    ├── instances[3] > instance:
    │   ├── of: Crate #18 with T = app$Gauge
    │   ├── params[0]: held #313 : ^app$Gauge
    │   └── body[0] > return > init:
    │       ├── type: app$Crate[app$Gauge]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #313 : app$Gauge
    ├── instances[4] > instance:
    │   ├── of: Slot #20 with T = @primitives$I64
    │   ├── params[0]: held #310 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Slot[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #310 : @primitives$I64
    ├── instances[5] > instance:
    │   ├── of: Pointer #22 with T = app$Gauge
    │   ├── params[0]: at #308 : &app$Gauge
    │   └── body[0] > return > init:
    │       ├── type: app$Pointer[app$Gauge]
    │       └── fields[0] > field:
    │           ├── name: at (slot 0)
    │           └── value: at #308 : &app$Gauge
    ├── instances[6] > instance:
    │   ├── of: packed #23 with T = @primitives$I64
    │   ├── params[0]: held #311 : ^@primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[@primitives$I64]
    │       ├── ctor: Crate #18 with T = @primitives$I64
    │       └── args[0]: held #311 : @primitives$I64
    ├── instances[7] > instance:
    │   ├── of: packed #23 with T = app$Gauge
    │   ├── params[0]: held #312 : ^app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[app$Gauge]
    │       ├── ctor: Crate #18 with T = app$Gauge
    │       └── args[0]: held #312 : app$Gauge
    ├── instances[8] > instance:
    │   ├── of: slotted #24 with T = @primitives$I64
    │   ├── params[0]: held #309 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Slot[@primitives$I64]
    │       ├── ctor: Slot #20 with T = @primitives$I64
    │       └── args[0]: held #309 : @primitives$I64
    ├── instances[9] > instance:
    │   ├── of: touched #25 with T = app$Gauge
    │   ├── params[0]: at #307 : &app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[10] > instance:
    │   ├── of: widened #26 with T = @primitives$I64
    │   ├── params[0]: held #305 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[@primitives$I64]
    │       ├── ctor: Crate #18 with T = @primitives$I64
    │       └── args[0]: held #305 : @primitives$I64
    ├── instances[11] > instance:
    │   ├── of: forwarded #27 with T = app$Gauge
    │   ├── params[0]: at #304 : &app$Gauge
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: touched #25 with T = app$Gauge
    │       └── args[0]: at #304 : &app$Gauge
    ├── instances[12] > instance:
    │   ├── of: anywhere #28 with T = app$Gauge
    │   ├── params[0]: at #302 : &app$Gauge
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: counted #29 with T = app$Gauge
    │       └── args[0]: at #302 : &app$Gauge
    ├── instances[13] > instance:
    │   ├── of: counted #29 with T = app$Gauge
    │   ├── params[0]: x #303 : app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[14] > instance:
    │   ├── of: weighed #30 with S = @primitives$I64
    │   ├── params[0]: this #300 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[15] > instance:
    │   ├── of: weighed #30 with S = app$Gauge
    │   ├── params[0]: this #301 : app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[16] > instance:
    │   ├── of: pick #43 with T = @primitives$F64
    │   ├── params[0]: first #286 : @primitives$F64
    │   ├── params[1]: second #287 : @primitives$F64
    │   ├── params[2]: takeFirst #288 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #289 : @primitives$F64
    │   │   └── value: second #287 : @primitives$F64
    │   ├── body[1] > let:
    │   │   ├── local: ran #290 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #38
    │   │       ├── args[0]: takeFirst #288 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #289 : @primitives$F64
    │   │           └── value: first #286 : @primitives$F64
    │   └── body[2] > return: chosen #289 : @primitives$F64
    ├── instances[17] > instance:
    │   ├── of: pick #43 with T = @primitives$I64
    │   ├── params[0]: first #291 : @primitives$I64
    │   ├── params[1]: second #292 : @primitives$I64
    │   ├── params[2]: takeFirst #293 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #294 : @primitives$I64
    │   │   └── value: second #292 : @primitives$I64
    │   ├── body[1] > let:
    │   │   ├── local: ran #295 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #38
    │   │       ├── args[0]: takeFirst #293 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #294 : @primitives$I64
    │   │           └── value: first #291 : @primitives$I64
    │   └── body[2] > return: chosen #294 : @primitives$I64
    ├── instances[18] > instance:
    │   ├── of: Pair #45 with T = @primitives$F64
    │   ├── params[0]: left #296 : @primitives$F64
    │   ├── params[1]: right #297 : @primitives$F64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$F64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #296 : @primitives$F64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #297 : @primitives$F64
    ├── instances[19] > instance:
    │   ├── of: Pair #45 with T = @primitives$I64
    │   ├── params[0]: left #298 : @primitives$I64
    │   ├── params[1]: right #299 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$I64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #298 : @primitives$I64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #299 : @primitives$I64
    ├── instances[20] > instance:
    │   ├── of: sum #46 with T = @primitives$F64
    │   ├── params[0]: pair #284 : app$Pair[@primitives$F64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$F64
    │       ├── callee: @operators$add
    │       ├── args[0] > field:
    │       │   ├── type: @primitives$F64
    │       │   ├── target: pair #284 : app$Pair[@primitives$F64]
    │       │   └── field: left (slot 0)
    │       └── args[1] > field:
    │           ├── type: @primitives$F64
    │           ├── target: pair #284 : app$Pair[@primitives$F64]
    │           └── field: right (slot 1)
    ├── instances[21] > instance:
    │   ├── of: sum #46 with T = @primitives$I64
    │   ├── params[0]: pair #285 : app$Pair[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @operators$add
    │       ├── args[0] > field:
    │       │   ├── type: @primitives$I64
    │       │   ├── target: pair #285 : app$Pair[@primitives$I64]
    │       │   └── field: left (slot 0)
    │       └── args[1] > field:
    │           ├── type: @primitives$I64
    │           ├── target: pair #285 : app$Pair[@primitives$I64]
    │           └── field: right (slot 1)
    ├── instances[22] > instance:
    │   ├── of: elementCount #47 with T = @primitives$I64, n = 3
    │   ├── params[0]: values #283 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[23] > instance:
    │   ├── of: measured #48 with n = 3
    │   ├── params[0]: values #282 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[24] > instance:
    │   ├── of: relayed #49 with n = 3
    │   ├── params[0]: values #278 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: measured #48 with n = 3
    │       ├── args[0]: values #278 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: n = 3 : @concepts$Int
    ├── instances[25] > instance:
    │   ├── of: forwarded #50 with count = 3
    │   ├── params[0]: values #277 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: relayed #49 with n = 3
    │       ├── args[0]: values #277 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: count = 3 : @concepts$Int
    ├── instances[26] > instance:
    │   ├── of: sizedLike #51 with n = 3
    │   ├── params[0]: values #279 : @primitives$Array[@primitives$I64, 3]
    │   ├── body[0] > let:
    │   │   ├── local: measure #281 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │   └── value > lambda:
    │   │       ├── type: [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │       ├── params[0]: held #280 : @primitives$Array[@primitives$I64, 3]
    │   │       └── body[0] > return > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: n = 3 : @concepts$Int
    │   └── body[1] > return > call_value:
    │       ├── type: @primitives$I64
    │       ├── callee: measure #281 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │       └── args[0]: values #279 : @primitives$Array[@primitives$I64, 3]
    ├── instances[27] > instance:
    │   ├── of: Holder #60 with T = @primitives$I64
    │   ├── params[0]: item #276 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Holder[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: item (slot 0)
    │           └── value: item #276 : @primitives$I64
    ├── instances[28] > instance:
    │   ├── of: relayed #61 with T = @primitives$I64
    │   ├── params[0]: seed #274 : ^@primitives$I64
    │   ├── body[0] > let:
    │   │   ├── local: kept #275 : @primitives$I64
    │   │   └── value: seed #274 : @primitives$I64
    │   └── body[1] > return: kept #275 : @primitives$I64
    ├── instances[29] > instance:
    │   ├── of: relayed #61 with T = shapes$Shape
    │   ├── params[0]: seed #272 : ^shapes$Shape
    │   ├── body[0] > let:
    │   │   ├── local: kept #273 : ^shapes$Shape
    │   │   └── value: seed #272 : shapes$Shape
    │   └── body[1] > return: kept #273 : shapes$Shape
    ├── instances[30] > instance:
    │   ├── of: zeroed #62 with T = @primitives$I64
    │   ├── params[0]: like #270 : @primitives$I64
    │   ├── body[0] > let:
    │   │   ├── local: made #271 : @primitives$I64
    │   │   └── value > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 0 : @concepts$Int
    │   └── body[1] > return: made #271 : @primitives$I64
    ├── instances[31] > instance:
    │   ├── of: Pair.zeros #71 with T = @primitives$I32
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
    │   ├── of: Pair.zeros #71 with T = @primitives$I64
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
    │   ├── of: Rack #75 with T = @primitives$I64
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Rack[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: duos (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[app$Duo[@primitives$I64]]
    │               ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │               └── args[0]: type ^app$Duo[@primitives$I64] : Type
    ├── instances[34] > instance:
    │   ├── of: Tally #76 with T = @primitives$Array[@primitives$I64, 4], n = 4
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[@primitives$Array[@primitives$I64, 4], 4]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[35] > instance:
    │   ├── of: Tally #76 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[36] > instance:
    │   ├── of: Tally #76 with T = [@primitives$I64|@primitives$F64], n = 1
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[[@primitives$I64|@primitives$F64], 1]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[37] > instance:
    │   ├── of: Tally #76 with T = app$Duo[&shapes$Shape], n = 3
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[app$Duo[&shapes$Shape], 3]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[38] > instance:
    │   ├── of: Tally #77 with T = shapes$Shape, n = 2
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[&shapes$Shape, 2]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[39] > instance:
    │   ├── of: Grid #79 with T = @primitives$I64, n = 4
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Grid[@primitives$I64, 4]
    │       └── fields[0] > field:
    │           ├── name: rows (slot 0)
    │           └── value > construct:
    │               ├── type: app$Tally[@primitives$Array[@primitives$I64, 4], 4]
    │               ├── ctor: Tally #76 with T = @primitives$Array[@primitives$I64, 4], n = 4
    │               ├── args[0]: type @primitives$Array[@primitives$I64, 4] : Type
    │               └── args[1]: n = 4 : @concepts$Int
    ├── instances[40] > instance:
    │   ├── of: emptyOf #81 with T = [@primitives$I64|@primitives$F64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │       ├── ctor: @primitives$ListRef with T = [@primitives$I64|@primitives$F64]
    │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    ├── instances[41] > instance:
    │   ├── of: emptyOf #82 with T = app$Duo[&shapes$Shape]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[app$Duo[&shapes$Shape]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[&shapes$Shape]
    │       └── args[0]: type ^app$Duo[&shapes$Shape] : Type
    ├── instances[42] > instance:
    │   ├── of: emptyOf #82 with T = app$Duo[@primitives$I64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[app$Duo[@primitives$I64]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │       └── args[0]: type ^app$Duo[@primitives$I64] : Type
    ├── instances[43] > instance:
    │   ├── of: zeroOf #83 with T = @primitives$I32
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I32
    │       ├── ctor: @primitives$I32
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[44] > instance:
    │   ├── of: zeroOf #83 with T = @primitives$I64
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[45] > instance:
    │   ├── of: sized #84 with T = app$Duo[@primitives$F64]
    │   ├── params[0]: this #267 : @primitives$I64
    │   └── body[0] > return: this #267 : @primitives$I64
    ├── instances[46] > instance:
    │   ├── of: sized #85 with T = shapes$Shape
    │   ├── params[0]: this #269 : @primitives$I64
    │   └── body[0] > return: this #269 : @primitives$I64
    ├── instances[47] > instance:
    │   ├── of: bump #86 with T = app$Duo[@primitives$I64]
    │   ├── params[0]: this #268 : @primitives$I64
    │   ├── body[0] > assign:
    │   │   ├── target: this #268 : @primitives$I64
    │   │   └── value > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0]: this #268 : @primitives$I64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 1 : @concepts$Int
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[48] > instance:
    │   ├── of: spin #92 with T = @primitives$I64
    │   ├── params[0]: n #263 : @primitives$I64
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: spin #92 with T = @primitives$I64
    │       ├── args[0]: type @primitives$I64 : Type
    │       └── args[1]: n #263 : @primitives$I64
    ├── instances[49] > instance:
    │   ├── of: markOf #96 with T = app$Mark
    │   ├── params[0]: value #262 : app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[50] > instance:
    │   ├── of: keptOf #97 with T = app$Mark
    │   ├── params[0]: value #261 : &app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[51] > instance:
    │   ├── of: modeNamed #98 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[52] > instance:
    │   ├── of: modeNamed #99 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[53] > instance:
    │   ├── of: modeNamed #100 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 3 : @concepts$Int
    ├── instances[54] > instance:
    │   ├── of: storedBy #101 with T = @primitives$I64
    │   ├── params[0]: value #260 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[55] > instance:
    │   ├── of: storedBy #102 with T = app$Mark
    │   ├── params[0]: value #259 : ^app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[56] > instance:
    │   ├── of: listed #104 with T = app$Mark
    │   ├── params[0]: values #258 : &@primitives$ListRef[app$Mark]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 3 : @concepts$Int
    ├── instances[57] > instance:
    │   ├── of: listed #105 with T = app$Mark
    │   ├── params[0]: values #257 : &@primitives$ListRef[&app$Mark]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[58] > instance:
    │   ├── of: Armory #110 with T = app$Arrow
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Armory[app$Arrow]
    │       └── fields[0] > field:
    │           ├── name: racks (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[app$Arrow]
    │               ├── ctor: @primitives$ListRef with T = app$Arrow
    │               └── args[0]: type ^app$Arrow : Type
    ├── instances[59] > instance:
    │   ├── of: Armory #111 with T = app$Arrow
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Armory[&app$Arrow]
    │       └── fields[0] > field:
    │           ├── name: racks (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[&app$Arrow]
    │               ├── ctor: @primitives$ListRef with T = app$Arrow
    │               └── args[0]: type &app$Arrow : Type
    ├── instances[60] > instance:
    │   ├── of: tallied #120 with T = @primitives$I64
    │   ├── params[0]: values #256 : &@primitives$ListRef[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = @primitives$I64
    │       └── args[0]: values #256 : &@primitives$ListRef[@primitives$I64]
    ├── instances[61] > instance:
    │   ├── of: tallied #121 with T = app$Arrow
    │   ├── params[0]: values #255 : &@primitives$ListRef[app$Arrow]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = app$Arrow
    │       └── args[0]: values #255 : &@primitives$ListRef[app$Arrow]
    ├── instances[62] > instance:
    │   ├── of: tallied #122 with T = app$Arrow
    │   ├── params[0]: values #254 : &@primitives$ListRef[&app$Arrow]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = app$Arrow
    │       └── args[0]: values #254 : &@primitives$ListRef[&app$Arrow]
    ├── instances[63] > instance:
    │   ├── of: volley #129 with T = app$Bow
    │   ├── params[0]: this #253 : app$Bow
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: fire #128
    │   │   └── args[0]: this #253 : app$Bow
    │   ├── body[1] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: fire #128
    │   │   └── args[0]: this #253 : app$Bow
    │   └── body[2] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[64] > instance:
    │   ├── of: merged #139 with T = app$Scoreboard
    │   ├── params[0]: x #251 : app$Scoreboard
    │   └── body[0] > return > op:
    │       ├── type: app$Scoreboard
    │       ├── op: +
    │       ├── impl: + #138
    │       ├── left: x #251 : app$Scoreboard
    │       └── right: x #251 : app$Scoreboard
    ├── instances[65] > instance:
    │   ├── of: salvo #141 with T = app$Bow
    │   ├── params[0]: this #252 : app$Bow
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: volley #129 with T = app$Bow
    │   │   └── args[0]: this #252 : app$Bow
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[66] > instance:
    │   ├── of: Medal #145 with T = @primitives$I64
    │   ├── params[0]: held #250 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Medal[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #250 : @primitives$I64
    ├── instances[67] > instance:
    │   ├── of: shine #146 with T = @primitives$I64
    │   ├── params[0]: this #249 : app$Medal[@primitives$I64]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[68] > instance:
    │   ├── of: buffed #147 with T = app$Medal[@primitives$I64]
    │   ├── params[0]: x #248 : app$Medal[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: shine #146 with T = @primitives$I64
    │       └── args[0]: x #248 : app$Medal[@primitives$I64]
    └── instances[69] > instance:
        ├── of: drive #194 with S = app$Steps
        ├── params[0]: this #264 : app$Steps
        ├── params[1]: step #265 : [@primitives$Bool|this app$Steps] mut
        ├── body[0] > do > call:
        │   ├── type: @primitives$Unit
        │   ├── callee: @controlflow$work with S = app$Steps, R = @primitives$Bool
        │   ├── args[0]: this #264 : app$Steps
        │   ├── args[1]: step #265 : [@primitives$Bool|this app$Steps] mut
        │   └── args[2] > lambda:
        │       ├── type: [@primitives$Bool|@primitives$Bool]
        │       ├── params[0]: result #266 : @primitives$Bool
        │       └── body[0] > return: result #266 : @primitives$Bool
        └── body[1] > return > construct:
            ├── type: @primitives$Unit
            ├── ctor: @primitives$Unit
            └── args:
