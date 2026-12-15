└── program:
    ├── packages[0] > package:
    │   ├── name: app
    │   ├── decls[0] > type:
    │   │   ├── name: Organ #1
    │   │   ├── kind: reference
    │   │   └── struct[0]: _pipes : @primitives$I64
    │   ├── decls[1] > verb:
    │   │   ├── signature: Organ() #2
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Organ
    │   │       └── fields[0] > field:
    │   │           ├── name: _pipes (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 8 : @concepts$Int
    │   ├── decls[2] > verb:
    │   │   ├── signature: Organ.stops() #3
    │   │   ├── params:
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 12 : @concepts$Int
    │   ├── decls[3] > verb:
    │   │   ├── signature: Organ.built() #4
    │   │   ├── params:
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Organ
    │   │       ├── ctor: Organ #2
    │   │       └── args:
    │   ├── decls[4] > verb:
    │   │   ├── signature: Organ.doubled(@primitives$I64) #5
    │   │   ├── params[0]: n #1 : @primitives$I64
    │   │   └── body[0] > return: n #1 : @primitives$I64
    │   ├── decls[5] > type:
    │   │   ├── name: Pedal #6
    │   │   ├── kind: reference
    │   │   ├── enum[0]: up
    │   │   └── enum[1]: down
    │   ├── decls[6] > type:
    │   │   ├── name: Console #7
    │   │   ├── kind: reference
    │   │   └── struct[0]: pedal : app$Pedal
    │   ├── decls[7] > verb:
    │   │   ├── signature: Console(^app$Pedal) #8
    │   │   ├── params[0]: pedal #2 : ^app$Pedal
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Console
    │   │       └── fields[0] > field:
    │   │           ├── name: pedal (slot 0)
    │   │           └── value: pedal #2 : app$Pedal
    │   ├── decls[8] > verb:
    │   │   ├── signature: @primitives$Unit voiced() #9
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: n #3 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: Organ.stops #3
    │   │   │       └── args:
    │   │   ├── body[1] > let:
    │   │   │   ├── local: m #4 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: Organ.doubled #5
    │   │   │       └── args[0]: n #3 : @primitives$I64
    │   │   ├── body[2] > let:
    │   │   │   ├── local: o #5 : ^app$Organ
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Organ
    │   │   │       ├── ctor: Organ.built #4
    │   │   │       └── args:
    │   │   ├── body[3] > let:
    │   │   │   ├── local: c #6 : app$Console
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Console
    │   │   │       ├── ctor: Console #8
    │   │   │       └── args[0]: .down : app$Pedal
    │   │   ├── body[4] > let:
    │   │   │   ├── local: p #7 : ^app$Pedal
    │   │   │   └── value: .up : app$Pedal
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[9] > type:
    │   │   ├── name: Lute #12
    │   │   ├── kind: value
    │   │   └── struct[0]: courses : @primitives$I64
    │   ├── decls[10] > verb:
    │   │   ├── signature: Lute() #13
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Lute
    │   │       └── fields[0] > field:
    │   │           ├── name: courses (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 6 : @concepts$Int
    │   ├── decls[11] > constant:
    │   │   ├── name: Lute.pitch #14
    │   │   ├── type: @primitives$I64
    │   │   └── value > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 440 : @concepts$Int
    │   ├── decls[12] > constant:
    │   │   ├── name: Lute.maker #15
    │   │   ├── type: @primitives$String
    │   │   └── value > construct:
    │   │       ├── type: @primitives$String
    │   │       ├── ctor: @primitives$String
    │   │       └── args[0]: "Tieffenbrucker" : @concepts$String
    │   ├── decls[13] > verb:
    │   │   ├── signature: @primitives$I64 pitchOf(T) #16
    │   │   └── body: checked per instance
    │   ├── decls[14] > verb:
    │   │   ├── signature: @primitives$Unit tuned() #17
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: p #8 : @primitives$I64
    │   │   │   └── value: Lute.pitch #14 : @primitives$I64
    │   │   ├── body[1] > let:
    │   │   │   ├── local: q #9 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: pitchOf #16 with T = app$Lute
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Lute
    │   │   │           ├── ctor: Lute #13
    │   │   │           └── args:
    │   │   ├── body[2] > let:
    │   │   │   ├── local: s #10 : @primitives$String
    │   │   │   └── value: Lute.maker #15 : @primitives$String
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[15] > verb:
    │   │   ├── signature: @primitives$I64 summed(@primitives$I64) #18
    │   │   ├── params[0]: count #11 : @primitives$I64
    │   │   ├── body[0] > let:
    │   │   │   ├── local: tally #12 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 0 : @concepts$Int
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #251
    │   │   │   ├── args[0]: count #11 : @primitives$I64
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: pass #13 : @primitives$I64
    │   │   │       └── body[0] > assign:
    │   │   │           ├── target: tally #12 : @primitives$I64
    │   │   │           └── value > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: @operators$add
    │   │   │               ├── args[0]: tally #12 : @primitives$I64
    │   │   │               └── args[1]: pass #13 : @primitives$I64
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #251
    │   │   │   ├── args[0]: count #11 : @primitives$I64
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: pass #14 : @primitives$I64
    │   │   │       └── body[0] > assign:
    │   │   │           ├── target: tally #12 : @primitives$I64
    │   │   │           └── value > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: @operators$add
    │   │   │               ├── args[0]: tally #12 : @primitives$I64
    │   │   │               └── args[1]: pass #14 : @primitives$I64
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #251
    │   │   │   ├── args[0]: count #11 : @primitives$I64
    │   │   │   └── args[1] > block[0] > assign:
    │   │   │       ├── target: tally #12 : @primitives$I64
    │   │   │       └── value > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0]: tally #12 : @primitives$I64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   └── body[4] > return: tally #12 : @primitives$I64
    │   ├── decls[16] > type:
    │   │   ├── name: Lamp #19
    │   │   ├── kind: reference
    │   │   └── struct[0]: watts : @primitives$I64
    │   ├── decls[17] > verb:
    │   │   ├── signature: Lamp(@primitives$I64) #20
    │   │   ├── params[0]: watts #15 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Lamp
    │   │       └── fields[0] > field:
    │   │           ├── name: watts (slot 0)
    │   │           └── value: watts #15 : @primitives$I64
    │   ├── decls[18] > verb:
    │   │   ├── signature: @primitives$Unit each(&@primitives$ListRef[T], @concepts$Block[T]) #21
    │   │   └── body: checked per instance
    │   ├── decls[19] > verb:
    │   │   ├── signature: @primitives$Unit each(&@primitives$ListRef[^T], @concepts$Block[T]) #22
    │   │   └── body: checked per instance
    │   ├── decls[20] > verb:
    │   │   ├── signature: @primitives$Unit each(&@primitives$ListRef[&T], @concepts$Block[&T]) #23
    │   │   └── body: checked per instance
    │   ├── decls[21] > verb:
    │   │   ├── signature: @primitives$I64 lit() #24
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: lamps #16 : @primitives$ListRef[^app$Lamp]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Lamp]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Lamp
    │   │   │       └── args[0]: type ^app$Lamp : Type
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Lamp
    │   │   │   ├── args[0]: lamps #16 : @primitives$ListRef[^app$Lamp]
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: app$Lamp
    │   │   │       ├── ctor: Lamp #20
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 40 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: total #17 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 0 : @concepts$Int
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: each #22 with T = app$Lamp
    │   │   │   ├── args[0]: lamps #16 : @primitives$ListRef[^app$Lamp]
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: lamp #18 : app$Lamp
    │   │   │       └── body[0] > assign:
    │   │   │           ├── target: total #17 : @primitives$I64
    │   │   │           └── value > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: @operators$add
    │   │   │               ├── args[0]: total #17 : @primitives$I64
    │   │   │               └── args[1] > field:
    │   │   │                   ├── type: @primitives$I64
    │   │   │                   ├── target: lamp #18 : app$Lamp
    │   │   │                   └── field: watts (slot 0)
    │   │   ├── body[4] > let:
    │   │   │   ├── local: views #19 : @primitives$ListRef[&app$Lamp]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[&app$Lamp]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Lamp
    │   │   │       └── args[0]: type &app$Lamp : Type
    │   │   ├── body[5] > let:
    │   │   │   ├── local: desk #20 : app$Lamp
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Lamp
    │   │   │       ├── ctor: Lamp #20
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 60 : @concepts$Int
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Lamp
    │   │   │   ├── args[0]: views #19 : @primitives$ListRef[&app$Lamp]
    │   │   │   └── args[1]: desk #20 : app$Lamp
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: each #23 with T = app$Lamp
    │   │   │   ├── args[0]: views #19 : @primitives$ListRef[&app$Lamp]
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: view #21 : &app$Lamp
    │   │   │       └── body[0] > assign:
    │   │   │           ├── target: total #17 : @primitives$I64
    │   │   │           └── value > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: @operators$add
    │   │   │               ├── args[0]: total #17 : @primitives$I64
    │   │   │               └── args[1] > field:
    │   │   │                   ├── type: @primitives$I64
    │   │   │                   ├── target: view #21 : &app$Lamp
    │   │   │                   └── field: watts (slot 0)
    │   │   └── body[8] > return: total #17 : @primitives$I64
    │   ├── decls[22] > verb:
    │   │   ├── signature: &app$Lamp brightest(&@primitives$ListRef[&app$Lamp], &app$Lamp) #25
    │   │   ├── params[0]: views #22 : &@primitives$ListRef[&app$Lamp]
    │   │   ├── params[1]: fallback #23 : &app$Lamp
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: each #23 with T = app$Lamp
    │   │   │   ├── args[0]: views #22 : &@primitives$ListRef[&app$Lamp]
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: view #24 : &app$Lamp
    │   │   │       └── body[0] > return: view #24 : &app$Lamp
    │   │   └── body[1] > return: fallback #23 : &app$Lamp
    │   ├── decls[23] > verb:
    │   │   ├── signature: @primitives$I64 passedOn(@primitives$I64) #26
    │   │   ├── params[0]: n #25 : @primitives$I64
    │   │   └── body[0] > return: n #25 : @primitives$I64
    │   ├── decls[24] > verb:
    │   │   ├── signature: @primitives$I64 tallied() #27
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: total #26 : @primitives$I64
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
    │   │   │       ├── binder: step #27 : @primitives$I64
    │   │   │       └── body[0] > assign:
    │   │   │           ├── target: total #26 : @primitives$I64
    │   │   │           └── value > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: @operators$add
    │   │   │               ├── args[0]: total #26 : @primitives$I64
    │   │   │               └── args[1]: step #27 : @primitives$I64
    │   │   └── body[2] > return > comptime:
    │   │       ├── type: @primitives$I64
    │   │       └── call > call:
    │   │           ├── type: @primitives$I64
    │   │           ├── callee: passedOn #26
    │   │           └── args[0]: total #26 : @primitives$I64
    │   ├── decls[25] > type:
    │   │   ├── name: Gauge #31
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[26] > verb:
    │   │   ├── signature: Gauge(@primitives$I64) #32
    │   │   ├── params[0]: level #28 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Gauge
    │   │       └── fields[0] > field:
    │   │           ├── name: level (slot 0)
    │   │           └── value: level #28 : @primitives$I64
    │   ├── decls[27] > type:
    │   │   ├── name: Crate #33
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[28] > verb:
    │   │   ├── signature: Crate(^T) #34
    │   │   └── body: checked per instance
    │   ├── decls[29] > type:
    │   │   ├── name: Slot #35
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[30] > verb:
    │   │   ├── signature: Slot(T) #36
    │   │   └── body: checked per instance
    │   ├── decls[31] > type:
    │   │   ├── name: Pointer #37
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[32] > verb:
    │   │   ├── signature: Pointer(&T) #38
    │   │   └── body: checked per instance
    │   ├── decls[33] > verb:
    │   │   ├── signature: ^app$Crate[T] packed(^T) #39
    │   │   └── body: checked per instance
    │   ├── decls[34] > verb:
    │   │   ├── signature: app$Slot[T] slotted(T) #40
    │   │   └── body: checked per instance
    │   ├── decls[35] > verb:
    │   │   ├── signature: @primitives$I64 touched(&T) #41
    │   │   └── body: checked per instance
    │   ├── decls[36] > verb:
    │   │   ├── signature: ^app$Crate[T] widened(T) #42
    │   │   └── body: checked per instance
    │   ├── decls[37] > verb:
    │   │   ├── signature: @primitives$I64 forwarded(&T) #43
    │   │   └── body: checked per instance
    │   ├── decls[38] > verb:
    │   │   ├── signature: @primitives$I64 anywhere(&T) #44
    │   │   └── body: checked per instance
    │   ├── decls[39] > verb:
    │   │   ├── signature: @primitives$I64 counted(T) #45
    │   │   └── body: checked per instance
    │   ├── decls[40] > verb:
    │   │   ├── signature: @primitives$I64 weighed(this S) #46
    │   │   └── body: checked per instance
    │   ├── decls[41] > verb:
    │   │   ├── signature: @primitives$Unit kinds() #47
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: gauge #29 : app$Gauge
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Gauge
    │   │   │       ├── ctor: Gauge #32
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: a #30 : ^app$Crate[app$Gauge]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Crate[app$Gauge]
    │   │   │       ├── callee: packed #39 with T = app$Gauge
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Gauge
    │   │   │           ├── ctor: Gauge #32
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: b #31 : ^app$Crate[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Crate[@primitives$I64]
    │   │   │       ├── callee: packed #39 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: c #32 : app$Slot[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Slot[@primitives$I64]
    │   │   │       ├── callee: slotted #40 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: d #33 : app$Pointer[app$Gauge]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pointer[app$Gauge]
    │   │   │       ├── ctor: Pointer #38 with T = app$Gauge
    │   │   │       └── args[0]: gauge #29 : app$Gauge
    │   │   ├── body[5] > let:
    │   │   │   ├── local: e #34 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: touched #41 with T = app$Gauge
    │   │   │       └── args[0]: gauge #29 : app$Gauge
    │   │   ├── body[6] > let:
    │   │   │   ├── local: f #35 : ^app$Crate[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Crate[@primitives$I64]
    │   │   │       ├── callee: widened #42 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[7] > let:
    │   │   │   ├── local: g #36 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: forwarded #43 with T = app$Gauge
    │   │   │       └── args[0]: gauge #29 : app$Gauge
    │   │   ├── body[8] > let:
    │   │   │   ├── local: h #37 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: anywhere #44 with T = app$Gauge
    │   │   │       └── args[0]: gauge #29 : app$Gauge
    │   │   ├── body[9] > let:
    │   │   │   ├── local: i #38 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: weighed #46 with S = app$Gauge
    │   │   │       └── args[0]: gauge #29 : app$Gauge
    │   │   ├── body[10] > let:
    │   │   │   ├── local: j #39 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: weighed #46 with S = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   └── body[11] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[42] > alias:
    │   │   ├── name: Int #48
    │   │   └── target: @primitives$I64
    │   ├── decls[43] > alias:
    │   │   ├── name: Float #49
    │   │   └── target: @primitives$F64
    │   ├── decls[44] > alias:
    │   │   ├── name: Bool #50
    │   │   └── target: @primitives$Bool
    │   ├── decls[45] > alias:
    │   │   ├── name: Unit #51
    │   │   └── target: @primitives$Unit
    │   ├── decls[46] > alias:
    │   │   ├── name: String #52
    │   │   └── target: @primitives$String
    │   ├── decls[47] > alias:
    │   │   ├── name: Array #53
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[48] > verb:
    │   │   ├── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #54
    │   │   ├── params[0]: condition #40 : @primitives$Bool
    │   │   ├── params[1]: body #41 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: condition #40 : @primitives$Bool
    │   │   │   └── args[1]: body #41 : @concepts$Block[@primitives$Unit]
    │   │   └── body[1] > return: condition #40 : @primitives$Bool
    │   ├── decls[49] > verb:
    │   │   ├── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #55
    │   │   ├── params[0]: this #42 : @primitives$Bool
    │   │   ├── params[1]: condition #43 : @primitives$Bool
    │   │   ├── params[2]: body #44 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$conjoin
    │   │   │   │   ├── args[0] > call:
    │   │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   │   ├── callee: @operators$not
    │   │   │   │   │   └── args[0]: this #42 : @primitives$Bool
    │   │   │   │   └── args[1]: condition #43 : @primitives$Bool
    │   │   │   └── args[1]: body #44 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[1] > assign:
    │   │   │   ├── target: this #42 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$disjoin
    │   │   │       ├── args[0]: this #42 : @primitives$Bool
    │   │   │       └── args[1]: condition #43 : @primitives$Bool
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[50] > verb:
    │   │   ├── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #56
    │   │   ├── params[0]: this #45 : @primitives$Bool
    │   │   ├── params[1]: body #46 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$not
    │   │   │   │   └── args[0]: this #45 : @primitives$Bool
    │   │   │   └── args[1]: body #46 : @concepts$Block[@primitives$Unit]
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[51] > verb:
    │   │   ├── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #57
    │   │   ├── params[0]: this #47 : @primitives$I64
    │   │   ├── params[1]: end #48 : @primitives$I64
    │   │   ├── params[2]: body #49 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── callee: @operators$add
    │   │   │   │   ├── args[0] > call:
    │   │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   │   ├── callee: @operators$add
    │   │   │   │   │   ├── args[0]: end #48 : @primitives$I64
    │   │   │   │   │   └── args[1] > call:
    │   │   │   │   │       ├── type: @primitives$I64
    │   │   │   │   │       ├── callee: @operators$negate
    │   │   │   │   │       └── args[0]: this #47 : @primitives$I64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 1 : @concepts$Int
    │   │   │   ├── args[1] > block[0] > do > call:
    │   │   │   │   ├── type: @primitives$Unit
    │   │   │   │   ├── callee: @controlflow$branch
    │   │   │   │   ├── args[0]: true : @primitives$Bool
    │   │   │   │   └── args[1]: body #49 : @concepts$Block[@primitives$Unit]
    │   │   │   └── args[1] > block[1] > assign:
    │   │   │       ├── target: this #47 : @primitives$I64
    │   │   │       └── value > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0]: this #47 : @primitives$I64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[52] > verb:
    │   │   ├── signature: @primitives$Unit say(@primitives$String) #58
    │   │   ├── params[0]: text #50 : @primitives$String
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @runtime$print
    │   │   │   ├── args[0]: @program$console : @runtime$Console
    │   │   │   └── args[1]: text #50 : @primitives$String
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[53] > verb:
    │   │   ├── signature: T pick(T, T, @primitives$Bool) #59
    │   │   └── body: checked per instance
    │   ├── decls[54] > type:
    │   │   ├── name: Pair #60
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[55] > verb:
    │   │   ├── signature: Pair(T, T) #61
    │   │   └── body: checked per instance
    │   ├── decls[56] > verb:
    │   │   ├── signature: T sum(app$Pair[T]) #62
    │   │   └── body: checked per instance
    │   ├── decls[57] > verb:
    │   │   ├── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #63
    │   │   └── body: checked per instance
    │   ├── decls[58] > verb:
    │   │   ├── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #64
    │   │   └── body: checked per instance
    │   ├── decls[59] > verb:
    │   │   ├── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #65
    │   │   └── body: checked per instance
    │   ├── decls[60] > verb:
    │   │   ├── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #66
    │   │   └── body: checked per instance
    │   ├── decls[61] > verb:
    │   │   ├── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #67
    │   │   └── body: checked per instance
    │   ├── decls[62] > verb:
    │   │   ├── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #68
    │   │   ├── params[0]: x #51 : @concepts$Int
    │   │   ├── params[1]: y #52 : @concepts$Int
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$I64]
    │   │       ├── ctor: Pair #61 with T = @primitives$I64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── ctor: @primitives$I64
    │   │       │   └── args[0]: x #51 : @concepts$Int
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: y #52 : @concepts$Int
    │   ├── decls[63] > verb:
    │   │   ├── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #69
    │   │   ├── params[0]: x #53 : @concepts$Float
    │   │   ├── params[1]: y #54 : @concepts$Float
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$F64]
    │   │       ├── ctor: Pair #61 with T = @primitives$F64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── ctor: @primitives$F64
    │   │       │   └── args[0]: x #53 : @concepts$Float
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: y #54 : @concepts$Float
    │   ├── decls[64] > verb:
    │   │   ├── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #70
    │   │   ├── params[0]: numerator #55 : @primitives$F64
    │   │   ├── params[1]: denominator #56 : @primitives$F64
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Bool
    │   │   │   ├── callee: if #54
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$equal
    │   │   │   │   ├── args[0]: denominator #56 : @primitives$F64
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
    │   │   │   ├── callee: if #54
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$lessThan
    │   │   │   │   ├── args[0]: denominator #56 : @primitives$F64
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
    │   │       ├── args[0]: numerator #55 : @primitives$F64
    │   │       └── args[1]: denominator #56 : @primitives$F64
    │   ├── decls[65] > type:
    │   │   ├── name: Crew #71
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[66] > verb:
    │   │   ├── signature: Crew(^shapes$Shape, &shapes$Shape) #72
    │   │   ├── params[0]: lead #57 : ^shapes$Shape
    │   │   ├── params[1]: backup #58 : &shapes$Shape
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Crew
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: lead (slot 0)
    │   │       │   └── value: lead #57 : shapes$Shape
    │   │       └── fields[1] > field:
    │   │           ├── name: backup (slot 1)
    │   │           └── value: backup #58 : &shapes$Shape
    │   ├── decls[67] > verb:
    │   │   ├── signature: ^shapes$Shape grown(^shapes$Shape) #73
    │   │   ├── params[0]: shape #59 : ^shapes$Shape
    │   │   ├── body[0] > let:
    │   │   │   ├── local: kept #60 : ^shapes$Shape
    │   │   │   └── value: shape #59 : shapes$Shape
    │   │   └── body[1] > return: kept #60 : shapes$Shape
    │   ├── decls[68] > verb:
    │   │   ├── signature: &shapes$Shape leadOf(&app$Crew) #74
    │   │   ├── params[0]: crew #61 : &app$Crew
    │   │   └── body[0] > return > field:
    │   │       ├── type: shapes$Shape
    │   │       ├── target: crew #61 : &app$Crew
    │   │       └── field: lead (slot 0)
    │   ├── decls[69] > type:
    │   │   ├── name: Holder #75
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[70] > verb:
    │   │   ├── signature: Holder(T) #76
    │   │   └── body: checked per instance
    │   ├── decls[71] > verb:
    │   │   ├── signature: ^T relayed(^T) #77
    │   │   └── body: checked per instance
    │   ├── decls[72] > verb:
    │   │   ├── signature: ^T zeroed(T) #78
    │   │   └── body: checked per instance
    │   ├── decls[73] > verb:
    │   │   ├── signature: @primitives$String describe(shapes$Corner) #79
    │   │   ├── params[0]: corner #62 : shapes$Corner
    │   │   └── body[0] > return > match:
    │   │       ├── type: @primitives$String
    │   │       ├── scrutinees[0]: corner #62 : shapes$Corner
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
    │   ├── decls[74] > verb:
    │   │   ├── signature: @primitives$Unit?@primitives$String main() #80
    │   │   ├── params:
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #58
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "hello" : @concepts$String
    │   │   ├── body[1] > let:
    │   │   │   ├── local: origin #63 : shapes$Vec2
    │   │   │   └── value > construct:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2.zero #273
    │   │   │       └── args:
    │   │   ├── body[2] > let:
    │   │   │   ├── local: moved #64 : shapes$Vec2
    │   │   │   └── value > op:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── op: +
    │   │   │       ├── impl: + #277
    │   │   │       ├── left: origin #63 : shapes$Vec2
    │   │   │       └── right: 3.0 : @concepts$Float
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: scale #279
    │   │   │   ├── args[0]: moved #64 : shapes$Vec2
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── ctor: @primitives$F64
    │   │   │       └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[4] > let:
    │   │   │   ├── local: flat #65 : shapes$Vec2
    │   │   │   └── value > construct_fields:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2 #274
    │   │   │       └── fields[0] > field:
    │   │   │           ├── name: x (slot 0)
    │   │   │           └── value > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 1.0 : @concepts$Float
    │   │   ├── body[5] > let:
    │   │   │   ├── local: size #66 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: length #278
    │   │   │       └── args[0]: moved #64 : shapes$Vec2
    │   │   ├── body[6] > let:
    │   │   │   ├── local: shape #67 : shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[7] > let:
    │   │   │   ├── local: covered #68 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: area #289
    │   │   │       └── args[0]: shape #67 : shapes$Shape
    │   │   ├── body[8] > let:
    │   │   │   ├── local: radius #69 : @primitives$F64
    │   │   │   └── value > case_read:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── target: shape #67 : shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── handler:
    │   │   │           ├── binder: none
    │   │   │           └── body[0] > resolve > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.0 : @concepts$Float
    │   │   ├── body[9] > let:
    │   │   │   ├── local: half #71 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: safeDivide #70
    │   │   │       ├── args[0]: covered #68 : @primitives$F64
    │   │   │       ├── args[1] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 2.0 : @concepts$Float
    │   │   │       └── handler:
    │   │   │           ├── binder: reason #70 : @primitives$String
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: say #58
    │   │   │           │   └── args[0]: reason #70 : @primitives$String
    │   │   │           └── body[1] > resolve > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.0 : @concepts$Float
    │   │   ├── body[10] > let:
    │   │   │   ├── local: picked #72 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: pick #59 with T = @primitives$I64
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
    │   │   │   ├── local: chance #73 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: pick #59 with T = @primitives$F64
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
    │   │   │   ├── local: pair #74 : app$Pair[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── ctor: Pair #61 with T = @primitives$I64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 3 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[13] > let:
    │   │   │   ├── local: total #75 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sum #62 with T = @primitives$I64
    │   │   │       └── args[0]: pair #74 : app$Pair[@primitives$I64]
    │   │   ├── body[14] > let:
    │   │   │   ├── local: floats #76 : app$Pair[@primitives$F64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── ctor: Pair #61 with T = @primitives$F64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 1.0 : @concepts$Float
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[15] > let:
    │   │   │   ├── local: both #77 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: sum #62 with T = @primitives$F64
    │   │   │       └── args[0]: floats #76 : app$Pair[@primitives$F64]
    │   │   ├── body[16] > let:
    │   │   │   ├── local: grainZeros #78 : app$Pair[app$Grain]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[app$Grain]
    │   │   │       ├── ctor: Pair.zeros #91 with T = app$Grain
    │   │   │       └── args[0]: type app$Grain : Type
    │   │   ├── body[17] > let:
    │   │   │   ├── local: spare #79 : ^shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 1.0 : @concepts$Float
    │   │   ├── body[18] > assign:
    │   │   │   ├── target: spare #79 : shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── callee: grown #73
    │   │   │       └── args[0]: spare #79 : shapes$Shape
    │   │   ├── body[19] > let:
    │   │   │   ├── local: crew #80 : app$Crew
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Crew
    │   │   │       ├── ctor: Crew #72
    │   │   │       ├── args[0]: spare #79 : shapes$Shape
    │   │   │       └── args[1]: shape #67 : shapes$Shape
    │   │   ├── body[20] > let:
    │   │   │   ├── local: lead #81 : &shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: &shapes$Shape
    │   │   │       ├── callee: leadOf #74
    │   │   │       └── args[0]: crew #80 : app$Crew
    │   │   ├── body[21] > let:
    │   │   │   ├── local: shapes #82 : @primitives$ArrayRef[shapes$Shape, 2]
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
    │   │   ├── body[22] > let:
    │   │   │   ├── local: second #83 : &shapes$Shape
    │   │   │   └── value > subscript:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── impl: @primitives$[] with T = shapes$Shape, n = 2
    │   │   │       ├── target: shapes #82 : @primitives$ArrayRef[shapes$Shape, 2]
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[23] > let:
    │   │   │   ├── local: tiles #86 : @primitives$ArrayRef[@primitives$I64, 4]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[@primitives$I64, 4]
    │   │   │       ├── ctor: @primitives$ArrayRef.fill with T = @primitives$I64, n = 4, I = @primitives$I64
    │   │   │       ├── args[0]: 4 : @concepts$Int
    │   │   │       ├── args[1] > lambda:
    │   │   │       │   ├── type: [@primitives$I64|@primitives$I64]
    │   │   │       │   ├── params[0]: n #84 : @primitives$I64
    │   │   │       │   └── body[0] > return > call:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── callee: @operators$multiply
    │   │   │       │       ├── args[0]: n #84 : @primitives$I64
    │   │   │       │       └── args[1]: n #84 : @primitives$I64
    │   │   │       └── args[2] > lambda:
    │   │   │           ├── type: [@primitives$I64|@primitives$I64]
    │   │   │           ├── params[0]: position #85 : @primitives$I64
    │   │   │           └── body[0] > return: position #85 : @primitives$I64
    │   │   ├── body[24] > let:
    │   │   │   ├── local: corners #87 : @primitives$ArrayRef[@primitives$I64, 2]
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
    │   │   ├── body[25] > let:
    │   │   │   ├── local: leads #88 : @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.refs with T = shapes$Shape, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[&shapes$Shape, 2]
    │   │   │           ├── items[0]: lead #81 : &shapes$Shape
    │   │   │           └── items[1]: second #83 : &shapes$Shape
    │   │   ├── body[26] > let:
    │   │   │   ├── local: pointed #89 : @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.refs with T = shapes$Shape, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[&shapes$Shape, 2]
    │   │   │           ├── items[0]: shape #67 : shapes$Shape
    │   │   │           └── items[1]: lead #81 : &shapes$Shape
    │   │   ├── body[27] > let:
    │   │   │   ├── local: numbers #90 : @primitives$Array[@primitives$I64, 3]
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
    │   │   ├── body[28] > let:
    │   │   │   ├── local: first #91 : @primitives$I64
    │   │   │   └── value > subscript:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── impl: @primitives$[] with T = @primitives$I64, n = 3
    │   │   │       ├── target: numbers #90 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[29] > let:
    │   │   │   ├── local: length #92 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: elementCount #63 with T = @primitives$I64, n = 3
    │   │   │       └── args[0]: numbers #90 : @primitives$Array[@primitives$I64, 3]
    │   │   ├── body[30] > let:
    │   │   │   ├── local: sized #93 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: measured #64 with n = 3
    │   │   │       ├── args[0]: numbers #90 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[31] > let:
    │   │   │   ├── local: like #94 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sizedLike #67 with n = 3
    │   │   │       ├── args[0]: numbers #90 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[32] > let:
    │   │   │   ├── local: passed #95 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: forwarded #66 with count = 3
    │   │   │       ├── args[0]: numbers #90 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[33] > let:
    │   │   │   ├── local: ints #96 : app$Pair[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── callee: pairOf #68
    │   │   │       ├── args[0]: 2 : @concepts$Int
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[34] > let:
    │   │   │   ├── local: decimals #97 : app$Pair[@primitives$F64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── callee: pairOf #69
    │   │   │       ├── args[0]: 2.5 : @concepts$Float
    │   │   │       └── args[1]: 3.5 : @concepts$Float
    │   │   ├── body[35] > let:
    │   │   │   ├── local: label #98 : @primitives$String
    │   │   │   └── value > map_read:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── target: .topLeft : shapes$Corner
    │   │   │       └── map: label #283
    │   │   ├── body[36] > let:
    │   │   │   ├── local: named #99 : @primitives$String
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String #291
    │   │   │       └── args[0]: moved #64 : shapes$Vec2
    │   │   ├── body[37] > let:
    │   │   │   ├── local: stopped #100 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: if #54
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$Bool
    │   │   │       │   ├── callee: @operators$not
    │   │   │       │   └── args[0]: true : @primitives$Bool
    │   │   │       └── args[1] > block[0] > abort: named #99 : @primitives$String
    │   │   ├── body[38] > let:
    │   │   │   ├── local: side #101 : @primitives$String
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── callee: describe #79
    │   │   │       └── args[0]: .bottomRight : shapes$Corner
    │   │   ├── body[39] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #58
    │   │   │   └── args[0]: side #101 : @primitives$String
    │   │   ├── body[40] > let:
    │   │   │   ├── local: i #102 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 1 : @concepts$Int
    │   │   ├── body[41] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: to #57
    │   │   │   ├── args[0]: i #102 : @primitives$I64
    │   │   │   ├── args[1] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 3 : @concepts$Int
    │   │   │   └── args[2] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #58
    │   │   │       └── args[0] > call:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── callee: describe #79
    │   │   │           └── args[0]: .topLeft : shapes$Corner
    │   │   ├── body[42] > let:
    │   │   │   ├── local: double #104 : [@primitives$F64|@primitives$F64]
    │   │   │   └── value > lambda:
    │   │   │       ├── type: [@primitives$F64|@primitives$F64]
    │   │   │       ├── params[0]: value #103 : @primitives$F64
    │   │   │       └── body[0] > return > call:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── callee: @operators$multiply
    │   │   │           ├── args[0]: value #103 : @primitives$F64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[43] > let:
    │   │   │   ├── local: doubled #105 : @primitives$F64
    │   │   │   └── value > call_value:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: double #104 : [@primitives$F64|@primitives$F64]
    │   │   │       └── args[0]: half #71 : @primitives$F64
    │   │   ├── body[44] > let:
    │   │   │   ├── local: chain #106 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: if #54
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$Bool
    │   │   │       │   ├── callee: @operators$lessThan
    │   │   │       │   ├── args[0]: total #75 : @primitives$I64
    │   │   │       │   └── args[1] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 5 : @concepts$Int
    │   │   │       └── args[1] > block[0] > do > call:
    │   │   │           ├── type: @primitives$Unit
    │   │   │           ├── callee: say #58
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$String
    │   │   │               ├── ctor: @primitives$String
    │   │   │               └── args[0]: "small" : @concepts$String
    │   │   ├── body[45] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: elif #55
    │   │   │   ├── args[0]: chain #106 : @primitives$Bool
    │   │   │   ├── args[1] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$equal
    │   │   │   │   ├── args[0]: total #75 : @primitives$I64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 7 : @concepts$Int
    │   │   │   └── args[2] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #58
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── ctor: @primitives$String
    │   │   │           └── args[0]: "seven" : @concepts$String
    │   │   ├── body[46] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: else #56
    │   │   │   ├── args[0]: chain #106 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #58
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── ctor: @primitives$String
    │   │   │           └── args[0]: "large" : @concepts$String
    │   │   ├── body[47] > let:
    │   │   │   ├── local: drawn #107 : ^shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 5.0 : @concepts$Float
    │   │   ├── body[48] > let:
    │   │   │   ├── local: team #108 : ^app$Crew
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Crew
    │   │   │       ├── ctor: Crew #72
    │   │   │       ├── args[0]: drawn #107 : shapes$Shape
    │   │   │       └── args[1]: shape #67 : shapes$Shape
    │   │   ├── body[49] > let:
    │   │   │   ├── local: kept #109 : app$Crew
    │   │   │   └── value: team #108 : app$Crew
    │   │   ├── body[50] > let:
    │   │   │   ├── local: boxed #110 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #76 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[51] > let:
    │   │   │   ├── local: spelled #111 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #76 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[52] > let:
    │   │   │   ├── local: shelf #112 : app$Holder[@primitives$I64]
    │   │   │   └── value: boxed #110 : app$Holder[@primitives$I64]
    │   │   ├── body[53] > let:
    │   │   │   ├── local: relayedInt #113 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: relayed #77 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[54] > let:
    │   │   │   ├── local: relayedShape #114 : shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── callee: relayed #77 with T = shapes$Shape
    │   │   │       └── args[0] > case:
    │   │   │           ├── type: shapes$Shape
    │   │   │           ├── case: circle
    │   │   │           └── payload > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 6.0 : @concepts$Float
    │   │   ├── body[55] > let:
    │   │   │   ├── local: nothing #115 : app$Grain
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Grain
    │   │   │       ├── callee: zeroed #78 with T = app$Grain
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Grain
    │   │   │           ├── ctor: Grain #90
    │   │   │           └── args[0]: 7 : @concepts$Int
    │   │   ├── body[56] > let:
    │   │   │   ├── local: who #116 : @primitives$String
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "world" : @concepts$String
    │   │   ├── body[57] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #58
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String.escaped
    │   │   │       └── args[0] > text:
    │   │   │           ├── type: @concepts$String
    │   │   │           ├── pieces[0]: "hello "
    │   │   │           ├── pieces[1]: who #116 : @primitives$String
    │   │   │           └── pieces[2]: "\\n"
    │   │   └── body[58] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[75] > verb:
    │   │   ├── signature: T twice(T) #83
    │   │   └── body: checked per instance
    │   ├── decls[76] > verb:
    │   │   ├── signature: @primitives$I64 lowByte(@primitives$I64) #84
    │   │   ├── params[0]: value #117 : @primitives$I64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: @math$bitAnd
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── callee: @math$shiftRightLogical
    │   │       │   ├── args[0]: value #117 : @primitives$I64
    │   │       │   └── args[1] > construct:
    │   │       │       ├── type: @primitives$I64
    │   │       │       ├── ctor: @primitives$I64
    │   │       │       └── args[0]: 8 : @concepts$Int
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 255 : @concepts$Int
    │   ├── decls[77] > verb:
    │   │   ├── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #85
    │   │   ├── params[0]: a #118 : @primitives$F64
    │   │   ├── params[1]: b #119 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @math$sqrt
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @math$fma
    │   │           ├── args[0]: a #118 : @primitives$F64
    │   │           ├── args[1]: a #118 : @primitives$F64
    │   │           └── args[2] > call:
    │   │               ├── type: @primitives$F64
    │   │               ├── callee: @operators$multiply
    │   │               ├── args[0]: b #119 : @primitives$F64
    │   │               └── args[1]: b #119 : @primitives$F64
    │   ├── decls[78] > verb:
    │   │   ├── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #86
    │   │   ├── params[0]: y #120 : @primitives$F64
    │   │   ├── params[1]: x #121 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @math$atan2
    │   │       ├── args[0]: y #120 : @primitives$F64
    │   │       └── args[1]: x #121 : @primitives$F64
    │   ├── decls[79] > type:
    │   │   ├── name: Grain #89
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[80] > verb:
    │   │   ├── signature: Grain(@concepts$Int) #90
    │   │   ├── params[0]: value #122 : @concepts$Int
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Grain
    │   │       └── fields[0] > field:
    │   │           ├── name: count (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: value #122 : @concepts$Int
    │   ├── decls[81] > verb:
    │   │   ├── signature: Pair.zeros(T Zeroable) #91
    │   │   └── body: checked per instance
    │   ├── decls[82] > type:
    │   │   ├── name: Duo #92
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[83] > type:
    │   │   ├── name: Rack #93
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[84] > type:
    │   │   ├── name: Tally #94
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[85] > verb:
    │   │   ├── signature: Rack(T Type) #95
    │   │   └── body: checked per instance
    │   ├── decls[86] > verb:
    │   │   ├── signature: Tally(T Either, n @concepts$Int) #96
    │   │   └── body: checked per instance
    │   ├── decls[87] > verb:
    │   │   ├── signature: Tally(&T #Type, n @concepts$Int) #97
    │   │   └── body: checked per instance
    │   ├── decls[88] > type:
    │   │   ├── name: Grid #98
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[89] > verb:
    │   │   ├── signature: Grid(T Type, n @concepts$Int) #99
    │   │   └── body: checked per instance
    │   ├── decls[90] > verb:
    │   │   ├── signature: @primitives$Unit racks() #100
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: ints #123 : app$Rack[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Rack[@primitives$I64]
    │   │   │       ├── ctor: Rack #95 with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: duos #124 : @primitives$ListRef[^app$Duo[@primitives$F64]]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Duo[@primitives$F64]]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$F64]
    │   │   │       └── args[0]: type ^app$Duo[@primitives$F64] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: pointed #125 : app$Tally[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[&shapes$Shape, 2]
    │   │   │       ├── ctor: Tally #97 with T = shapes$Shape, n = 2
    │   │   │       ├── args[0]: type &shapes$Shape : Type
    │   │   │       └── args[1]: 2 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: paired #126 : app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │       ├── ctor: Tally #96 with T = app$Duo[&shapes$Shape], n = 3
    │   │   │       ├── args[0]: type app$Duo[&shapes$Shape] : Type
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: grid #127 : app$Grid[@primitives$I64, 4]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grid[@primitives$I64, 4]
    │   │   │       ├── ctor: Grid #99 with T = @primitives$I64, n = 4
    │   │   │       ├── args[0]: type @primitives$I64 : Type
    │   │   │       └── args[1]: 4 : @concepts$Int
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #128 : app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │       ├── ctor: Tally #96 with T = [@primitives$I64|@primitives$F64], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: failing #129 : app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │       ├── ctor: Tally #96 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[91] > verb:
    │   │   ├── signature: ^@primitives$ListRef[T] emptyOf(T Type) #101
    │   │   └── body: checked per instance
    │   ├── decls[92] > verb:
    │   │   ├── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #102
    │   │   └── body: checked per instance
    │   ├── decls[93] > verb:
    │   │   ├── signature: T zeroOf(T Zeroable) #103
    │   │   └── body: checked per instance
    │   ├── decls[94] > verb:
    │   │   ├── signature: @primitives$I64 sized(this @primitives$I64, T Either) #104
    │   │   └── body: checked per instance
    │   ├── decls[95] > verb:
    │   │   ├── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #105
    │   │   └── body: checked per instance
    │   ├── decls[96] > verb:
    │   │   ├── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #106
    │   │   └── body: checked per instance
    │   ├── decls[97] > verb:
    │   │   ├── signature: T unusedZero(T Zeroable) #107
    │   │   └── body: checked per instance
    │   ├── decls[98] > verb:
    │   │   ├── signature: @primitives$Unit takers() #108
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: duos #130 : ^@primitives$ListRef[^app$Duo[@primitives$I64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[^app$Duo[@primitives$I64]]
    │   │   │       ├── callee: emptyOf #102 with T = app$Duo[@primitives$I64]
    │   │   │       └── args[0]: type ^app$Duo[@primitives$I64] : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: pointed #131 : ^@primitives$ListRef[^app$Duo[&shapes$Shape]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[^app$Duo[&shapes$Shape]]
    │   │   │       ├── callee: emptyOf #102 with T = app$Duo[&shapes$Shape]
    │   │   │       └── args[0]: type ^app$Duo[&shapes$Shape] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: shapes #132 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #105 with T = shapes$Shape
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 2 : @concepts$Int
    │   │   │       └── args[1]: type &shapes$Shape : Type
    │   │   ├── body[3] > let:
    │   │   │   ├── local: bumped #133 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 0 : @concepts$Int
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: bump #106 with T = app$Duo[@primitives$I64]
    │   │   │   ├── args[0]: bumped #133 : @primitives$I64
    │   │   │   └── args[1]: type app$Duo[@primitives$I64] : Type
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #134 : ^@primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │       ├── callee: emptyOf #101 with T = [@primitives$I64|@primitives$F64]
    │   │   │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   ├── body[6] > let:
    │   │   │   ├── local: zero #135 : app$Grain
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Grain
    │   │   │       ├── callee: zeroOf #103 with T = app$Grain
    │   │   │       └── args[0]: type app$Grain : Type
    │   │   ├── body[7] > let:
    │   │   │   ├── local: read #136 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #104 with T = app$Duo[@primitives$F64]
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 3 : @concepts$Int
    │   │   │       └── args[1]: type app$Duo[@primitives$F64] : Type
    │   │   └── body[8] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[99] > type:
    │   │   ├── name: Steps #109
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[100] > verb:
    │   │   ├── signature: Steps() #110
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Steps
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[101] > verb:
    │   │   ├── signature: @primitives$Unit drives() #111
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: s #137 : app$Steps
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Steps
    │   │   │       ├── ctor: Steps #110
    │   │   │       └── args:
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: drive #290 with S = app$Steps
    │   │   │   ├── args[0]: s #137 : app$Steps
    │   │   │   └── args[1] > lambda:
    │   │   │       ├── type: [@primitives$Bool|this app$Steps] mut
    │   │   │       ├── params[0]: this #138 : app$Steps
    │   │   │       ├── body[0] > assign:
    │   │   │       │   ├── target > field:
    │   │   │       │   │   ├── type: @primitives$I64
    │   │   │       │   │   ├── target: this #138 : app$Steps
    │   │   │       │   │   └── field: n (slot 0)
    │   │   │       │   └── value > call:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── callee: @operators$add
    │   │   │       │       ├── args[0] > field:
    │   │   │       │       │   ├── type: @primitives$I64
    │   │   │       │       │   ├── target: this #138 : app$Steps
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
    │   │   │           │   ├── target: this #138 : app$Steps
    │   │   │           │   └── field: n (slot 0)
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$register with S = app$Steps, R = @primitives$Bool
    │   │   │   ├── args[0]: s #137 : app$Steps
    │   │   │   ├── args[1] > construct:
    │   │   │   │   ├── type: @primitives$EventSource
    │   │   │   │   ├── ctor: @primitives$EventSource.every
    │   │   │   │   └── args[0] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 1000 : @concepts$Int
    │   │   │   ├── args[2] > lambda:
    │   │   │   │   ├── type: [@primitives$Bool|this app$Steps] mut
    │   │   │   │   ├── params[0]: this #139 : app$Steps
    │   │   │   │   └── body[0] > return: false : @primitives$Bool
    │   │   │   └── args[3] > lambda:
    │   │   │       ├── type: [@primitives$Bool|@primitives$Bool]
    │   │   │       ├── params[0]: result #140 : @primitives$Bool
    │   │   │       └── body[0] > return: result #140 : @primitives$Bool
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[102] > verb:
    │   │   ├── signature: @primitives$I64 spin(T Type, @primitives$I64) #112
    │   │   └── body: checked per instance
    │   ├── decls[103] > verb:
    │   │   ├── signature: @primitives$I64 spun() #113
    │   │   ├── params:
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: spin #112 with T = @primitives$I64
    │   │       ├── args[0]: type @primitives$I64 : Type
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 3 : @concepts$Int
    │   ├── decls[104] > type:
    │   │   ├── name: Mark #114
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[105] > verb:
    │   │   ├── signature: Mark(@primitives$I64) #115
    │   │   ├── params[0]: n #141 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Mark
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value: n #141 : @primitives$I64
    │   ├── decls[106] > verb:
    │   │   ├── signature: @primitives$I64 markOf(T) #116
    │   │   └── body: checked per instance
    │   ├── decls[107] > verb:
    │   │   ├── signature: @primitives$I64 keptOf(&T) #117
    │   │   └── body: checked per instance
    │   ├── decls[108] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(T Either) #118
    │   │   └── body: checked per instance
    │   ├── decls[109] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(^T #Type) #119
    │   │   └── body: checked per instance
    │   ├── decls[110] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(&T #Type) #120
    │   │   └── body: checked per instance
    │   ├── decls[111] > verb:
    │   │   ├── signature: @primitives$I64 sided(T, U) #121
    │   │   └── body: checked per instance
    │   ├── decls[112] > verb:
    │   │   ├── signature: @primitives$I64 sided(U, T) #122
    │   │   └── body: checked per instance
    │   ├── decls[113] > verb:
    │   │   ├── signature: @primitives$I64 storedBy(T) #123
    │   │   └── body: checked per instance
    │   ├── decls[114] > verb:
    │   │   ├── signature: @primitives$I64 storedBy(^T) #124
    │   │   └── body: checked per instance
    │   ├── decls[115] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #125
    │   │   └── body: checked per instance
    │   ├── decls[116] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #126
    │   │   └── body: checked per instance
    │   ├── decls[117] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #127
    │   │   └── body: checked per instance
    │   ├── decls[118] > verb:
    │   │   ├── signature: @primitives$Unit modes() #128
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: mark #142 : app$Mark
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Mark
    │   │   │       ├── ctor: Mark #115
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: held #143 : &app$Mark
    │   │   │   └── value: mark #142 : app$Mark
    │   │   ├── body[2] > let:
    │   │   │   ├── local: byOwner #144 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: markOf #116 with T = app$Mark
    │   │   │       └── args[0]: mark #142 : app$Mark
    │   │   ├── body[3] > let:
    │   │   │   ├── local: byRef #145 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: markOf #116 with T = app$Mark
    │   │   │       └── args[0]: held #143 : &app$Mark
    │   │   ├── body[4] > let:
    │   │   │   ├── local: kept #146 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: keptOf #117 with T = app$Mark
    │   │   │       └── args[0]: held #143 : &app$Mark
    │   │   ├── body[5] > let:
    │   │   │   ├── local: plain #147 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #118 with T = app$Mark
    │   │   │       └── args[0]: type app$Mark : Type
    │   │   ├── body[6] > let:
    │   │   │   ├── local: roaming #148 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #119 with T = app$Mark
    │   │   │       └── args[0]: type ^app$Mark : Type
    │   │   ├── body[7] > let:
    │   │   │   ├── local: lent #149 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #120 with T = app$Mark
    │   │   │       └── args[0]: type &app$Mark : Type
    │   │   ├── body[8] > let:
    │   │   │   ├── local: value #150 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: storedBy #123 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[9] > let:
    │   │   │   ├── local: owner #151 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: storedBy #124 with T = app$Mark
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Mark
    │   │   │           ├── ctor: Mark #115
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[10] > let:
    │   │   │   ├── local: marks #152 : @primitives$ListRef[^app$Mark]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Mark]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Mark
    │   │   │       └── args[0]: type ^app$Mark : Type
    │   │   ├── body[11] > let:
    │   │   │   ├── local: refs #153 : @primitives$ListRef[&app$Mark]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[&app$Mark]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Mark
    │   │   │       └── args[0]: type &app$Mark : Type
    │   │   ├── body[12] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Mark
    │   │   │   ├── args[0]: refs #153 : @primitives$ListRef[&app$Mark]
    │   │   │   └── args[1]: mark #142 : app$Mark
    │   │   ├── body[13] > let:
    │   │   │   ├── local: owners #154 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: listed #126 with T = app$Mark
    │   │   │       └── args[0]: marks #152 : @primitives$ListRef[^app$Mark]
    │   │   ├── body[14] > let:
    │   │   │   ├── local: pointers #155 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: listed #127 with T = app$Mark
    │   │   │       └── args[0]: refs #153 : @primitives$ListRef[&app$Mark]
    │   │   ├── body[15] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$run with T = app$Mark
    │   │   │   ├── args[0]: mark #142 : app$Mark
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: seen #156 : app$Mark
    │   │   │       └── body[0] > let:
    │   │   │           ├── local: n #157 : @primitives$I64
    │   │   │           └── value > field:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── target: seen #156 : app$Mark
    │   │   │               └── field: n (slot 0)
    │   │   ├── body[16] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$run with T = app$Mark
    │   │   │   ├── args[0]: held #143 : &app$Mark
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: again #158 : &app$Mark
    │   │   │       └── body[0] > let:
    │   │   │           ├── local: stays #159 : &app$Mark
    │   │   │           └── value: again #158 : &app$Mark
    │   │   └── body[17] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[119] > type:
    │   │   ├── name: Arrow #129
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[120] > verb:
    │   │   ├── signature: Arrow(@primitives$I64) #130
    │   │   ├── params[0]: tip #160 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Arrow
    │   │       └── fields[0] > field:
    │   │           ├── name: tip (slot 0)
    │   │           └── value: tip #160 : @primitives$I64
    │   ├── decls[121] > type:
    │   │   ├── name: Armory #131
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[122] > verb:
    │   │   ├── signature: Armory(^T #Type) #132
    │   │   └── body: checked per instance
    │   ├── decls[123] > verb:
    │   │   ├── signature: Armory(&T #Type) #133
    │   │   └── body: checked per instance
    │   ├── decls[124] > alias:
    │   │   ├── name: Stocked #134
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[125] > alias:
    │   │   ├── name: Lent #135
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[126] > type:
    │   │   ├── name: Vault #136
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[127] > type:
    │   │   ├── name: Quiver #137
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[128] > verb:
    │   │   ├── signature: Quiver() #138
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
    │   │                   │   ├── ctor: Arrow #130
    │   │                   │   └── args[0] > construct:
    │   │                   │       ├── type: @primitives$I64
    │   │                   │       ├── ctor: @primitives$I64
    │   │                   │       └── args[0]: 1 : @concepts$Int
    │   │                   └── items[1] > construct:
    │   │                       ├── type: app$Arrow
    │   │                       ├── ctor: Arrow #130
    │   │                       └── args[0] > construct:
    │   │                           ├── type: @primitives$I64
    │   │                           ├── ctor: @primitives$I64
    │   │                           └── args[0]: 2 : @concepts$Int
    │   ├── decls[129] > type:
    │   │   ├── name: Sheath #139
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[130] > type:
    │   │   ├── name: Pin #140
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[131] > alias:
    │   │   ├── name: Lending #141
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[132] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #142
    │   │   └── body: checked per instance
    │   ├── decls[133] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #143
    │   │   └── body: checked per instance
    │   ├── decls[134] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #144
    │   │   └── body: checked per instance
    │   ├── decls[135] > verb:
    │   │   ├── signature: @primitives$Unit ownerLists() #145
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: kept #161 : app$Armory[app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Armory[app$Arrow]
    │   │   │       ├── ctor: Armory #132 with T = app$Arrow
    │   │   │       └── args[0]: type ^app$Arrow : Type
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0] > field:
    │   │   │   │   ├── type: @primitives$ListRef[^app$Arrow]
    │   │   │   │   ├── target: kept #161 : app$Armory[app$Arrow]
    │   │   │   │   └── field: racks (slot 0)
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #130
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: first #162 : app$Arrow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #130
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 6 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: lent #163 : app$Armory[&app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Armory[&app$Arrow]
    │   │   │       ├── ctor: Armory #133 with T = app$Arrow
    │   │   │       └── args[0]: type &app$Arrow : Type
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0] > field:
    │   │   │   │   ├── type: @primitives$ListRef[&app$Arrow]
    │   │   │   │   ├── target: lent #163 : app$Armory[&app$Arrow]
    │   │   │   │   └── field: racks (slot 0)
    │   │   │   └── args[1]: first #162 : app$Arrow
    │   │   ├── body[5] > let:
    │   │   │   ├── local: values #164 : @primitives$ListRef[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[@primitives$I64]
    │   │   │       ├── ctor: @primitives$ListRef with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = @primitives$I64
    │   │   │   ├── args[0]: values #164 : @primitives$ListRef[@primitives$I64]
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 4 : @concepts$Int
    │   │   ├── body[7] > let:
    │   │   │   ├── local: owned #165 : @primitives$ListRef[^app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Arrow]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Arrow
    │   │   │       └── args[0]: type ^app$Arrow : Type
    │   │   ├── body[8] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0]: owned #165 : @primitives$ListRef[^app$Arrow]
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #130
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[9] > let:
    │   │   │   ├── local: taken #166 : ^app$Arrow
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── callee: @primitives$remove with T = app$Arrow
    │   │   │       ├── args[0]: owned #165 : @primitives$ListRef[^app$Arrow]
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[10] > let:
    │   │   │   ├── local: total #167 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: @operators$add
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── callee: tallied #142 with T = @primitives$I64
    │   │   │       │   └── args[0]: values #164 : @primitives$ListRef[@primitives$I64]
    │   │   │       └── args[1] > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0] > call:
    │   │   │           │   ├── type: @primitives$I64
    │   │   │           │   ├── callee: tallied #143 with T = app$Arrow
    │   │   │           │   └── args[0] > field:
    │   │   │           │       ├── type: @primitives$ListRef[^app$Arrow]
    │   │   │           │       ├── target: kept #161 : app$Armory[app$Arrow]
    │   │   │           │       └── field: racks (slot 0)
    │   │   │           └── args[1] > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: tallied #144 with T = app$Arrow
    │   │   │               └── args[0] > field:
    │   │   │                   ├── type: @primitives$ListRef[&app$Arrow]
    │   │   │                   ├── target: lent #163 : app$Armory[&app$Arrow]
    │   │   │                   └── field: racks (slot 0)
    │   │   ├── body[11] > let:
    │   │   │   ├── local: quiver #168 : app$Quiver
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Quiver
    │   │   │       ├── ctor: Quiver #138
    │   │   │       └── args:
    │   │   └── body[12] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[136] > type:
    │   │   ├── name: Bow #148
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[137] > verb:
    │   │   ├── signature: Bow() #149
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Bow
    │   │       └── fields[0] > field:
    │   │           ├── name: _arrows (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 3 : @concepts$Int
    │   ├── decls[138] > verb:
    │   │   ├── signature: @primitives$Unit fire(this app$Bow) mut #150
    │   │   ├── params[0]: this #169 : app$Bow
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── target: this #169 : app$Bow
    │   │   │   │   └── field: _arrows (slot 0)
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 2 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[139] > verb:
    │   │   ├── signature: @primitives$Unit volley(this T) mut #151
    │   │   └── body: checked per instance
    │   ├── decls[140] > type:
    │   │   ├── name: Gunrack #152
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[141] > alias:
    │   │   ├── name: Arrayed #153
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[142] > alias:
    │   │   ├── name: Pointed #154
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[143] > type:
    │   │   ├── name: Scoreboard #158
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[144] > verb:
    │   │   ├── signature: Scoreboard() #159
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Scoreboard
    │   │       └── fields[0] > field:
    │   │           ├── name: count (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[145] > verb:
    │   │   ├── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #160
    │   │   ├── params[0]: left #170 : app$Scoreboard
    │   │   ├── params[1]: right #171 : app$Scoreboard
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Scoreboard
    │   │       ├── ctor: Scoreboard #159
    │   │       └── args:
    │   ├── decls[146] > verb:
    │   │   ├── signature: T merged(T) #161
    │   │   └── body: checked per instance
    │   ├── decls[147] > verb:
    │   │   ├── signature: @primitives$Unit salvo(this T) mut #163
    │   │   └── body: checked per instance
    │   ├── decls[148] > type:
    │   │   ├── name: Medal #166
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[149] > verb:
    │   │   ├── signature: Medal(T) #167
    │   │   └── body: checked per instance
    │   ├── decls[150] > verb:
    │   │   ├── signature: @primitives$Unit shine(this app$Medal[T]) #168
    │   │   └── body: checked per instance
    │   ├── decls[151] > verb:
    │   │   ├── signature: @primitives$Unit buffed(T) #169
    │   │   └── body: checked per instance
    │   ├── decls[152] > type:
    │   │   ├── name: Stag #174
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[153] > verb:
    │   │   ├── signature: Stag() #175
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Stag
    │   │       └── fields[0] > field:
    │   │           ├── name: _tines (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 8 : @concepts$Int
    │   ├── decls[154] > verb:
    │   │   ├── signature: @primitives$Unit spotted(this app$Stag) #176
    │   │   ├── params[0]: this #172 : app$Stag
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[155] > type:
    │   │   ├── name: Longbow #177
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[156] > verb:
    │   │   ├── signature: Longbow() #178
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Longbow
    │   │       └── fields[0] > field:
    │   │           ├── name: _draw (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[157] > verb:
    │   │   ├── signature: @primitives$Unit hunt(this app$Longbow, U) #179
    │   │   └── body: checked per instance
    │   ├── decls[158] > verb:
    │   │   ├── signature: @primitives$Unit volleyAt(this T, U) #180
    │   │   └── body: checked per instance
    │   ├── decls[159] > type:
    │   │   ├── name: Javelin #182
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[160] > verb:
    │   │   ├── signature: Javelin() #183
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Javelin
    │   │       └── fields[0] > field:
    │   │           ├── name: _tips (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[161] > verb:
    │   │   ├── signature: @primitives$Unit hunt(this app$Javelin, U) #184
    │   │   └── body: checked per instance
    │   ├── decls[162] > type:
    │   │   ├── name: Ruler #187
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[163] > verb:
    │   │   ├── signature: Ruler() #188
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Ruler
    │   │       └── fields[0] > field:
    │   │           ├── name: _marks (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[164] > verb:
    │   │   ├── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #189
    │   │   └── body: checked per instance
    │   ├── decls[165] > verb:
    │   │   ├── signature: @primitives$Unit measured(T) #190
    │   │   └── body: checked per instance
    │   ├── decls[166] > type:
    │   │   ├── name: Counted #193
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[167] > verb:
    │   │   ├── signature: Counted(@concepts$Int) #194
    │   │   ├── params[0]: value #173 : @concepts$Int
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Counted
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: value #173 : @concepts$Int
    │   ├── decls[168] > verb:
    │   │   ├── signature: T fromZero(T FromLiteral) #195
    │   │   └── body: checked per instance
    │   ├── decls[169] > type:
    │   │   ├── name: Inn #198
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[170] > verb:
    │   │   ├── signature: Inn() #199
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Inn
    │   │       └── fields[0] > field:
    │   │           ├── name: rooms (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 3 : @concepts$Int
    │   ├── decls[171] > verb:
    │   │   ├── signature: @primitives$Unit host(this app$Inn, U Type) #200
    │   │   └── body: checked per instance
    │   ├── decls[172] > verb:
    │   │   ├── signature: @primitives$Unit lodged(T) #201
    │   │   └── body: checked per instance
    │   ├── decls[173] > verb:
    │   │   ├── signature: Inn.cap() #204
    │   │   ├── params:
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 9 : @concepts$Int
    │   ├── decls[174] > verb:
    │   │   ├── signature: @primitives$I64 capOf(T Capped) #205
    │   │   └── body: checked per instance
    │   ├── decls[175] > type:
    │   │   ├── name: Saber #214
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[176] > verb:
    │   │   ├── signature: Saber() #215
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Saber
    │   │       └── fields[0] > field:
    │   │           ├── name: edge (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[177] > verb:
    │   │   ├── signature: @primitives$Unit cut(this app$Saber, U) #216
    │   │   └── body: checked per instance
    │   ├── decls[178] > verb:
    │   │   ├── signature: @primitives$Unit slashed(T) #217
    │   │   └── body: checked per instance
    │   ├── decls[179] > verb:
    │   │   ├── signature: @primitives$Unit buffedUp(T) #225
    │   │   └── body: checked per instance
    │   ├── decls[180] > verb:
    │   │   ├── signature: @primitives$Unit glazed(T) #226
    │   │   └── body: checked per instance
    │   ├── decls[181] > verb:
    │   │   ├── signature: @primitives$Unit varnished(T) #229
    │   │   └── body: checked per instance
    │   ├── decls[182] > type:
    │   │   ├── name: Brooch #230
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[183] > verb:
    │   │   ├── signature: Brooch() #231
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Brooch
    │   │       └── fields[0] > field:
    │   │           ├── name: shine (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[184] > verb:
    │   │   ├── signature: @primitives$Unit burnish(this app$Brooch) #232
    │   │   ├── params[0]: this #174 : app$Brooch
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[185] > verb:
    │   │   ├── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #233
    │   │   ├── params[0]: this #175 : app$Brooch
    │   │   ├── params[1]: n #176 : @primitives$I64
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[186] > verb:
    │   │   ├── signature: @primitives$Unit combed(T) #238
    │   │   └── body: checked per instance
    │   ├── decls[187] > verb:
    │   │   ├── signature: @primitives$Unit grained(T) #239
    │   │   └── body: checked per instance
    │   ├── decls[188] > type:
    │   │   ├── name: Plank #240
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[189] > verb:
    │   │   ├── signature: Plank() #241
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Plank
    │   │       └── fields[0] > field:
    │   │           ├── name: length (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[190] > verb:
    │   │   ├── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #242
    │   │   ├── params[0]: this #177 : app$Plank
    │   │   ├── params[1]: grit #178 : @primitives$I64
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[191] > verb:
    │   │   ├── signature: Inn.vacancy() #243
    │   │   ├── params:
    │   │   └── body[0] > abort > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 0 : @concepts$Int
    │   ├── decls[192] > verb:
    │   │   ├── signature: @primitives$Unit armed() #244
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: bow #179 : app$Bow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Bow
    │   │   │       ├── ctor: Bow #149
    │   │   │       └── args:
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volley #151 with T = app$Bow
    │   │   │   └── args[0]: bow #179 : app$Bow
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: salvo #163 with T = app$Bow
    │   │   │   └── args[0]: bow #179 : app$Bow
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: app$Scoreboard
    │   │   │   ├── callee: merged #161 with T = app$Scoreboard
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Scoreboard
    │   │   │       ├── ctor: Scoreboard #159
    │   │   │       └── args:
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: buffed #169 with T = app$Medal[@primitives$I64]
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Medal[@primitives$I64]
    │   │   │       ├── ctor: Medal #167 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[5] > let:
    │   │   │   ├── local: longbow #180 : app$Longbow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Longbow
    │   │   │       ├── ctor: Longbow #178
    │   │   │       └── args:
    │   │   ├── body[6] > let:
    │   │   │   ├── local: stag #181 : app$Stag
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Stag
    │   │   │       ├── ctor: Stag #175
    │   │   │       └── args:
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volleyAt #180 with T = app$Longbow, U = app$Stag
    │   │   │   ├── args[0]: longbow #180 : app$Longbow
    │   │   │   └── args[1]: stag #181 : app$Stag
    │   │   ├── body[8] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volleyAt #180 with T = app$Javelin, U = app$Stag
    │   │   │   ├── args[0] > construct:
    │   │   │   │   ├── type: app$Javelin
    │   │   │   │   ├── ctor: Javelin #183
    │   │   │   │   └── args:
    │   │   │   └── args[1]: stag #181 : app$Stag
    │   │   ├── body[9] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: measured #190 with T = app$Ruler
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Ruler
    │   │   │       ├── ctor: Ruler #188
    │   │   │       └── args:
    │   │   ├── body[10] > let:
    │   │   │   ├── local: zeroCount #182 : app$Counted
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Counted
    │   │   │       ├── callee: fromZero #195 with T = app$Counted
    │   │   │       └── args[0]: type app$Counted : Type
    │   │   ├── body[11] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: lodged #201 with T = app$Inn
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Inn
    │   │   │       ├── ctor: Inn #199
    │   │   │       └── args:
    │   │   ├── body[12] > let:
    │   │   │   ├── local: innCap #183 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: capOf #205 with T = app$Inn
    │   │   │       └── args[0]: type app$Inn : Type
    │   │   ├── body[13] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: slashed #217 with T = app$Saber
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Saber
    │   │   │       ├── ctor: Saber #215
    │   │   │       └── args:
    │   │   ├── body[14] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: glazed #226 with T = app$Brooch
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Brooch
    │   │   │       ├── ctor: Brooch #231
    │   │   │       └── args:
    │   │   ├── body[15] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: varnished #229 with T = app$Brooch
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Brooch
    │   │   │       ├── ctor: Brooch #231
    │   │   │       └── args:
    │   │   ├── body[16] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: grained #239 with T = app$Plank
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Plank
    │   │   │       ├── ctor: Plank #241
    │   │   │       └── args:
    │   │   ├── body[17] > let:
    │   │   │   ├── local: rooms #185 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: Inn.vacancy #243
    │   │   │       ├── args:
    │   │   │       └── handler:
    │   │   │           ├── binder: full #184 : @primitives$I64
    │   │   │           └── body[0] > resolve: full #184 : @primitives$I64
    │   │   └── body[18] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[193] > type:
    │   │   ├── name: Level #245
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[194] > verb:
    │   │   ├── signature: Level(@primitives$I64) #246
    │   │   ├── params[0]: value #186 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Level
    │   │       └── fields[0] > field:
    │   │           ├── name: value (slot 0)
    │   │           └── value: value #186 : @primitives$I64
    │   ├── decls[195] > type:
    │   │   ├── name: Knob #247
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[196] > verb:
    │   │   ├── signature: Knob(app$Level) #248
    │   │   ├── params[0]: level #187 : app$Level
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Knob
    │   │       └── fields[0] > field:
    │   │           ├── name: level (slot 0)
    │   │           └── value: level #187 : app$Level
    │   ├── decls[197] > verb:
    │   │   ├── signature: @primitives$I64 sense(&app$Knob) #249
    │   │   ├── params[0]: knob #188 : &app$Knob
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target: knob #188 : &app$Knob
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[198] > verb:
    │   │   ├── signature: @primitives$Unit turn(this app$Level) mut #250
    │   │   ├── params[0]: this #189 : app$Level
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── target: this #189 : app$Level
    │   │   │   │   └── field: value (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: @operators$add
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── target: this #189 : app$Level
    │   │   │       │   └── field: value (slot 0)
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[199] > verb:
    │   │   ├── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #251
    │   │   ├── params[0]: count #190 : @primitives$I64
    │   │   ├── params[1]: body #191 : @concepts$Block[@primitives$I64]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0]: count #190 : @primitives$I64
    │   │   │   └── args[1]: body #191 : @concepts$Block[@primitives$I64]
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[200] > verb:
    │   │   ├── signature: @primitives$Unit branched(@primitives$Bool) #252
    │   │   ├── params[0]: flag #192 : @primitives$Bool
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #193 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #248
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #194 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #248
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #195 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #248
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #196 : &app$Knob
    │   │   │   └── value: knob #193 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #197 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #249
    │   │   │           └── args[0]: view #196 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #198 : &app$Knob
    │   │   │   └── value: spare #194 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: flag #192 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > assign:
    │   │   │       ├── target: other #198 : &app$Knob
    │   │   │       └── value: third #195 : app$Knob
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #250
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #198 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[8] > assign:
    │   │   │   ├── target: other #198 : &app$Knob
    │   │   │   └── value: view #196 : &app$Knob
    │   │   ├── body[9] > assign:
    │   │   │   ├── target: other #198 : &app$Knob
    │   │   │   └── value: spare #194 : app$Knob
    │   │   ├── body[10] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #250
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #198 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[11] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[201] > verb:
    │   │   ├── signature: @primitives$Unit looped() #253
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #199 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #248
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #200 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #248
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #201 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #248
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #202 : &app$Knob
    │   │   │   └── value: knob #199 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #203 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #249
    │   │   │           └── args[0]: view #202 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #204 : &app$Knob
    │   │   │   └── value: spare #200 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #251
    │   │   │   ├── args[0] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 2 : @concepts$Int
    │   │   │   ├── args[1] > block[0] > do > call:
    │   │   │   │   ├── type: @primitives$Unit
    │   │   │   │   ├── callee: turn #250
    │   │   │   │   └── args[0] > field:
    │   │   │   │       ├── type: app$Level
    │   │   │   │       ├── target: other #204 : &app$Knob
    │   │   │   │       └── field: level (slot 0)
    │   │   │   └── args[1] > block[1] > assign:
    │   │   │       ├── target: other #204 : &app$Knob
    │   │   │       └── value: third #201 : app$Knob
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[202] > type:
    │   │   ├── name: Grip #254
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[203] > verb:
    │   │   ├── signature: Grip(&app$Knob) #255
    │   │   ├── params[0]: knob #205 : &app$Knob
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Grip
    │   │       └── fields[0] > field:
    │   │           ├── name: knob (slot 0)
    │   │           └── value: knob #205 : &app$Knob
    │   ├── decls[204] > verb:
    │   │   ├── signature: @primitives$Unit squeeze(this app$Grip) mut #256
    │   │   ├── params[0]: this #206 : app$Grip
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #250
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: this #206 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[205] > verb:
    │   │   ├── signature: @primitives$Unit gripped() #257
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #207 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #248
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #208 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #248
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #209 : &app$Knob
    │   │   │   └── value: knob #207 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: grip #210 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #255
    │   │   │       └── args[0]: spare #208 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #211 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #249
    │   │   │           └── args[0]: view #209 : &app$Knob
    │   │   ├── body[5] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #250
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: grip #210 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: squeeze #256
    │   │   │   └── args[0]: grip #210 : app$Grip
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[206] > verb:
    │   │   ├── signature: @primitives$I64 feel(app$Grip) #258
    │   │   ├── params[0]: grip #212 : app$Grip
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target > field:
    │   │       │   │   ├── type: &app$Knob
    │   │       │   │   ├── target: grip #212 : app$Grip
    │   │       │   │   └── field: knob (slot 0)
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[207] > verb:
    │   │   ├── signature: @primitives$Unit felt() #259
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #213 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #248
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #214 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #248
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: grip #215 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #255
    │   │   │       └── args[0]: spare #214 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #216 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: feel #258
    │   │   │           └── args[0]: grip #215 : app$Grip
    │   │   ├── body[4] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: app$Level
    │   │   │   │   ├── target: knob #213 : app$Knob
    │   │   │   │   └── field: level (slot 0)
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Level
    │   │   │       ├── ctor: Level #246
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[208] > type:
    │   │   ├── name: Dock #260
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[209] > verb:
    │   │   ├── signature: @primitives$I64 docked(&app$Dock) #261
    │   │   ├── params[0]: dock #217 : &app$Dock
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 1 : @concepts$Int
    │   ├── decls[210] > verb:
    │   │   ├── signature: @primitives$Unit bound() #262
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: dock #218 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: other #219 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #220 : &app$Dock
    │   │   │   └── value: dock #218 : app$Dock
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #221 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: docked #261
    │   │   │           └── args[0]: view #220 : &app$Dock
    │   │   ├── body[4] > let:
    │   │   │   ├── local: n #224 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: other #219 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #222 : app$Level <- full
    │   │   │       │   ├── body[0] > do > call:
    │   │   │       │   │   ├── type: @primitives$Unit
    │   │   │       │   │   ├── callee: turn #250
    │   │   │       │   │   └── args[0]: l #222 : app$Level
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #223 : @primitives$I64 <- empty
    │   │   │           └── body[0] > return: u #223 : @primitives$I64
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[211] > verb:
    │   │   ├── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #263
    │   │   ├── params[0]: this #225 : app$Knob
    │   │   ├── params[1]: other #226 : &app$Knob
    │   │   ├── body[0] > let:
    │   │   │   ├── local: seen #227 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #249
    │   │   │           └── args[0]: other #226 : &app$Knob
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #250
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: this #225 : app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[212] > verb:
    │   │   ├── signature: @primitives$Unit shared() #264
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #228 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #248
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #229 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #248
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: share #263
    │   │   │   ├── args[0]: knob #228 : app$Knob
    │   │   │   └── args[1]: spare #229 : app$Knob
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[213] > verb:
    │   │   ├── signature: @primitives$Unit arms() #265
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #230 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #248
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #231 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #248
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #246
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #232 : &app$Knob
    │   │   │   └── value: knob #230 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #233 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #249
    │   │   │           └── args[0]: view #232 : &app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: other #234 : &app$Knob
    │   │   │   └── value: spare #231 : app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: dock #235 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: empty
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 0 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: n #238 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: dock #235 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #236 : app$Level <- full
    │   │   │       │   ├── body[0] > assign:
    │   │   │       │   │   ├── target: other #234 : &app$Knob
    │   │   │       │   │   └── value: view #232 : &app$Knob
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #237 : @primitives$I64 <- empty
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: turn #250
    │   │   │           │   └── args[0] > field:
    │   │   │           │       ├── type: app$Level
    │   │   │           │       ├── target: other #234 : &app$Knob
    │   │   │           │       └── field: level (slot 0)
    │   │   │           └── body[1] > return: u #237 : @primitives$I64
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[214] > verb:
    │   │   ├── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #266
    │   │   ├── params[0]: n #239 : @primitives$I64
    │   │   └── body[0] > return: n #239 : @primitives$I64
    │   └── decls[215] > verb:
    │       ├── signature: @primitives$Unit settledFirst() #267
    │       ├── params:
    │       ├── body[0] > let:
    │       │   ├── local: knob #240 : app$Knob
    │       │   └── value > construct:
    │       │       ├── type: app$Knob
    │       │       ├── ctor: Knob #248
    │       │       └── args[0] > construct:
    │       │           ├── type: app$Level
    │       │           ├── ctor: Level #246
    │       │           └── args[0] > construct:
    │       │               ├── type: @primitives$I64
    │       │               ├── ctor: @primitives$I64
    │       │               └── args[0]: 1 : @concepts$Int
    │       ├── body[1] > let:
    │       │   ├── local: view #241 : &app$Knob
    │       │   └── value: knob #240 : app$Knob
    │       ├── body[2] > let:
    │       │   ├── local: halved #243 : @primitives$I64
    │       │   └── value > spawn:
    │       │       ├── type: @primitives$I64
    │       │       └── call > call:
    │       │           ├── type: @primitives$I64
    │       │           ├── callee: halving #266
    │       │           ├── args[0] > construct:
    │       │           │   ├── type: @primitives$I64
    │       │           │   ├── ctor: @primitives$I64
    │       │           │   └── args[0]: 4 : @concepts$Int
    │       │           └── handler:
    │       │               ├── binder: e #242 : @primitives$String
    │       │               ├── body[0] > assign:
    │       │               │   ├── target > field:
    │       │               │   │   ├── type: app$Level
    │       │               │   │   ├── target: knob #240 : app$Knob
    │       │               │   │   └── field: level (slot 0)
    │       │               │   └── value > construct:
    │       │               │       ├── type: app$Level
    │       │               │       ├── ctor: Level #246
    │       │               │       └── args[0] > construct:
    │       │               │           ├── type: @primitives$I64
    │       │               │           ├── ctor: @primitives$I64
    │       │               │           └── args[0]: 0 : @concepts$Int
    │       │               └── body[1] > resolve > construct:
    │       │                   ├── type: @primitives$I64
    │       │                   ├── ctor: @primitives$I64
    │       │                   └── args[0]: 0 : @concepts$Int
    │       ├── body[3] > let:
    │       │   ├── local: n #244 : @primitives$I64
    │       │   └── value: halved #243 : @primitives$I64
    │       ├── body[4] > let:
    │       │   ├── local: seen #245 : @primitives$I64
    │       │   └── value > spawn:
    │       │       ├── type: @primitives$I64
    │       │       └── call > call:
    │       │           ├── type: @primitives$I64
    │       │           ├── callee: sense #249
    │       │           └── args[0]: view #241 : &app$Knob
    │       └── body[5] > return > construct:
    │           ├── type: @primitives$Unit
    │           ├── ctor: @primitives$Unit
    │           └── args:
    ├── packages[1] > package:
    │   ├── name: shapes
    │   ├── decls[0] > alias:
    │   │   ├── name: Float #268
    │   │   └── target: @primitives$F64
    │   ├── decls[1] > alias:
    │   │   ├── name: Unit #269
    │   │   └── target: @primitives$Unit
    │   ├── decls[2] > alias:
    │   │   ├── name: String #270
    │   │   └── target: @primitives$String
    │   ├── decls[3] > type:
    │   │   ├── name: Vec2 #271
    │   │   ├── kind: value
    │   │   ├── struct[0]: x : @primitives$F64
    │   │   └── struct[1]: y : @primitives$F64
    │   ├── decls[4] > verb:
    │   │   ├── signature: Vec2(@primitives$F64, @primitives$F64) #272
    │   │   ├── params[0]: x #246 : @primitives$F64
    │   │   ├── params[1]: y #247 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #246 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #247 : @primitives$F64
    │   ├── decls[5] > verb:
    │   │   ├── signature: Vec2.zero() #273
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
    │   │   ├── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #274
    │   │   ├── params[0]: x #250 : @primitives$F64
    │   │   ├── params[1]: y #251 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #250 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #251 : @primitives$F64
    │   ├── decls[7] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #275
    │   │   ├── params[0]: left #252 : shapes$Vec2
    │   │   ├── params[1]: right #253 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #272
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$add
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: left #252 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: right #253 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #252 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #253 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[8] > verb:
    │   │   ├── signature: shapes$Vec2 ~(shapes$Vec2) #276
    │   │   ├── params[0]: value #254 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #272
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$negate
    │   │       │   └── args[0] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: value #254 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$negate
    │   │           └── args[0] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: value #254 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[9] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #277
    │   │   ├── params[0]: left #255 : shapes$Vec2
    │   │   ├── params[1]: right #256 : @concepts$Float
    │   │   └── body[0] > return > op:
    │   │       ├── type: shapes$Vec2
    │   │       ├── op: +
    │   │       ├── impl: + #275
    │   │       ├── left: left #255 : shapes$Vec2
    │   │       └── right > construct:
    │   │           ├── type: shapes$Vec2
    │   │           ├── ctor: Vec2 #280
    │   │           └── args[0]: right #256 : @concepts$Float
    │   ├── decls[10] > verb:
    │   │   ├── signature: @primitives$F64 length(this shapes$Vec2) #278
    │   │   ├── params[0]: this #257 : shapes$Vec2
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$multiply
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: this #257 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: this #257 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$multiply
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: this #257 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: this #257 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[11] > verb:
    │   │   ├── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #279
    │   │   ├── params[0]: this #258 : shapes$Vec2
    │   │   ├── params[1]: by #259 : @primitives$F64
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #258 : shapes$Vec2
    │   │   │   │   └── field: x (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #258 : shapes$Vec2
    │   │   │       │   └── field: x (slot 0)
    │   │   │       └── args[1]: by #259 : @primitives$F64
    │   │   ├── body[1] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #258 : shapes$Vec2
    │   │   │   │   └── field: y (slot 1)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #258 : shapes$Vec2
    │   │   │       │   └── field: y (slot 1)
    │   │   │       └── args[1]: by #259 : @primitives$F64
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[12] > verb:
    │   │   ├── signature: implicit Vec2(@concepts$Float) #280
    │   │   ├── params[0]: value #260 : @concepts$Float
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value > construct:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── ctor: @primitives$F64
    │   │       │       └── args[0]: value #260 : @concepts$Float
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: value #260 : @concepts$Float
    │   ├── decls[13] > type:
    │   │   ├── name: Shape #281
    │   │   ├── kind: reference
    │   │   ├── variant[0]: circle : @primitives$F64
    │   │   ├── variant[1]: square : @primitives$F64
    │   │   └── variant[2]: point : shapes$Vec2
    │   ├── decls[14] > type:
    │   │   ├── name: Corner #282
    │   │   ├── kind: value
    │   │   ├── enum[0]: topLeft
    │   │   ├── enum[1]: topRight
    │   │   ├── enum[2]: bottomLeft
    │   │   └── enum[3]: bottomRight
    │   ├── decls[15] > enum_map:
    │   │   ├── map: shapes$Corner.label #283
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
    │   │   ├── name: Meters #284
    │   │   ├── kind: value
    │   │   └── struct[0]: _value : @primitives$F64
    │   ├── decls[17] > verb:
    │   │   ├── signature: Meters(@primitives$F64) #285
    │   │   ├── params[0]: value #261 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Meters
    │   │       └── fields[0] > field:
    │   │           ├── name: _value (slot 0)
    │   │           └── value: value #261 : @primitives$F64
    │   ├── decls[18] > verb:
    │   │   ├── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #286
    │   │   ├── params[0]: left #262 : shapes$Meters
    │   │   ├── params[1]: right #263 : shapes$Meters
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Meters
    │   │       ├── ctor: Meters #285
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #262 : shapes$Meters
    │   │           │   └── field: _value (slot 0)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #263 : shapes$Meters
    │   │               └── field: _value (slot 0)
    │   ├── decls[19] > verb:
    │   │   ├── signature: @primitives$F64 inFeet(shapes$Meters) #287
    │   │   ├── params[0]: distance #264 : shapes$Meters
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$multiply
    │   │       ├── args[0] > field:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── target: distance #264 : shapes$Meters
    │   │       │   └── field: _value (slot 0)
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 3.28 : @concepts$Float
    │   ├── decls[20] > verb:
    │   │   ├── signature: @primitives$F64 _half(@primitives$F64) #288
    │   │   ├── params[0]: value #265 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$divide
    │   │       ├── args[0]: value #265 : @primitives$F64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 2.0 : @concepts$Float
    │   ├── decls[21] > verb:
    │   │   ├── signature: @primitives$F64 area(&shapes$Shape) #289
    │   │   ├── params[0]: shape #266 : &shapes$Shape
    │   │   └── body[0] > return > match:
    │   │       ├── type: @primitives$F64
    │   │       ├── scrutinees[0]: shape #266 : &shapes$Shape
    │   │       ├── arms[0] > arm:
    │   │       │   ├── patterns[0]: r #267 : @primitives$F64 <- circle
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: @operators$multiply
    │   │       │       ├── args[0]: r #267 : @primitives$F64
    │   │       │       └── args[1]: r #267 : @primitives$F64
    │   │       ├── arms[1] > arm:
    │   │       │   ├── patterns[0]: s #268 : @primitives$F64 <- square
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: _half #288
    │   │       │       └── args[0] > call:
    │   │       │           ├── type: @primitives$F64
    │   │       │           ├── callee: @operators$add
    │   │       │           ├── args[0]: s #268 : @primitives$F64
    │   │       │           └── args[1]: s #268 : @primitives$F64
    │   │       └── arms[2] > arm:
    │   │           ├── patterns[0]: point
    │   │           └── body[0] > return > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: 0.0 : @concepts$Float
    │   ├── decls[22] > verb:
    │   │   ├── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #290
    │   │   └── body: checked per instance
    │   └── decls[23] > verb:
    │       ├── signature: implicit @primitives$String(shapes$Vec2) #291
    │       ├── params[0]: v #269 : shapes$Vec2
    │       └── body[0] > return > construct:
    │           ├── type: @primitives$String
    │           ├── ctor: @primitives$String
    │           └── args[0]: "vec2" : @concepts$String
    ├── instances[0] > instance:
    │   ├── of: pitchOf #16 with T = app$Lute
    │   ├── params[0]: x #358 : app$Lute
    │   └── body[0] > return: Lute.pitch #14 : @primitives$I64
    ├── instances[1] > instance:
    │   ├── of: each #22 with T = app$Lamp
    │   ├── params[0]: values #355 : &@primitives$ListRef[^app$Lamp]
    │   ├── params[1]: body #356 : @concepts$Block[app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = app$Lamp
    │   │   │   └── args[0]: values #355 : &@primitives$ListRef[^app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #357 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = app$Lamp
    │   │           │   ├── target: values #355 : &@primitives$ListRef[^app$Lamp]
    │   │           │   └── args[0]: position #357 : @primitives$I64
    │   │           └── args[1]: body #356 : @concepts$Block[app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[2] > instance:
    │   ├── of: each #23 with T = app$Lamp
    │   ├── params[0]: values #352 : &@primitives$ListRef[&app$Lamp]
    │   ├── params[1]: body #353 : @concepts$Block[&app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = app$Lamp
    │   │   │   └── args[0]: values #352 : &@primitives$ListRef[&app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #354 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: &app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = app$Lamp
    │   │           │   ├── target: values #352 : &@primitives$ListRef[&app$Lamp]
    │   │           │   └── args[0]: position #354 : @primitives$I64
    │   │           └── args[1]: body #353 : @concepts$Block[&app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[3] > instance:
    │   ├── of: Crate #34 with T = @primitives$I64
    │   ├── params[0]: held #344 : ^@primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Crate[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #344 : @primitives$I64
    ├── instances[4] > instance:
    │   ├── of: Crate #34 with T = app$Gauge
    │   ├── params[0]: held #351 : ^app$Gauge
    │   └── body[0] > return > init:
    │       ├── type: app$Crate[app$Gauge]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #351 : app$Gauge
    ├── instances[5] > instance:
    │   ├── of: Slot #36 with T = @primitives$I64
    │   ├── params[0]: held #348 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Slot[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #348 : @primitives$I64
    ├── instances[6] > instance:
    │   ├── of: Pointer #38 with T = app$Gauge
    │   ├── params[0]: at #346 : &app$Gauge
    │   └── body[0] > return > init:
    │       ├── type: app$Pointer[app$Gauge]
    │       └── fields[0] > field:
    │           ├── name: at (slot 0)
    │           └── value: at #346 : &app$Gauge
    ├── instances[7] > instance:
    │   ├── of: packed #39 with T = @primitives$I64
    │   ├── params[0]: held #349 : ^@primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[@primitives$I64]
    │       ├── ctor: Crate #34 with T = @primitives$I64
    │       └── args[0]: held #349 : @primitives$I64
    ├── instances[8] > instance:
    │   ├── of: packed #39 with T = app$Gauge
    │   ├── params[0]: held #350 : ^app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[app$Gauge]
    │       ├── ctor: Crate #34 with T = app$Gauge
    │       └── args[0]: held #350 : app$Gauge
    ├── instances[9] > instance:
    │   ├── of: slotted #40 with T = @primitives$I64
    │   ├── params[0]: held #347 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Slot[@primitives$I64]
    │       ├── ctor: Slot #36 with T = @primitives$I64
    │       └── args[0]: held #347 : @primitives$I64
    ├── instances[10] > instance:
    │   ├── of: touched #41 with T = app$Gauge
    │   ├── params[0]: at #345 : &app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[11] > instance:
    │   ├── of: widened #42 with T = @primitives$I64
    │   ├── params[0]: held #343 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[@primitives$I64]
    │       ├── ctor: Crate #34 with T = @primitives$I64
    │       └── args[0]: held #343 : @primitives$I64
    ├── instances[12] > instance:
    │   ├── of: forwarded #43 with T = app$Gauge
    │   ├── params[0]: at #342 : &app$Gauge
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: touched #41 with T = app$Gauge
    │       └── args[0]: at #342 : &app$Gauge
    ├── instances[13] > instance:
    │   ├── of: anywhere #44 with T = app$Gauge
    │   ├── params[0]: at #340 : &app$Gauge
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: counted #45 with T = app$Gauge
    │       └── args[0]: at #340 : &app$Gauge
    ├── instances[14] > instance:
    │   ├── of: counted #45 with T = app$Gauge
    │   ├── params[0]: x #341 : app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[15] > instance:
    │   ├── of: weighed #46 with S = @primitives$I64
    │   ├── params[0]: this #338 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[16] > instance:
    │   ├── of: weighed #46 with S = app$Gauge
    │   ├── params[0]: this #339 : app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[17] > instance:
    │   ├── of: pick #59 with T = @primitives$F64
    │   ├── params[0]: first #324 : @primitives$F64
    │   ├── params[1]: second #325 : @primitives$F64
    │   ├── params[2]: takeFirst #326 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #327 : @primitives$F64
    │   │   └── value: second #325 : @primitives$F64
    │   ├── body[1] > let:
    │   │   ├── local: ran #328 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #54
    │   │       ├── args[0]: takeFirst #326 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #327 : @primitives$F64
    │   │           └── value: first #324 : @primitives$F64
    │   └── body[2] > return: chosen #327 : @primitives$F64
    ├── instances[18] > instance:
    │   ├── of: pick #59 with T = @primitives$I64
    │   ├── params[0]: first #329 : @primitives$I64
    │   ├── params[1]: second #330 : @primitives$I64
    │   ├── params[2]: takeFirst #331 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #332 : @primitives$I64
    │   │   └── value: second #330 : @primitives$I64
    │   ├── body[1] > let:
    │   │   ├── local: ran #333 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #54
    │   │       ├── args[0]: takeFirst #331 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #332 : @primitives$I64
    │   │           └── value: first #329 : @primitives$I64
    │   └── body[2] > return: chosen #332 : @primitives$I64
    ├── instances[19] > instance:
    │   ├── of: Pair #61 with T = @primitives$F64
    │   ├── params[0]: left #334 : @primitives$F64
    │   ├── params[1]: right #335 : @primitives$F64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$F64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #334 : @primitives$F64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #335 : @primitives$F64
    ├── instances[20] > instance:
    │   ├── of: Pair #61 with T = @primitives$I64
    │   ├── params[0]: left #336 : @primitives$I64
    │   ├── params[1]: right #337 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$I64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #336 : @primitives$I64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #337 : @primitives$I64
    ├── instances[21] > instance:
    │   ├── of: sum #62 with T = @primitives$F64
    │   ├── params[0]: pair #322 : app$Pair[@primitives$F64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$F64
    │       ├── callee: @operators$add
    │       ├── args[0] > field:
    │       │   ├── type: @primitives$F64
    │       │   ├── target: pair #322 : app$Pair[@primitives$F64]
    │       │   └── field: left (slot 0)
    │       └── args[1] > field:
    │           ├── type: @primitives$F64
    │           ├── target: pair #322 : app$Pair[@primitives$F64]
    │           └── field: right (slot 1)
    ├── instances[22] > instance:
    │   ├── of: sum #62 with T = @primitives$I64
    │   ├── params[0]: pair #323 : app$Pair[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @operators$add
    │       ├── args[0] > field:
    │       │   ├── type: @primitives$I64
    │       │   ├── target: pair #323 : app$Pair[@primitives$I64]
    │       │   └── field: left (slot 0)
    │       └── args[1] > field:
    │           ├── type: @primitives$I64
    │           ├── target: pair #323 : app$Pair[@primitives$I64]
    │           └── field: right (slot 1)
    ├── instances[23] > instance:
    │   ├── of: elementCount #63 with T = @primitives$I64, n = 3
    │   ├── params[0]: values #321 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[24] > instance:
    │   ├── of: measured #64 with n = 3
    │   ├── params[0]: values #320 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[25] > instance:
    │   ├── of: relayed #65 with n = 3
    │   ├── params[0]: values #316 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: measured #64 with n = 3
    │       ├── args[0]: values #316 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: n = 3 : @concepts$Int
    ├── instances[26] > instance:
    │   ├── of: forwarded #66 with count = 3
    │   ├── params[0]: values #315 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: relayed #65 with n = 3
    │       ├── args[0]: values #315 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: count = 3 : @concepts$Int
    ├── instances[27] > instance:
    │   ├── of: sizedLike #67 with n = 3
    │   ├── params[0]: values #317 : @primitives$Array[@primitives$I64, 3]
    │   ├── body[0] > let:
    │   │   ├── local: measure #319 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │   └── value > lambda:
    │   │       ├── type: [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │       ├── params[0]: held #318 : @primitives$Array[@primitives$I64, 3]
    │   │       └── body[0] > return > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: n = 3 : @concepts$Int
    │   └── body[1] > return > call_value:
    │       ├── type: @primitives$I64
    │       ├── callee: measure #319 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │       └── args[0]: values #317 : @primitives$Array[@primitives$I64, 3]
    ├── instances[28] > instance:
    │   ├── of: Holder #76 with T = @primitives$I64
    │   ├── params[0]: item #314 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Holder[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: item (slot 0)
    │           └── value: item #314 : @primitives$I64
    ├── instances[29] > instance:
    │   ├── of: relayed #77 with T = @primitives$I64
    │   ├── params[0]: seed #312 : ^@primitives$I64
    │   ├── body[0] > let:
    │   │   ├── local: kept #313 : @primitives$I64
    │   │   └── value: seed #312 : @primitives$I64
    │   └── body[1] > return: kept #313 : @primitives$I64
    ├── instances[30] > instance:
    │   ├── of: relayed #77 with T = shapes$Shape
    │   ├── params[0]: seed #310 : ^shapes$Shape
    │   ├── body[0] > let:
    │   │   ├── local: kept #311 : ^shapes$Shape
    │   │   └── value: seed #310 : shapes$Shape
    │   └── body[1] > return: kept #311 : shapes$Shape
    ├── instances[31] > instance:
    │   ├── of: zeroed #78 with T = app$Grain
    │   ├── params[0]: like #308 : app$Grain
    │   ├── body[0] > let:
    │   │   ├── local: made #309 : app$Grain
    │   │   └── value > construct:
    │   │       ├── type: app$Grain
    │   │       ├── ctor: Grain #90
    │   │       └── args[0]: 0 : @concepts$Int
    │   └── body[1] > return: made #309 : app$Grain
    ├── instances[32] > instance:
    │   ├── of: Pair.zeros #91 with T = app$Grain
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[app$Grain]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value > construct:
    │       │       ├── type: app$Grain
    │       │       ├── ctor: Grain #90
    │       │       └── args[0]: 0 : @concepts$Int
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value > construct:
    │               ├── type: app$Grain
    │               ├── ctor: Grain #90
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[33] > instance:
    │   ├── of: Rack #95 with T = @primitives$I64
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Rack[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: duos (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[^app$Duo[@primitives$I64]]
    │               ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │               └── args[0]: type ^app$Duo[@primitives$I64] : Type
    ├── instances[34] > instance:
    │   ├── of: Tally #96 with T = @primitives$Array[@primitives$I64, 4], n = 4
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
    │   ├── of: Tally #96 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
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
    │   ├── of: Tally #96 with T = [@primitives$I64|@primitives$F64], n = 1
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
    │   ├── of: Tally #96 with T = app$Duo[&shapes$Shape], n = 3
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
    │   ├── of: Tally #97 with T = shapes$Shape, n = 2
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
    │   ├── of: Grid #99 with T = @primitives$I64, n = 4
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Grid[@primitives$I64, 4]
    │       └── fields[0] > field:
    │           ├── name: rows (slot 0)
    │           └── value > construct:
    │               ├── type: app$Tally[@primitives$Array[@primitives$I64, 4], 4]
    │               ├── ctor: Tally #96 with T = @primitives$Array[@primitives$I64, 4], n = 4
    │               ├── args[0]: type @primitives$Array[@primitives$I64, 4] : Type
    │               └── args[1]: n = 4 : @concepts$Int
    ├── instances[40] > instance:
    │   ├── of: emptyOf #101 with T = [@primitives$I64|@primitives$F64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │       ├── ctor: @primitives$ListRef with T = [@primitives$I64|@primitives$F64]
    │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    ├── instances[41] > instance:
    │   ├── of: emptyOf #102 with T = app$Duo[&shapes$Shape]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[^app$Duo[&shapes$Shape]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[&shapes$Shape]
    │       └── args[0]: type ^app$Duo[&shapes$Shape] : Type
    ├── instances[42] > instance:
    │   ├── of: emptyOf #102 with T = app$Duo[@primitives$I64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[^app$Duo[@primitives$I64]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │       └── args[0]: type ^app$Duo[@primitives$I64] : Type
    ├── instances[43] > instance:
    │   ├── of: zeroOf #103 with T = app$Grain
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: app$Grain
    │       ├── ctor: Grain #90
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[44] > instance:
    │   ├── of: sized #104 with T = app$Duo[@primitives$F64]
    │   ├── params[0]: this #305 : @primitives$I64
    │   └── body[0] > return: this #305 : @primitives$I64
    ├── instances[45] > instance:
    │   ├── of: sized #105 with T = shapes$Shape
    │   ├── params[0]: this #307 : @primitives$I64
    │   └── body[0] > return: this #307 : @primitives$I64
    ├── instances[46] > instance:
    │   ├── of: bump #106 with T = app$Duo[@primitives$I64]
    │   ├── params[0]: this #306 : @primitives$I64
    │   ├── body[0] > assign:
    │   │   ├── target: this #306 : @primitives$I64
    │   │   └── value > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0]: this #306 : @primitives$I64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 1 : @concepts$Int
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[47] > instance:
    │   ├── of: spin #112 with T = @primitives$I64
    │   ├── params[0]: n #301 : @primitives$I64
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: spin #112 with T = @primitives$I64
    │       ├── args[0]: type @primitives$I64 : Type
    │       └── args[1]: n #301 : @primitives$I64
    ├── instances[48] > instance:
    │   ├── of: markOf #116 with T = app$Mark
    │   ├── params[0]: value #300 : app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[49] > instance:
    │   ├── of: keptOf #117 with T = app$Mark
    │   ├── params[0]: value #299 : &app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[50] > instance:
    │   ├── of: modeNamed #118 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[51] > instance:
    │   ├── of: modeNamed #119 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[52] > instance:
    │   ├── of: modeNamed #120 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 3 : @concepts$Int
    ├── instances[53] > instance:
    │   ├── of: storedBy #123 with T = @primitives$I64
    │   ├── params[0]: value #298 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[54] > instance:
    │   ├── of: storedBy #124 with T = app$Mark
    │   ├── params[0]: value #297 : ^app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[55] > instance:
    │   ├── of: listed #126 with T = app$Mark
    │   ├── params[0]: values #296 : &@primitives$ListRef[^app$Mark]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 3 : @concepts$Int
    ├── instances[56] > instance:
    │   ├── of: listed #127 with T = app$Mark
    │   ├── params[0]: values #295 : &@primitives$ListRef[&app$Mark]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[57] > instance:
    │   ├── of: Armory #132 with T = app$Arrow
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Armory[app$Arrow]
    │       └── fields[0] > field:
    │           ├── name: racks (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[^app$Arrow]
    │               ├── ctor: @primitives$ListRef with T = app$Arrow
    │               └── args[0]: type ^app$Arrow : Type
    ├── instances[58] > instance:
    │   ├── of: Armory #133 with T = app$Arrow
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Armory[&app$Arrow]
    │       └── fields[0] > field:
    │           ├── name: racks (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[&app$Arrow]
    │               ├── ctor: @primitives$ListRef with T = app$Arrow
    │               └── args[0]: type &app$Arrow : Type
    ├── instances[59] > instance:
    │   ├── of: tallied #142 with T = @primitives$I64
    │   ├── params[0]: values #294 : &@primitives$ListRef[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = @primitives$I64
    │       └── args[0]: values #294 : &@primitives$ListRef[@primitives$I64]
    ├── instances[60] > instance:
    │   ├── of: tallied #143 with T = app$Arrow
    │   ├── params[0]: values #293 : &@primitives$ListRef[^app$Arrow]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = app$Arrow
    │       └── args[0]: values #293 : &@primitives$ListRef[^app$Arrow]
    ├── instances[61] > instance:
    │   ├── of: tallied #144 with T = app$Arrow
    │   ├── params[0]: values #292 : &@primitives$ListRef[&app$Arrow]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = app$Arrow
    │       └── args[0]: values #292 : &@primitives$ListRef[&app$Arrow]
    ├── instances[62] > instance:
    │   ├── of: volley #151 with T = app$Bow
    │   ├── params[0]: this #291 : app$Bow
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: fire #150
    │   │   └── args[0]: this #291 : app$Bow
    │   ├── body[1] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: fire #150
    │   │   └── args[0]: this #291 : app$Bow
    │   └── body[2] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[63] > instance:
    │   ├── of: merged #161 with T = app$Scoreboard
    │   ├── params[0]: x #289 : app$Scoreboard
    │   └── body[0] > return > op:
    │       ├── type: app$Scoreboard
    │       ├── op: +
    │       ├── impl: + #160
    │       ├── left: x #289 : app$Scoreboard
    │       └── right: x #289 : app$Scoreboard
    ├── instances[64] > instance:
    │   ├── of: salvo #163 with T = app$Bow
    │   ├── params[0]: this #290 : app$Bow
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: volley #151 with T = app$Bow
    │   │   └── args[0]: this #290 : app$Bow
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[65] > instance:
    │   ├── of: Medal #167 with T = @primitives$I64
    │   ├── params[0]: held #288 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Medal[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #288 : @primitives$I64
    ├── instances[66] > instance:
    │   ├── of: shine #168 with T = @primitives$I64
    │   ├── params[0]: this #287 : app$Medal[@primitives$I64]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[67] > instance:
    │   ├── of: buffed #169 with T = app$Medal[@primitives$I64]
    │   ├── params[0]: x #286 : app$Medal[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: shine #168 with T = @primitives$I64
    │       └── args[0]: x #286 : app$Medal[@primitives$I64]
    ├── instances[68] > instance:
    │   ├── of: hunt #179 with U = app$Stag
    │   ├── params[0]: this #284 : app$Longbow
    │   ├── params[1]: target #285 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: spotted #176
    │       └── args[0]: target #285 : app$Stag
    ├── instances[69] > instance:
    │   ├── of: volleyAt #180 with T = app$Javelin, U = app$Stag
    │   ├── params[0]: this #278 : app$Javelin
    │   ├── params[1]: at #279 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: hunt #184 with U = app$Stag
    │       ├── args[0]: this #278 : app$Javelin
    │       └── args[1]: at #279 : app$Stag
    ├── instances[70] > instance:
    │   ├── of: volleyAt #180 with T = app$Longbow, U = app$Stag
    │   ├── params[0]: this #282 : app$Longbow
    │   ├── params[1]: at #283 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: hunt #179 with U = app$Stag
    │       ├── args[0]: this #282 : app$Longbow
    │       └── args[1]: at #283 : app$Stag
    ├── instances[71] > instance:
    │   ├── of: hunt #184 with U = app$Stag
    │   ├── params[0]: this #280 : app$Javelin
    │   ├── params[1]: target #281 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: spotted #176
    │       └── args[0]: target #281 : app$Stag
    ├── instances[72] > instance:
    │   ├── of: measured #190 with T = app$Ruler
    │   ├── params[0]: x #277 : app$Ruler
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[73] > instance:
    │   ├── of: fromZero #195 with T = app$Counted
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: app$Counted
    │       ├── ctor: Counted #194
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[74] > instance:
    │   ├── of: lodged #201 with T = app$Inn
    │   ├── params[0]: x #276 : app$Inn
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[75] > instance:
    │   ├── of: capOf #205 with T = app$Inn
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: Inn.cap #204
    │       └── args:
    ├── instances[76] > instance:
    │   ├── of: slashed #217 with T = app$Saber
    │   ├── params[0]: b #275 : app$Saber
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[77] > instance:
    │   ├── of: buffedUp #225 with T = app$Brooch
    │   ├── params[0]: x #274 : app$Brooch
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[78] > instance:
    │   ├── of: glazed #226 with T = app$Brooch
    │   ├── params[0]: x #273 : app$Brooch
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: burnish #232
    │   │   └── args[0]: x #273 : app$Brooch
    │   ├── body[1] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: rub #233
    │   │   ├── args[0]: x #273 : app$Brooch
    │   │   └── args[1] > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 2 : @concepts$Int
    │   ├── body[2] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: buffedUp #225 with T = app$Brooch
    │   │   └── args[0]: x #273 : app$Brooch
    │   └── body[3] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[79] > instance:
    │   ├── of: varnished #229 with T = app$Brooch
    │   ├── params[0]: x #272 : app$Brooch
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: burnish #232
    │   │   └── args[0]: x #272 : app$Brooch
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[80] > instance:
    │   ├── of: combed #238 with T = app$Plank
    │   ├── params[0]: x #271 : app$Plank
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: sand #242
    │   │   ├── args[0]: x #271 : app$Plank
    │   │   └── args[1] > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 80 : @concepts$Int
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[81] > instance:
    │   ├── of: grained #239 with T = app$Plank
    │   ├── params[0]: x #270 : app$Plank
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: combed #238 with T = app$Plank
    │       └── args[0]: x #270 : app$Plank
    └── instances[82] > instance:
        ├── of: drive #290 with S = app$Steps
        ├── params[0]: this #302 : app$Steps
        ├── params[1]: step #303 : [@primitives$Bool|this app$Steps] mut
        ├── body[0] > do > call:
        │   ├── type: @primitives$Unit
        │   ├── callee: @controlflow$work with S = app$Steps, R = @primitives$Bool
        │   ├── args[0]: this #302 : app$Steps
        │   ├── args[1]: step #303 : [@primitives$Bool|this app$Steps] mut
        │   └── args[2] > lambda:
        │       ├── type: [@primitives$Bool|@primitives$Bool]
        │       ├── params[0]: result #304 : @primitives$Bool
        │       └── body[0] > return: result #304 : @primitives$Bool
        └── body[1] > return > construct:
            ├── type: @primitives$Unit
            ├── ctor: @primitives$Unit
            └── args:
