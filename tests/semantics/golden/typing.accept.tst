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
    │   ├── decls[15] > type:
    │   │   ├── name: Fletched #24
    │   │   ├── kind: value
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[16] > verb:
    │   │   ├── signature: Fletched() #25
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Fletched
    │   │       └── fields[0] > field:
    │   │           ├── name: tip (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 3 : @concepts$Int
    │   ├── decls[17] > verb:
    │   │   ├── signature: @primitives$I64 sharpness(this app$Fletched) #26
    │   │   ├── params[0]: this #11 : app$Fletched
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target: this #11 : app$Fletched
    │   │       └── field: tip (slot 0)
    │   ├── decls[18] > constant:
    │   │   ├── name: Fletched.length #27
    │   │   ├── type: @primitives$I64
    │   │   └── value > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 28 : @concepts$Int
    │   ├── decls[19] > type:
    │   │   ├── name: Yeoman #28
    │   │   ├── kind: value
    │   │   └── struct[0]: shots : @primitives$I64
    │   ├── decls[20] > verb:
    │   │   ├── signature: Yeoman() #29
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Yeoman
    │   │       └── fields[0] > field:
    │   │           ├── name: shots (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 12 : @concepts$Int
    │   ├── decls[21] > alias:
    │   │   ├── name: Yeoman.Bolt #30
    │   │   └── target: app$Fletched
    │   ├── decls[22] > alias:
    │   │   ├── name: Yeoman.Count #31
    │   │   └── target: @primitives$I64
    │   ├── decls[23] > verb:
    │   │   ├── signature: app$Fletched nocked(this app$Yeoman) #32
    │   │   ├── params[0]: this #12 : app$Yeoman
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Fletched
    │   │       ├── ctor: Fletched #25
    │   │       └── args:
    │   ├── decls[24] > verb:
    │   │   ├── signature: @primitives$I64 volleyed(T) #33
    │   │   └── body: checked per instance
    │   ├── decls[25] > type:
    │   │   ├── name: Butt #34
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: bolt : T.Bolt
    │   │   └── struct[1]: count : @primitives$I64
    │   ├── decls[26] > verb:
    │   │   ├── signature: Butt(T) #35
    │   │   └── body: checked per instance
    │   ├── decls[27] > verb:
    │   │   ├── signature: @primitives$I64 quivered(app$Butt[T]) #36
    │   │   └── body: checked per instance
    │   ├── decls[28] > alias:
    │   │   ├── name: Lifted #37
    │   │   ├── params: T Type
    │   │   └── target: @primitives$I64
    │   ├── decls[29] > verb:
    │   │   ├── signature: @primitives$I64 quotaOf(T) #40
    │   │   └── body: checked per instance
    │   ├── decls[30] > verb:
    │   │   ├── signature: @primitives$Unit mustered() #41
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: t #13 : app$Butt[app$Yeoman]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Butt[app$Yeoman]
    │   │   │       ├── ctor: Butt #35 with T = app$Yeoman
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Yeoman
    │   │   │           ├── ctor: Yeoman #29
    │   │   │           └── args:
    │   │   ├── body[1] > let:
    │   │   │   ├── local: q #14 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: quivered #36 with T = app$Yeoman
    │   │   │       └── args[0]: t #13 : app$Butt[app$Yeoman]
    │   │   ├── body[2] > let:
    │   │   │   ├── local: f #15 : app$Fletched
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Fletched
    │   │   │       ├── ctor: Fletched #25
    │   │   │       └── args:
    │   │   ├── body[3] > let:
    │   │   │   ├── local: l #16 : @primitives$I64
    │   │   │   └── value: Fletched.length #27 : @primitives$I64
    │   │   ├── body[4] > let:
    │   │   │   ├── local: d #17 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: volleyed #33 with T = app$Yeoman
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Yeoman
    │   │   │           ├── ctor: Yeoman #29
    │   │   │           └── args:
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[31] > verb:
    │   │   ├── signature: @primitives$I64 hafted(T) #51
    │   │   └── body: checked per instance
    │   ├── decls[32] > verb:
    │   │   ├── signature: @primitives$I64 poled(T) #52
    │   │   └── body: checked per instance
    │   ├── decls[33] > verb:
    │   │   ├── signature: @primitives$I64 thrust(T) #53
    │   │   └── body: checked per instance
    │   ├── decls[34] > verb:
    │   │   ├── signature: @primitives$I64 summed(@primitives$I64) #54
    │   │   ├── params[0]: count #18 : @primitives$I64
    │   │   ├── body[0] > let:
    │   │   │   ├── local: tally #19 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 0 : @concepts$Int
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #361
    │   │   │   ├── args[0]: count #18 : @primitives$I64
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: pass #20 : @primitives$I64
    │   │   │       └── body[0] > assign:
    │   │   │           ├── target: tally #19 : @primitives$I64
    │   │   │           └── value > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: @operators$add
    │   │   │               ├── args[0]: tally #19 : @primitives$I64
    │   │   │               └── args[1]: pass #20 : @primitives$I64
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #361
    │   │   │   ├── args[0]: count #18 : @primitives$I64
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: pass #21 : @primitives$I64
    │   │   │       └── body[0] > assign:
    │   │   │           ├── target: tally #19 : @primitives$I64
    │   │   │           └── value > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: @operators$add
    │   │   │               ├── args[0]: tally #19 : @primitives$I64
    │   │   │               └── args[1]: pass #21 : @primitives$I64
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #361
    │   │   │   ├── args[0]: count #18 : @primitives$I64
    │   │   │   └── args[1] > block[0] > assign:
    │   │   │       ├── target: tally #19 : @primitives$I64
    │   │   │       └── value > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0]: tally #19 : @primitives$I64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   └── body[4] > return: tally #19 : @primitives$I64
    │   ├── decls[35] > type:
    │   │   ├── name: Lamp #55
    │   │   ├── kind: reference
    │   │   └── struct[0]: watts : @primitives$I64
    │   ├── decls[36] > verb:
    │   │   ├── signature: Lamp(@primitives$I64) #56
    │   │   ├── params[0]: watts #22 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Lamp
    │   │       └── fields[0] > field:
    │   │           ├── name: watts (slot 0)
    │   │           └── value: watts #22 : @primitives$I64
    │   ├── decls[37] > verb:
    │   │   ├── signature: @primitives$Unit each(&@primitives$ListRef[T], @concepts$Block[T]) #57
    │   │   └── body: checked per instance
    │   ├── decls[38] > verb:
    │   │   ├── signature: @primitives$Unit each(&@primitives$ListRef[^T], @concepts$Block[T]) #58
    │   │   └── body: checked per instance
    │   ├── decls[39] > verb:
    │   │   ├── signature: @primitives$Unit each(&@primitives$ListRef[&T], @concepts$Block[&T]) #59
    │   │   └── body: checked per instance
    │   ├── decls[40] > verb:
    │   │   ├── signature: @primitives$I64 lit() #60
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: lamps #23 : @primitives$ListRef[^app$Lamp]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Lamp]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Lamp
    │   │   │       └── args[0]: type ^app$Lamp : Type
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Lamp
    │   │   │   ├── args[0]: lamps #23 : @primitives$ListRef[^app$Lamp]
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: app$Lamp
    │   │   │       ├── ctor: Lamp #56
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 40 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: total #24 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 0 : @concepts$Int
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: each #58 with T = app$Lamp
    │   │   │   ├── args[0]: lamps #23 : @primitives$ListRef[^app$Lamp]
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: lamp #25 : app$Lamp
    │   │   │       └── body[0] > assign:
    │   │   │           ├── target: total #24 : @primitives$I64
    │   │   │           └── value > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: @operators$add
    │   │   │               ├── args[0]: total #24 : @primitives$I64
    │   │   │               └── args[1] > field:
    │   │   │                   ├── type: @primitives$I64
    │   │   │                   ├── target: lamp #25 : app$Lamp
    │   │   │                   └── field: watts (slot 0)
    │   │   ├── body[4] > let:
    │   │   │   ├── local: views #26 : @primitives$ListRef[&app$Lamp]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[&app$Lamp]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Lamp
    │   │   │       └── args[0]: type &app$Lamp : Type
    │   │   ├── body[5] > let:
    │   │   │   ├── local: desk #27 : app$Lamp
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Lamp
    │   │   │       ├── ctor: Lamp #56
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 60 : @concepts$Int
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Lamp
    │   │   │   ├── args[0]: views #26 : @primitives$ListRef[&app$Lamp]
    │   │   │   └── args[1]: desk #27 : app$Lamp
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: each #59 with T = app$Lamp
    │   │   │   ├── args[0]: views #26 : @primitives$ListRef[&app$Lamp]
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: view #28 : &app$Lamp
    │   │   │       └── body[0] > assign:
    │   │   │           ├── target: total #24 : @primitives$I64
    │   │   │           └── value > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: @operators$add
    │   │   │               ├── args[0]: total #24 : @primitives$I64
    │   │   │               └── args[1] > field:
    │   │   │                   ├── type: @primitives$I64
    │   │   │                   ├── target: view #28 : &app$Lamp
    │   │   │                   └── field: watts (slot 0)
    │   │   └── body[8] > return: total #24 : @primitives$I64
    │   ├── decls[41] > verb:
    │   │   ├── signature: &app$Lamp brightest(&@primitives$ListRef[&app$Lamp], &app$Lamp) #61
    │   │   ├── params[0]: views #29 : &@primitives$ListRef[&app$Lamp]
    │   │   ├── params[1]: fallback #30 : &app$Lamp
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: each #59 with T = app$Lamp
    │   │   │   ├── args[0]: views #29 : &@primitives$ListRef[&app$Lamp]
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: view #31 : &app$Lamp
    │   │   │       └── body[0] > return: view #31 : &app$Lamp
    │   │   └── body[1] > return: fallback #30 : &app$Lamp
    │   ├── decls[42] > verb:
    │   │   ├── signature: @primitives$I64 passedOn(@primitives$I64) #62
    │   │   ├── params[0]: n #32 : @primitives$I64
    │   │   └── body[0] > return: n #32 : @primitives$I64
    │   ├── decls[43] > verb:
    │   │   ├── signature: @primitives$I64 tallied() #63
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: total #33 : @primitives$I64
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
    │   │   │       ├── binder: step #34 : @primitives$I64
    │   │   │       └── body[0] > assign:
    │   │   │           ├── target: total #33 : @primitives$I64
    │   │   │           └── value > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: @operators$add
    │   │   │               ├── args[0]: total #33 : @primitives$I64
    │   │   │               └── args[1]: step #34 : @primitives$I64
    │   │   └── body[2] > return > comptime:
    │   │       ├── type: @primitives$I64
    │   │       └── call > call:
    │   │           ├── type: @primitives$I64
    │   │           ├── callee: passedOn #62
    │   │           └── args[0]: total #33 : @primitives$I64
    │   ├── decls[44] > verb:
    │   │   ├── signature: @primitives$F64 hefted(T) #64
    │   │   └── body: checked per instance
    │   ├── decls[45] > type:
    │   │   ├── name: Gauge #68
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[46] > verb:
    │   │   ├── signature: Gauge(@primitives$I64) #69
    │   │   ├── params[0]: level #35 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Gauge
    │   │       └── fields[0] > field:
    │   │           ├── name: level (slot 0)
    │   │           └── value: level #35 : @primitives$I64
    │   ├── decls[47] > type:
    │   │   ├── name: Crate #70
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[48] > verb:
    │   │   ├── signature: Crate(^T) #71
    │   │   └── body: checked per instance
    │   ├── decls[49] > type:
    │   │   ├── name: Slot #72
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[50] > verb:
    │   │   ├── signature: Slot(T) #73
    │   │   └── body: checked per instance
    │   ├── decls[51] > type:
    │   │   ├── name: Pointer #74
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[52] > verb:
    │   │   ├── signature: Pointer(&T) #75
    │   │   └── body: checked per instance
    │   ├── decls[53] > verb:
    │   │   ├── signature: ^app$Crate[T] packed(^T) #76
    │   │   └── body: checked per instance
    │   ├── decls[54] > verb:
    │   │   ├── signature: app$Slot[T] slotted(T) #77
    │   │   └── body: checked per instance
    │   ├── decls[55] > verb:
    │   │   ├── signature: @primitives$I64 touched(&T) #78
    │   │   └── body: checked per instance
    │   ├── decls[56] > verb:
    │   │   ├── signature: ^app$Crate[T] widened(T) #79
    │   │   └── body: checked per instance
    │   ├── decls[57] > verb:
    │   │   ├── signature: @primitives$I64 forwarded(&T) #80
    │   │   └── body: checked per instance
    │   ├── decls[58] > verb:
    │   │   ├── signature: @primitives$I64 anywhere(&T) #81
    │   │   └── body: checked per instance
    │   ├── decls[59] > verb:
    │   │   ├── signature: @primitives$I64 counted(T) #82
    │   │   └── body: checked per instance
    │   ├── decls[60] > verb:
    │   │   ├── signature: @primitives$I64 weighed(this S) #83
    │   │   └── body: checked per instance
    │   ├── decls[61] > verb:
    │   │   ├── signature: @primitives$Unit kinds() #84
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: gauge #36 : app$Gauge
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Gauge
    │   │   │       ├── ctor: Gauge #69
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: a #37 : ^app$Crate[app$Gauge]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Crate[app$Gauge]
    │   │   │       ├── callee: packed #76 with T = app$Gauge
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Gauge
    │   │   │           ├── ctor: Gauge #69
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: b #38 : ^app$Crate[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Crate[@primitives$I64]
    │   │   │       ├── callee: packed #76 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: c #39 : app$Slot[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Slot[@primitives$I64]
    │   │   │       ├── callee: slotted #77 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: d #40 : app$Pointer[app$Gauge]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pointer[app$Gauge]
    │   │   │       ├── ctor: Pointer #75 with T = app$Gauge
    │   │   │       └── args[0]: gauge #36 : app$Gauge
    │   │   ├── body[5] > let:
    │   │   │   ├── local: e #41 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: touched #78 with T = app$Gauge
    │   │   │       └── args[0]: gauge #36 : app$Gauge
    │   │   ├── body[6] > let:
    │   │   │   ├── local: f #42 : ^app$Crate[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Crate[@primitives$I64]
    │   │   │       ├── callee: widened #79 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[7] > let:
    │   │   │   ├── local: g #43 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: forwarded #80 with T = app$Gauge
    │   │   │       └── args[0]: gauge #36 : app$Gauge
    │   │   ├── body[8] > let:
    │   │   │   ├── local: h #44 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: anywhere #81 with T = app$Gauge
    │   │   │       └── args[0]: gauge #36 : app$Gauge
    │   │   ├── body[9] > let:
    │   │   │   ├── local: i #45 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: weighed #83 with S = app$Gauge
    │   │   │       └── args[0]: gauge #36 : app$Gauge
    │   │   ├── body[10] > let:
    │   │   │   ├── local: j #46 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: weighed #83 with S = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[11] > let:
    │   │   │   ├── local: k #49 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: refKeyed #105 with K = @concepts$Int, V = app$Gauge
    │   │   │       └── args[0] > map:
    │   │   │           ├── type: @concepts$Map[@concepts$Int, &app$Gauge]
    │   │   │           └── entries[0]:
    │   │   │               ├── key: 1 : @concepts$Int
    │   │   │               └── value: gauge #36 : app$Gauge
    │   │   └── body[12] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[62] > type:
    │   │   ├── name: Verdict #85
    │   │   ├── kind: value
    │   │   └── struct[0]: held : @primitives$Bool
    │   ├── decls[63] > verb:
    │   │   ├── signature: implicit Verdict(@primitives$Bool) #86
    │   │   ├── params[0]: held #50 : @primitives$Bool
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Verdict
    │   │       └── fields[0] > field:
    │   │           ├── name: held (slot 0)
    │   │           └── value: held #50 : @primitives$Bool
    │   ├── decls[64] > verb:
    │   │   ├── signature: implicit @primitives$Bool(app$Verdict) #87
    │   │   ├── params[0]: v #51 : app$Verdict
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$Bool
    │   │       ├── target: v #51 : app$Verdict
    │   │       └── field: held (slot 0)
    │   ├── decls[65] > type:
    │   │   ├── name: Coin #88
    │   │   ├── kind: value
    │   │   └── struct[0]: face : @primitives$I64
    │   ├── decls[66] > verb:
    │   │   ├── signature: Coin(@primitives$I64) #89
    │   │   ├── params[0]: face #52 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Coin
    │   │       └── fields[0] > field:
    │   │           ├── name: face (slot 0)
    │   │           └── value: face #52 : @primitives$I64
    │   ├── decls[67] > verb:
    │   │   ├── signature: app$Verdict ==(app$Coin, app$Coin) #90
    │   │   ├── params[0]: left #53 : app$Coin
    │   │   ├── params[1]: right #54 : app$Coin
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Verdict
    │   │       ├── ctor: Verdict #86
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$Bool
    │   │           ├── callee: @operators$equal
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$I64
    │   │           │   ├── target: left #53 : app$Coin
    │   │           │   └── field: face (slot 0)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$I64
    │   │               ├── target: right #54 : app$Coin
    │   │               └── field: face (slot 0)
    │   ├── decls[68] > type:
    │   │   ├── name: Dial #91
    │   │   ├── kind: value
    │   │   └── struct[0]: notch : @primitives$I64
    │   ├── decls[69] > verb:
    │   │   ├── signature: Dial(@primitives$I64) #92
    │   │   ├── params[0]: notch #55 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Dial
    │   │       └── fields[0] > field:
    │   │           ├── name: notch (slot 0)
    │   │           └── value: notch #55 : @primitives$I64
    │   ├── decls[70] > verb:
    │   │   ├── signature: @primitives$Bool ==(app$Dial, app$Dial) #93
    │   │   ├── params[0]: left #56 : app$Dial
    │   │   ├── params[1]: right #57 : app$Dial
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: @operators$equal
    │   │       ├── args[0] > field:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── target: left #56 : app$Dial
    │   │       │   └── field: notch (slot 0)
    │   │       └── args[1] > field:
    │   │           ├── type: @primitives$I64
    │   │           ├── target: right #57 : app$Dial
    │   │           └── field: notch (slot 0)
    │   ├── decls[71] > verb:
    │   │   ├── signature: @primitives$Bool <(app$Dial, app$Dial) #94
    │   │   ├── params[0]: left #58 : app$Dial
    │   │   ├── params[1]: right #59 : app$Dial
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: @operators$lessThan
    │   │       ├── args[0] > field:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── target: left #58 : app$Dial
    │   │       │   └── field: notch (slot 0)
    │   │       └── args[1] > field:
    │   │           ├── type: @primitives$I64
    │   │           ├── target: right #59 : app$Dial
    │   │           └── field: notch (slot 0)
    │   ├── decls[72] > verb:
    │   │   ├── signature: @primitives$Bool matched(T, T) #95
    │   │   └── body: checked per instance
    │   ├── decls[73] > verb:
    │   │   ├── signature: @primitives$Bool unmatched(T, T) #96
    │   │   └── body: checked per instance
    │   ├── decls[74] > verb:
    │   │   ├── signature: @primitives$Bool reversed(T, T) #97
    │   │   └── body: checked per instance
    │   ├── decls[75] > verb:
    │   │   ├── signature: @primitives$I64 spanned(T) #99
    │   │   └── body: checked per instance
    │   ├── decls[76] > verb:
    │   │   ├── signature: @primitives$I64 spannedAgain(T) #100
    │   │   └── body: checked per instance
    │   ├── decls[77] > verb:
    │   │   ├── signature: @primitives$I64 spannedBack(T) #101
    │   │   └── body: checked per instance
    │   ├── decls[78] > verb:
    │   │   ├── signature: @primitives$Bool equated(T, T) #102
    │   │   └── body: checked per instance
    │   ├── decls[79] > verb:
    │   │   ├── signature: @primitives$Bool equatedAgain(T, T) #103
    │   │   └── body: checked per instance
    │   ├── decls[80] > verb:
    │   │   ├── signature: @primitives$I64 keyed(@concepts$Map[K, V]) #104
    │   │   └── body: checked per instance
    │   ├── decls[81] > verb:
    │   │   ├── signature: @primitives$I64 refKeyed(@concepts$Map[K, &V]) #105
    │   │   └── body: checked per instance
    │   ├── decls[82] > verb:
    │   │   ├── signature: @primitives$Bool alike(T, T) #106
    │   │   └── body: checked per instance
    │   ├── decls[83] > verb:
    │   │   ├── signature: @primitives$Unit compared() #107
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: coins #60 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: alike #106 with T = app$Coin
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: app$Coin
    │   │   │       │   ├── ctor: Coin #89
    │   │   │       │   └── args[0] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: app$Coin
    │   │   │           ├── ctor: Coin #89
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: dials #61 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: matched #95 with T = app$Dial
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: app$Dial
    │   │   │       │   ├── ctor: Dial #92
    │   │   │       │   └── args[0] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: app$Dial
    │   │   │           ├── ctor: Dial #92
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: apart #62 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: unmatched #96 with T = app$Coin
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: app$Coin
    │   │   │       │   ├── ctor: Coin #89
    │   │   │       │   └── args[0] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: app$Coin
    │   │   │           ├── ctor: Coin #89
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: ones #63 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @concepts$equal
    │   │   │       ├── args[0]: 1 : @concepts$Int
    │   │   │       └── args[1]: 01 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: halves #64 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$not
    │   │   │       └── args[0] > call:
    │   │   │           ├── type: @primitives$Bool
    │   │   │           ├── callee: @concepts$equal
    │   │   │           ├── args[0]: 0.5 : @concepts$Float
    │   │   │           └── args[1]: 0.50 : @concepts$Float
    │   │   ├── body[5] > let:
    │   │   │   ├── local: texts #65 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @concepts$equal
    │   │   │       ├── args[0]: "a" : @concepts$String
    │   │   │       └── args[1]: "b" : @concepts$String
    │   │   ├── body[6] > let:
    │   │   │   ├── local: literals #66 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: matched #95 with T = @concepts$Int
    │   │   │       ├── args[0]: 1 : @concepts$Int
    │   │   │       └── args[1]: 2 : @concepts$Int
    │   │   ├── body[7] > let:
    │   │   │   ├── local: intrinsic #67 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: equated #102 with T = @concepts$Int
    │   │   │       ├── args[0]: 1 : @concepts$Int
    │   │   │       └── args[1]: 2 : @concepts$Int
    │   │   ├── body[8] > let:
    │   │   │   ├── local: declared #68 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: equatedAgain #103 with T = app$Coin
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: app$Coin
    │   │   │       │   ├── ctor: Coin #89
    │   │   │       │   └── args[0] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: app$Coin
    │   │   │           ├── ctor: Coin #89
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[9] > let:
    │   │   │   ├── local: spans #69 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: spannedBack #101 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[10] > let:
    │   │   │   ├── local: strings #70 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: unmatched #96 with T = @concepts$String
    │   │   │       ├── args[0]: "a" : @concepts$String
    │   │   │       └── args[1]: "b" : @concepts$String
    │   │   ├── body[11] > let:
    │   │   │   ├── local: flipped #71 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: reversed #97 with T = app$Coin
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: app$Coin
    │   │   │       │   ├── ctor: Coin #89
    │   │   │       │   └── args[0] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: app$Coin
    │   │   │           ├── ctor: Coin #89
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[12] > let:
    │   │   │   ├── local: raw #72 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @concepts$equal
    │   │   │       ├── args[0]: 1 : @concepts$Int
    │   │   │       └── args[1]: 2 : @concepts$Int
    │   │   ├── body[13] > let:
    │   │   │   ├── local: unraw #73 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$not
    │   │   │       └── args[0]: raw #72 : @primitives$Bool
    │   │   ├── body[14] > let:
    │   │   │   ├── local: negated #74 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$not
    │   │   │       └── args[0] > call:
    │   │   │           ├── type: @primitives$Bool
    │   │   │           ├── callee: @concepts$equal
    │   │   │           ├── args[0]: 1 : @concepts$Int
    │   │   │           └── args[1]: 2 : @concepts$Int
    │   │   ├── body[15] > let:
    │   │   │   ├── local: turned #75 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$not
    │   │   │       └── args[0] > op:
    │   │   │           ├── type: @primitives$Bool
    │   │   │           ├── op: ==
    │   │   │           ├── impl: == #93
    │   │   │           ├── left > construct:
    │   │   │           │   ├── type: app$Dial
    │   │   │           │   ├── ctor: Dial #92
    │   │   │           │   └── args[0] > construct:
    │   │   │           │       ├── type: @primitives$I64
    │   │   │           │       ├── ctor: @primitives$I64
    │   │   │           │       └── args[0]: 1 : @concepts$Int
    │   │   │           └── right > construct:
    │   │   │               ├── type: app$Dial
    │   │   │               ├── ctor: Dial #92
    │   │   │               └── args[0] > construct:
    │   │   │                   ├── type: @primitives$I64
    │   │   │                   ├── ctor: @primitives$I64
    │   │   │                   └── args[0]: 2 : @concepts$Int
    │   │   ├── body[16] > let:
    │   │   │   ├── local: below #76 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$not
    │   │   │       └── args[0] > op:
    │   │   │           ├── type: @primitives$Bool
    │   │   │           ├── op: < (swapped)
    │   │   │           ├── impl: < #94
    │   │   │           ├── left > construct:
    │   │   │           │   ├── type: app$Dial
    │   │   │           │   ├── ctor: Dial #92
    │   │   │           │   └── args[0] > construct:
    │   │   │           │       ├── type: @primitives$I64
    │   │   │           │       ├── ctor: @primitives$I64
    │   │   │           │       └── args[0]: 1 : @concepts$Int
    │   │   │           └── right > construct:
    │   │   │               ├── type: app$Dial
    │   │   │               ├── ctor: Dial #92
    │   │   │               └── args[0] > construct:
    │   │   │                   ├── type: @primitives$I64
    │   │   │                   ├── ctor: @primitives$I64
    │   │   │                   └── args[0]: 2 : @concepts$Int
    │   │   ├── body[17] > let:
    │   │   │   ├── local: above #77 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$not
    │   │   │       └── args[0] > op:
    │   │   │           ├── type: @primitives$Bool
    │   │   │           ├── op: <
    │   │   │           ├── impl: < #94
    │   │   │           ├── left > construct:
    │   │   │           │   ├── type: app$Dial
    │   │   │           │   ├── ctor: Dial #92
    │   │   │           │   └── args[0] > construct:
    │   │   │           │       ├── type: @primitives$I64
    │   │   │           │       ├── ctor: @primitives$I64
    │   │   │           │       └── args[0]: 1 : @concepts$Int
    │   │   │           └── right > construct:
    │   │   │               ├── type: app$Dial
    │   │   │               ├── ctor: Dial #92
    │   │   │               └── args[0] > construct:
    │   │   │                   ├── type: @primitives$I64
    │   │   │                   ├── ctor: @primitives$I64
    │   │   │                   └── args[0]: 2 : @concepts$Int
    │   │   └── body[18] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[84] > type:
    │   │   ├── name: Score #108
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: held : @primitives$Bool
    │   │   └── struct[1]: tag : T
    │   ├── decls[85] > verb:
    │   │   ├── signature: Score(@primitives$Bool, T) #109
    │   │   └── body: checked per instance
    │   ├── decls[86] > verb:
    │   │   ├── signature: implicit @primitives$Bool(app$Score[T]) #110
    │   │   └── body: checked per instance
    │   ├── decls[87] > type:
    │   │   ├── name: Tab #111
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[88] > verb:
    │   │   ├── signature: Tab(@primitives$I64) #112
    │   │   ├── params[0]: n #78 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Tab
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value: n #78 : @primitives$I64
    │   ├── decls[89] > verb:
    │   │   ├── signature: app$Score[@primitives$I64] ==(app$Tab, app$Tab) #113
    │   │   ├── params[0]: left #79 : app$Tab
    │   │   ├── params[1]: right #80 : app$Tab
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Score[@primitives$I64]
    │   │       ├── ctor: Score #109 with T = @primitives$I64
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$Bool
    │   │       │   ├── callee: @operators$equal
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$I64
    │   │       │   │   ├── target: left #79 : app$Tab
    │   │       │   │   └── field: n (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$I64
    │   │       │       ├── target: right #80 : app$Tab
    │   │       │       └── field: n (slot 0)
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 0 : @concepts$Int
    │   ├── decls[90] > type:
    │   │   ├── name: Bag #114
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: item : T
    │   ├── decls[91] > verb:
    │   │   ├── signature: Bag(T) #115
    │   │   └── body: checked per instance
    │   ├── decls[92] > verb:
    │   │   ├── signature: T ==(app$Bag[T], app$Bag[T]) #116
    │   │   └── body: checked per instance
    │   ├── decls[93] > type:
    │   │   ├── name: Till #119
    │   │   ├── kind: value
    │   │   └── struct[0]: coin : app$Coin
    │   ├── decls[94] > verb:
    │   │   ├── signature: Till(app$Coin) #120
    │   │   ├── params[0]: coin #81 : app$Coin
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Till
    │   │       └── fields[0] > field:
    │   │           ├── name: coin (slot 0)
    │   │           └── value: coin #81 : app$Coin
    │   ├── decls[95] > alias:
    │   │   ├── name: Till.Item #121
    │   │   └── target: app$Coin
    │   ├── decls[96] > verb:
    │   │   ├── signature: @primitives$Bool differ(T, T.Item, T.Item) #122
    │   │   └── body: checked per instance
    │   ├── decls[97] > type:
    │   │   ├── name: Pocket #123
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: slots : @primitives$Array[@primitives$I64, 2]
    │   │   └── struct[1]: probe : T
    │   ├── decls[98] > verb:
    │   │   ├── signature: Pocket(T) #124
    │   │   └── body: checked per instance
    │   ├── decls[99] > verb:
    │   │   ├── signature: @primitives$I64 pick(@primitives$Bool) #125
    │   │   ├── params[0]: moved #82 : @primitives$Bool
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 1 : @concepts$Int
    │   ├── decls[100] > subscript:
    │   │   ├── signature: (this app$Pocket[T])[T, T] #126
    │   │   └── body: checked per instance
    │   ├── decls[101] > verb:
    │   │   ├── signature: @primitives$Unit scored() #127
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: tabs #83 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: matched #95 with T = app$Tab
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: app$Tab
    │   │   │       │   ├── ctor: Tab #112
    │   │   │       │   └── args[0] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: app$Tab
    │   │   │           ├── ctor: Tab #112
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: bags #84 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: unmatched #96 with T = app$Bag[app$Verdict]
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: app$Bag[app$Verdict]
    │   │   │       │   ├── ctor: Bag #115 with T = app$Verdict
    │   │   │       │   └── args[0] > construct:
    │   │   │       │       ├── type: app$Verdict
    │   │   │       │       ├── ctor: Verdict #86
    │   │   │       │       └── args[0]: true : @primitives$Bool
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: app$Bag[app$Verdict]
    │   │   │           ├── ctor: Bag #115 with T = app$Verdict
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: app$Verdict
    │   │   │               ├── ctor: Verdict #86
    │   │   │               └── args[0]: false : @primitives$Bool
    │   │   ├── body[2] > let:
    │   │   │   ├── local: tills #85 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: differ #122 with T = app$Till
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: app$Till
    │   │   │       │   ├── ctor: Till #120
    │   │   │       │   └── args[0] > construct:
    │   │   │       │       ├── type: app$Coin
    │   │   │       │       ├── ctor: Coin #89
    │   │   │       │       └── args[0] > construct:
    │   │   │       │           ├── type: @primitives$I64
    │   │   │       │           ├── ctor: @primitives$I64
    │   │   │       │           └── args[0]: 1 : @concepts$Int
    │   │   │       ├── args[1] > construct:
    │   │   │       │   ├── type: app$Coin
    │   │   │       │   ├── ctor: Coin #89
    │   │   │       │   └── args[0] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── args[2] > construct:
    │   │   │           ├── type: app$Coin
    │   │   │           ├── ctor: Coin #89
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: pocket #86 : app$Pocket[app$Coin]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pocket[app$Coin]
    │   │   │       ├── ctor: Pocket #124 with T = app$Coin
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Coin
    │   │   │           ├── ctor: Coin #89
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: picked #93 : @primitives$I64
    │   │   │   └── value > subscript:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── impl: [] #126 with T = app$Coin
    │   │   │       ├── target: pocket #86 : app$Pocket[app$Coin]
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: app$Coin
    │   │   │       │   ├── ctor: Coin #89
    │   │   │       │   └── args[0] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: app$Coin
    │   │   │           ├── ctor: Coin #89
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[102] > type:
    │   │   ├── name: Vector #128
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: size : @primitives$I64
    │   ├── decls[103] > verb:
    │   │   ├── signature: Vector(T Type) #129
    │   │   └── body: checked per instance
    │   ├── decls[104] > verb:
    │   │   ├── signature: @primitives$Unit vectors() #130
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: built #94 : app$Vector[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Vector[@primitives$I64]
    │   │   │       ├── ctor: Vector #129 with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[105] > alias:
    │   │   ├── name: Int #131
    │   │   └── target: @primitives$I64
    │   ├── decls[106] > alias:
    │   │   ├── name: Float #132
    │   │   └── target: @primitives$F64
    │   ├── decls[107] > alias:
    │   │   ├── name: Bool #133
    │   │   └── target: @primitives$Bool
    │   ├── decls[108] > alias:
    │   │   ├── name: Unit #134
    │   │   └── target: @primitives$Unit
    │   ├── decls[109] > alias:
    │   │   ├── name: String #135
    │   │   └── target: @primitives$String
    │   ├── decls[110] > alias:
    │   │   ├── name: Array #136
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[111] > verb:
    │   │   ├── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #139
    │   │   ├── params[0]: condition #95 : @primitives$Bool
    │   │   ├── params[1]: body #96 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: condition #95 : @primitives$Bool
    │   │   │   └── args[1]: body #96 : @concepts$Block[@primitives$Unit]
    │   │   └── body[1] > return: condition #95 : @primitives$Bool
    │   ├── decls[112] > verb:
    │   │   ├── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #140
    │   │   ├── params[0]: this #97 : @primitives$Bool
    │   │   ├── params[1]: condition #98 : @primitives$Bool
    │   │   ├── params[2]: body #99 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$conjoin
    │   │   │   │   ├── args[0] > call:
    │   │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   │   ├── callee: @operators$not
    │   │   │   │   │   └── args[0]: this #97 : @primitives$Bool
    │   │   │   │   └── args[1]: condition #98 : @primitives$Bool
    │   │   │   └── args[1]: body #99 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[1] > assign:
    │   │   │   ├── target: this #97 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$disjoin
    │   │   │       ├── args[0]: this #97 : @primitives$Bool
    │   │   │       └── args[1]: condition #98 : @primitives$Bool
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[113] > verb:
    │   │   ├── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #141
    │   │   ├── params[0]: this #100 : @primitives$Bool
    │   │   ├── params[1]: body #101 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$not
    │   │   │   │   └── args[0]: this #100 : @primitives$Bool
    │   │   │   └── args[1]: body #101 : @concepts$Block[@primitives$Unit]
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[114] > verb:
    │   │   ├── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #142
    │   │   ├── params[0]: this #102 : @primitives$I64
    │   │   ├── params[1]: end #103 : @primitives$I64
    │   │   ├── params[2]: body #104 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── callee: @operators$add
    │   │   │   │   ├── args[0] > call:
    │   │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   │   ├── callee: @operators$add
    │   │   │   │   │   ├── args[0]: end #103 : @primitives$I64
    │   │   │   │   │   └── args[1] > call:
    │   │   │   │   │       ├── type: @primitives$I64
    │   │   │   │   │       ├── callee: @operators$negate
    │   │   │   │   │       └── args[0]: this #102 : @primitives$I64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 1 : @concepts$Int
    │   │   │   ├── args[1] > block[0] > do > call:
    │   │   │   │   ├── type: @primitives$Unit
    │   │   │   │   ├── callee: @controlflow$branch
    │   │   │   │   ├── args[0]: true : @primitives$Bool
    │   │   │   │   └── args[1]: body #104 : @concepts$Block[@primitives$Unit]
    │   │   │   └── args[1] > block[1] > assign:
    │   │   │       ├── target: this #102 : @primitives$I64
    │   │   │       └── value > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0]: this #102 : @primitives$I64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[115] > type:
    │   │   ├── name: Out #143
    │   │   ├── kind: reference
    │   │   └── struct[0]: console : &@capabilities$Console
    │   ├── decls[116] > verb:
    │   │   ├── signature: Out(&@capabilities$Console) #144
    │   │   ├── params[0]: console #105 : &@capabilities$Console
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Out
    │   │       └── fields[0] > field:
    │   │           ├── name: console (slot 0)
    │   │           └── value: console #105 : &@capabilities$Console
    │   ├── decls[117] > verb:
    │   │   ├── signature: @primitives$Unit say(this app$Out, @primitives$String) mut #145
    │   │   ├── params[0]: this #106 : app$Out
    │   │   ├── params[1]: text #107 : @primitives$String
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @capabilities$print
    │   │   │   ├── args[0] > field:
    │   │   │   │   ├── type: &@capabilities$Console
    │   │   │   │   ├── target: this #106 : app$Out
    │   │   │   │   └── field: console (slot 0)
    │   │   │   └── args[1]: text #107 : @primitives$String
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[118] > verb:
    │   │   ├── signature: T pick(T, T, @primitives$Bool) #146
    │   │   └── body: checked per instance
    │   ├── decls[119] > type:
    │   │   ├── name: Pair #147
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[120] > verb:
    │   │   ├── signature: Pair(T, T) #148
    │   │   └── body: checked per instance
    │   ├── decls[121] > verb:
    │   │   ├── signature: T leftHalf(app$Pair[T]) #149
    │   │   └── body: checked per instance
    │   ├── decls[122] > verb:
    │   │   ├── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #150
    │   │   └── body: checked per instance
    │   ├── decls[123] > verb:
    │   │   ├── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #151
    │   │   └── body: checked per instance
    │   ├── decls[124] > verb:
    │   │   ├── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #152
    │   │   └── body: checked per instance
    │   ├── decls[125] > verb:
    │   │   ├── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #153
    │   │   └── body: checked per instance
    │   ├── decls[126] > verb:
    │   │   ├── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #154
    │   │   └── body: checked per instance
    │   ├── decls[127] > verb:
    │   │   ├── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #155
    │   │   ├── params[0]: x #108 : @concepts$Int
    │   │   ├── params[1]: y #109 : @concepts$Int
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$I64]
    │   │       ├── ctor: Pair #148 with T = @primitives$I64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── ctor: @primitives$I64
    │   │       │   └── args[0]: x #108 : @concepts$Int
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: y #109 : @concepts$Int
    │   ├── decls[128] > verb:
    │   │   ├── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #156
    │   │   ├── params[0]: x #110 : @concepts$Float
    │   │   ├── params[1]: y #111 : @concepts$Float
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$F64]
    │   │       ├── ctor: Pair #148 with T = @primitives$F64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── ctor: @primitives$F64
    │   │       │   └── args[0]: x #110 : @concepts$Float
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: y #111 : @concepts$Float
    │   ├── decls[129] > verb:
    │   │   ├── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #157
    │   │   ├── params[0]: numerator #112 : @primitives$F64
    │   │   ├── params[1]: denominator #113 : @primitives$F64
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Bool
    │   │   │   ├── callee: if #139
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$equal
    │   │   │   │   ├── args[0]: denominator #113 : @primitives$F64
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
    │   │   │   ├── callee: if #139
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$lessThan
    │   │   │   │   ├── args[0]: denominator #113 : @primitives$F64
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
    │   │       ├── args[0]: numerator #112 : @primitives$F64
    │   │       └── args[1]: denominator #113 : @primitives$F64
    │   ├── decls[130] > type:
    │   │   ├── name: Crew #158
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[131] > verb:
    │   │   ├── signature: Crew(^shapes$Shape, &shapes$Shape) #159
    │   │   ├── params[0]: lead #114 : ^shapes$Shape
    │   │   ├── params[1]: backup #115 : &shapes$Shape
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Crew
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: lead (slot 0)
    │   │       │   └── value: lead #114 : shapes$Shape
    │   │       └── fields[1] > field:
    │   │           ├── name: backup (slot 1)
    │   │           └── value: backup #115 : &shapes$Shape
    │   ├── decls[132] > verb:
    │   │   ├── signature: ^shapes$Shape grown(^shapes$Shape) #160
    │   │   ├── params[0]: shape #116 : ^shapes$Shape
    │   │   ├── body[0] > let:
    │   │   │   ├── local: kept #117 : ^shapes$Shape
    │   │   │   └── value: shape #116 : shapes$Shape
    │   │   └── body[1] > return: kept #117 : shapes$Shape
    │   ├── decls[133] > verb:
    │   │   ├── signature: &shapes$Shape leadOf(&app$Crew) #161
    │   │   ├── params[0]: crew #118 : &app$Crew
    │   │   └── body[0] > return > field:
    │   │       ├── type: shapes$Shape
    │   │       ├── target: crew #118 : &app$Crew
    │   │       └── field: lead (slot 0)
    │   ├── decls[134] > type:
    │   │   ├── name: Holder #162
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[135] > verb:
    │   │   ├── signature: Holder(T) #163
    │   │   └── body: checked per instance
    │   ├── decls[136] > verb:
    │   │   ├── signature: ^T relayed(^T) #164
    │   │   └── body: checked per instance
    │   ├── decls[137] > verb:
    │   │   ├── signature: ^T zeroed(T) #165
    │   │   └── body: checked per instance
    │   ├── decls[138] > verb:
    │   │   ├── signature: @primitives$String describe(shapes$Corner) #166
    │   │   ├── params[0]: corner #119 : shapes$Corner
    │   │   └── body[0] > return > match:
    │   │       ├── type: @primitives$String
    │   │       ├── scrutinees[0]: corner #119 : shapes$Corner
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
    │   ├── decls[139] > verb:
    │   │   ├── signature: @primitives$Unit?@primitives$String main() #167
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: out #120 : app$Out
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Out
    │   │   │       ├── ctor: Out #144
    │   │   │       └── args[0]: @instance$console : @capabilities$Console
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #145
    │   │   │   ├── args[0]: out #120 : app$Out
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "hello" : @concepts$String
    │   │   ├── body[2] > let:
    │   │   │   ├── local: origin #121 : shapes$Vec2
    │   │   │   └── value > construct:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2.zero #410
    │   │   │       └── args:
    │   │   ├── body[3] > let:
    │   │   │   ├── local: moved #122 : shapes$Vec2
    │   │   │   └── value > op:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── op: +
    │   │   │       ├── impl: + #414
    │   │   │       ├── left: origin #121 : shapes$Vec2
    │   │   │       └── right: 3.0 : @concepts$Float
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: scale #416
    │   │   │   ├── args[0]: moved #122 : shapes$Vec2
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── ctor: @primitives$F64
    │   │   │       └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[5] > let:
    │   │   │   ├── local: flat #123 : shapes$Vec2
    │   │   │   └── value > construct_fields:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2 #411
    │   │   │       └── fields[0] > field:
    │   │   │           ├── name: x (slot 0)
    │   │   │           └── value > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 1.0 : @concepts$Float
    │   │   ├── body[6] > let:
    │   │   │   ├── local: size #124 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: length #415
    │   │   │       └── args[0]: moved #122 : shapes$Vec2
    │   │   ├── body[7] > let:
    │   │   │   ├── local: shape #125 : shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[8] > let:
    │   │   │   ├── local: covered #126 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: area #426
    │   │   │       └── args[0]: shape #125 : shapes$Shape
    │   │   ├── body[9] > let:
    │   │   │   ├── local: radius #127 : @primitives$F64
    │   │   │   └── value > case_read:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── target: shape #125 : shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── handler:
    │   │   │           ├── binder: none
    │   │   │           └── body[0] > resolve > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.0 : @concepts$Float
    │   │   ├── body[10] > let:
    │   │   │   ├── local: half #129 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: safeDivide #157
    │   │   │       ├── args[0]: covered #126 : @primitives$F64
    │   │   │       ├── args[1] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 2.0 : @concepts$Float
    │   │   │       └── handler:
    │   │   │           ├── binder: reason #128 : @primitives$String
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: say #145
    │   │   │           │   ├── args[0]: out #120 : app$Out
    │   │   │           │   └── args[1]: reason #128 : @primitives$String
    │   │   │           └── body[1] > resolve > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.0 : @concepts$Float
    │   │   ├── body[11] > let:
    │   │   │   ├── local: picked #130 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: pick #146 with T = @primitives$I64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 1 : @concepts$Int
    │   │   │       ├── args[1] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 2 : @concepts$Int
    │   │   │       └── args[2]: true : @primitives$Bool
    │   │   ├── body[12] > let:
    │   │   │   ├── local: chance #131 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: pick #146 with T = @primitives$F64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 0.5 : @concepts$Float
    │   │   │       ├── args[1] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 1.5 : @concepts$Float
    │   │   │       └── args[2]: false : @primitives$Bool
    │   │   ├── body[13] > let:
    │   │   │   ├── local: pair #132 : app$Pair[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── ctor: Pair #148 with T = @primitives$I64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 3 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[14] > let:
    │   │   │   ├── local: total #133 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: leftHalf #149 with T = @primitives$I64
    │   │   │       └── args[0]: pair #132 : app$Pair[@primitives$I64]
    │   │   ├── body[15] > let:
    │   │   │   ├── local: floats #134 : app$Pair[@primitives$F64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── ctor: Pair #148 with T = @primitives$F64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 1.0 : @concepts$Float
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[16] > let:
    │   │   │   ├── local: both #135 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: leftHalf #149 with T = @primitives$F64
    │   │   │       └── args[0]: floats #134 : app$Pair[@primitives$F64]
    │   │   ├── body[17] > let:
    │   │   │   ├── local: grainZeros #136 : app$Pair[app$Grain]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[app$Grain]
    │   │   │       ├── ctor: Pair.zeros #180 with T = app$Grain
    │   │   │       └── args[0]: type app$Grain : Type
    │   │   ├── body[18] > let:
    │   │   │   ├── local: spare #137 : ^shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 1.0 : @concepts$Float
    │   │   ├── body[19] > assign:
    │   │   │   ├── target: spare #137 : shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── callee: grown #160
    │   │   │       └── args[0]: spare #137 : shapes$Shape
    │   │   ├── body[20] > let:
    │   │   │   ├── local: crew #138 : app$Crew
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Crew
    │   │   │       ├── ctor: Crew #159
    │   │   │       ├── args[0]: spare #137 : shapes$Shape
    │   │   │       └── args[1]: shape #125 : shapes$Shape
    │   │   ├── body[21] > let:
    │   │   │   ├── local: lead #139 : &shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: &shapes$Shape
    │   │   │       ├── callee: leadOf #161
    │   │   │       └── args[0]: crew #138 : app$Crew
    │   │   ├── body[22] > let:
    │   │   │   ├── local: shapes #140 : @primitives$ArrayRef[shapes$Shape, 2]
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
    │   │   │   ├── local: second #141 : &shapes$Shape
    │   │   │   └── value > subscript:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── impl: @primitives$[] with T = shapes$Shape, n = 2
    │   │   │       ├── target: shapes #140 : @primitives$ArrayRef[shapes$Shape, 2]
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[24] > let:
    │   │   │   ├── local: tiles #144 : @primitives$ArrayRef[@primitives$I64, 4]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[@primitives$I64, 4]
    │   │   │       ├── ctor: @primitives$ArrayRef.fill with T = @primitives$I64, n = 4, I = @primitives$I64
    │   │   │       ├── args[0]: 4 : @concepts$Int
    │   │   │       ├── args[1] > lambda:
    │   │   │       │   ├── type: [@primitives$I64|@primitives$I64]
    │   │   │       │   ├── params[0]: n #142 : @primitives$I64
    │   │   │       │   └── body[0] > return > call:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── callee: @operators$multiply
    │   │   │       │       ├── args[0]: n #142 : @primitives$I64
    │   │   │       │       └── args[1]: n #142 : @primitives$I64
    │   │   │       └── args[2] > lambda:
    │   │   │           ├── type: [@primitives$I64|@primitives$I64]
    │   │   │           ├── params[0]: position #143 : @primitives$I64
    │   │   │           └── body[0] > return: position #143 : @primitives$I64
    │   │   ├── body[25] > let:
    │   │   │   ├── local: corners #145 : @primitives$ArrayRef[@primitives$I64, 2]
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
    │   │   │   ├── local: leads #146 : @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.refs with T = shapes$Shape, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[&shapes$Shape, 2]
    │   │   │           ├── items[0]: lead #139 : &shapes$Shape
    │   │   │           └── items[1]: second #141 : &shapes$Shape
    │   │   ├── body[27] > let:
    │   │   │   ├── local: pointed #147 : @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.refs with T = shapes$Shape, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[&shapes$Shape, 2]
    │   │   │           ├── items[0]: shape #125 : shapes$Shape
    │   │   │           └── items[1]: lead #139 : &shapes$Shape
    │   │   ├── body[28] > let:
    │   │   │   ├── local: numbers #148 : @primitives$Array[@primitives$I64, 3]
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
    │   │   │   ├── local: first #149 : @primitives$I64
    │   │   │   └── value > subscript:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── impl: @primitives$[] with T = @primitives$I64, n = 3
    │   │   │       ├── target: numbers #148 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[30] > let:
    │   │   │   ├── local: length #150 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: elementCount #150 with T = @primitives$I64, n = 3
    │   │   │       └── args[0]: numbers #148 : @primitives$Array[@primitives$I64, 3]
    │   │   ├── body[31] > let:
    │   │   │   ├── local: sized #151 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: measured #151 with n = 3
    │   │   │       ├── args[0]: numbers #148 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[32] > let:
    │   │   │   ├── local: like #152 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sizedLike #154 with n = 3
    │   │   │       ├── args[0]: numbers #148 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[33] > let:
    │   │   │   ├── local: passed #153 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: forwarded #153 with count = 3
    │   │   │       ├── args[0]: numbers #148 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[34] > let:
    │   │   │   ├── local: ints #154 : app$Pair[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── callee: pairOf #155
    │   │   │       ├── args[0]: 2 : @concepts$Int
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[35] > let:
    │   │   │   ├── local: decimals #155 : app$Pair[@primitives$F64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── callee: pairOf #156
    │   │   │       ├── args[0]: 2.5 : @concepts$Float
    │   │   │       └── args[1]: 3.5 : @concepts$Float
    │   │   ├── body[36] > let:
    │   │   │   ├── local: label #156 : @primitives$String
    │   │   │   └── value > map_read:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── target: .topLeft : shapes$Corner
    │   │   │       └── map: label #420
    │   │   ├── body[37] > let:
    │   │   │   ├── local: named #157 : @primitives$String
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String #428
    │   │   │       └── args[0]: moved #122 : shapes$Vec2
    │   │   ├── body[38] > let:
    │   │   │   ├── local: stopped #158 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: if #139
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$Bool
    │   │   │       │   ├── callee: @operators$not
    │   │   │       │   └── args[0]: true : @primitives$Bool
    │   │   │       └── args[1] > block[0] > abort: named #157 : @primitives$String
    │   │   ├── body[39] > let:
    │   │   │   ├── local: side #159 : @primitives$String
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── callee: describe #166
    │   │   │       └── args[0]: .bottomRight : shapes$Corner
    │   │   ├── body[40] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #145
    │   │   │   ├── args[0]: out #120 : app$Out
    │   │   │   └── args[1]: side #159 : @primitives$String
    │   │   ├── body[41] > let:
    │   │   │   ├── local: i #160 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 1 : @concepts$Int
    │   │   ├── body[42] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: to #142
    │   │   │   ├── args[0]: i #160 : @primitives$I64
    │   │   │   ├── args[1] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 3 : @concepts$Int
    │   │   │   └── args[2] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #145
    │   │   │       ├── args[0]: out #120 : app$Out
    │   │   │       └── args[1] > call:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── callee: describe #166
    │   │   │           └── args[0]: .topLeft : shapes$Corner
    │   │   ├── body[43] > let:
    │   │   │   ├── local: double #162 : [@primitives$F64|@primitives$F64]
    │   │   │   └── value > lambda:
    │   │   │       ├── type: [@primitives$F64|@primitives$F64]
    │   │   │       ├── params[0]: value #161 : @primitives$F64
    │   │   │       └── body[0] > return > call:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── callee: @operators$multiply
    │   │   │           ├── args[0]: value #161 : @primitives$F64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[44] > let:
    │   │   │   ├── local: doubled #163 : @primitives$F64
    │   │   │   └── value > call_value:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: double #162 : [@primitives$F64|@primitives$F64]
    │   │   │       └── args[0]: half #129 : @primitives$F64
    │   │   ├── body[45] > let:
    │   │   │   ├── local: chain #164 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: if #139
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$Bool
    │   │   │       │   ├── callee: @operators$lessThan
    │   │   │       │   ├── args[0]: total #133 : @primitives$I64
    │   │   │       │   └── args[1] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 5 : @concepts$Int
    │   │   │       └── args[1] > block[0] > do > call:
    │   │   │           ├── type: @primitives$Unit
    │   │   │           ├── callee: say #145
    │   │   │           ├── args[0]: out #120 : app$Out
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$String
    │   │   │               ├── ctor: @primitives$String
    │   │   │               └── args[0]: "small" : @concepts$String
    │   │   ├── body[46] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: elif #140
    │   │   │   ├── args[0]: chain #164 : @primitives$Bool
    │   │   │   ├── args[1] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$equal
    │   │   │   │   ├── args[0]: total #133 : @primitives$I64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 7 : @concepts$Int
    │   │   │   └── args[2] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #145
    │   │   │       ├── args[0]: out #120 : app$Out
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── ctor: @primitives$String
    │   │   │           └── args[0]: "seven" : @concepts$String
    │   │   ├── body[47] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: else #141
    │   │   │   ├── args[0]: chain #164 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #145
    │   │   │       ├── args[0]: out #120 : app$Out
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── ctor: @primitives$String
    │   │   │           └── args[0]: "large" : @concepts$String
    │   │   ├── body[48] > let:
    │   │   │   ├── local: drawn #165 : ^shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 5.0 : @concepts$Float
    │   │   ├── body[49] > let:
    │   │   │   ├── local: team #166 : ^app$Crew
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Crew
    │   │   │       ├── ctor: Crew #159
    │   │   │       ├── args[0]: drawn #165 : shapes$Shape
    │   │   │       └── args[1]: shape #125 : shapes$Shape
    │   │   ├── body[50] > let:
    │   │   │   ├── local: kept #167 : app$Crew
    │   │   │   └── value: team #166 : app$Crew
    │   │   ├── body[51] > let:
    │   │   │   ├── local: boxed #168 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #163 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[52] > let:
    │   │   │   ├── local: spelled #169 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #163 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[53] > let:
    │   │   │   ├── local: shelf #170 : app$Holder[@primitives$I64]
    │   │   │   └── value: boxed #168 : app$Holder[@primitives$I64]
    │   │   ├── body[54] > let:
    │   │   │   ├── local: relayedInt #171 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: relayed #164 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[55] > let:
    │   │   │   ├── local: relayedShape #172 : shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── callee: relayed #164 with T = shapes$Shape
    │   │   │       └── args[0] > case:
    │   │   │           ├── type: shapes$Shape
    │   │   │           ├── case: circle
    │   │   │           └── payload > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 6.0 : @concepts$Float
    │   │   ├── body[56] > let:
    │   │   │   ├── local: nothing #173 : app$Grain
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Grain
    │   │   │       ├── callee: zeroed #165 with T = app$Grain
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Grain
    │   │   │           ├── ctor: Grain #179
    │   │   │           └── args[0]: 7 : @concepts$Int
    │   │   ├── body[57] > let:
    │   │   │   ├── local: who #174 : @primitives$String
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "world" : @concepts$String
    │   │   ├── body[58] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #145
    │   │   │   ├── args[0]: out #120 : app$Out
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String.escaped
    │   │   │       └── args[0] > text:
    │   │   │           ├── type: @concepts$String
    │   │   │           ├── pieces[0]: "hello "
    │   │   │           ├── pieces[1]: who #174 : @primitives$String
    │   │   │           └── pieces[2]: "\\n"
    │   │   └── body[59] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[140] > verb:
    │   │   ├── signature: T twice(T) #170
    │   │   └── body: checked per instance
    │   ├── decls[141] > verb:
    │   │   ├── signature: @primitives$I64 lowByte(@primitives$I64) #171
    │   │   ├── params[0]: value #175 : @primitives$I64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: @math$bitAnd
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── callee: @math$shiftRightLogical
    │   │       │   ├── args[0]: value #175 : @primitives$I64
    │   │       │   └── args[1] > construct:
    │   │       │       ├── type: @primitives$I64
    │   │       │       ├── ctor: @primitives$I64
    │   │       │       └── args[0]: 8 : @concepts$Int
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 255 : @concepts$Int
    │   ├── decls[142] > verb:
    │   │   ├── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #172
    │   │   ├── params[0]: a #176 : @primitives$F64
    │   │   ├── params[1]: b #177 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @math$sqrt
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @math$fma
    │   │           ├── args[0]: a #176 : @primitives$F64
    │   │           ├── args[1]: a #176 : @primitives$F64
    │   │           └── args[2] > call:
    │   │               ├── type: @primitives$F64
    │   │               ├── callee: @operators$multiply
    │   │               ├── args[0]: b #177 : @primitives$F64
    │   │               └── args[1]: b #177 : @primitives$F64
    │   ├── decls[143] > verb:
    │   │   ├── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #173
    │   │   ├── params[0]: y #178 : @primitives$F64
    │   │   ├── params[1]: x #179 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @math$atan2
    │   │       ├── args[0]: y #178 : @primitives$F64
    │   │       └── args[1]: x #179 : @primitives$F64
    │   ├── decls[144] > type:
    │   │   ├── name: Grain #178
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[145] > verb:
    │   │   ├── signature: Grain(@concepts$Int) #179
    │   │   ├── params[0]: value #180 : @concepts$Int
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Grain
    │   │       └── fields[0] > field:
    │   │           ├── name: count (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: value #180 : @concepts$Int
    │   ├── decls[146] > verb:
    │   │   ├── signature: Pair.zeros(T Zeroable) #180
    │   │   └── body: checked per instance
    │   ├── decls[147] > type:
    │   │   ├── name: Duo #181
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[148] > type:
    │   │   ├── name: Rack #182
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[149] > type:
    │   │   ├── name: Tally #183
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[150] > verb:
    │   │   ├── signature: Rack(T Type) #184
    │   │   └── body: checked per instance
    │   ├── decls[151] > verb:
    │   │   ├── signature: Tally(T Either, n @concepts$Int) #185
    │   │   └── body: checked per instance
    │   ├── decls[152] > verb:
    │   │   ├── signature: Tally(&T #Type, n @concepts$Int) #186
    │   │   └── body: checked per instance
    │   ├── decls[153] > type:
    │   │   ├── name: Grid #187
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[154] > verb:
    │   │   ├── signature: Grid(T Type, n @concepts$Int) #188
    │   │   └── body: checked per instance
    │   ├── decls[155] > verb:
    │   │   ├── signature: @primitives$Unit racks() #189
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: ints #181 : app$Rack[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Rack[@primitives$I64]
    │   │   │       ├── ctor: Rack #184 with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: duos #182 : @primitives$ListRef[^app$Duo[@primitives$F64]]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Duo[@primitives$F64]]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$F64]
    │   │   │       └── args[0]: type ^app$Duo[@primitives$F64] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: pointed #183 : app$Tally[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[&shapes$Shape, 2]
    │   │   │       ├── ctor: Tally #186 with T = shapes$Shape, n = 2
    │   │   │       ├── args[0]: type &shapes$Shape : Type
    │   │   │       └── args[1]: 2 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: paired #184 : app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │       ├── ctor: Tally #185 with T = app$Duo[&shapes$Shape], n = 3
    │   │   │       ├── args[0]: type app$Duo[&shapes$Shape] : Type
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: grid #185 : app$Grid[@primitives$I64, 4]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grid[@primitives$I64, 4]
    │   │   │       ├── ctor: Grid #188 with T = @primitives$I64, n = 4
    │   │   │       ├── args[0]: type @primitives$I64 : Type
    │   │   │       └── args[1]: 4 : @concepts$Int
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #186 : app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │       ├── ctor: Tally #185 with T = [@primitives$I64|@primitives$F64], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: failing #187 : app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │       ├── ctor: Tally #185 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[156] > verb:
    │   │   ├── signature: ^@primitives$ListRef[T] emptyOf(T Type) #190
    │   │   └── body: checked per instance
    │   ├── decls[157] > verb:
    │   │   ├── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #191
    │   │   └── body: checked per instance
    │   ├── decls[158] > verb:
    │   │   ├── signature: T zeroOf(T Zeroable) #192
    │   │   └── body: checked per instance
    │   ├── decls[159] > verb:
    │   │   ├── signature: @primitives$I64 sized(this @primitives$I64, T Either) #193
    │   │   └── body: checked per instance
    │   ├── decls[160] > verb:
    │   │   ├── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #194
    │   │   └── body: checked per instance
    │   ├── decls[161] > verb:
    │   │   ├── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #195
    │   │   └── body: checked per instance
    │   ├── decls[162] > verb:
    │   │   ├── signature: T unusedZero(T Zeroable) #196
    │   │   └── body: checked per instance
    │   ├── decls[163] > verb:
    │   │   ├── signature: @primitives$Unit takers() #197
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: duos #188 : ^@primitives$ListRef[^app$Duo[@primitives$I64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[^app$Duo[@primitives$I64]]
    │   │   │       ├── callee: emptyOf #191 with T = app$Duo[@primitives$I64]
    │   │   │       └── args[0]: type ^app$Duo[@primitives$I64] : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: pointed #189 : ^@primitives$ListRef[^app$Duo[&shapes$Shape]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[^app$Duo[&shapes$Shape]]
    │   │   │       ├── callee: emptyOf #191 with T = app$Duo[&shapes$Shape]
    │   │   │       └── args[0]: type ^app$Duo[&shapes$Shape] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: shapes #190 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #194 with T = shapes$Shape
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 2 : @concepts$Int
    │   │   │       └── args[1]: type &shapes$Shape : Type
    │   │   ├── body[3] > let:
    │   │   │   ├── local: bumped #191 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 0 : @concepts$Int
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: bump #195 with T = app$Duo[@primitives$I64]
    │   │   │   ├── args[0]: bumped #191 : @primitives$I64
    │   │   │   └── args[1]: type app$Duo[@primitives$I64] : Type
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #192 : ^@primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │       ├── callee: emptyOf #190 with T = [@primitives$I64|@primitives$F64]
    │   │   │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   ├── body[6] > let:
    │   │   │   ├── local: zero #193 : app$Grain
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Grain
    │   │   │       ├── callee: zeroOf #192 with T = app$Grain
    │   │   │       └── args[0]: type app$Grain : Type
    │   │   ├── body[7] > let:
    │   │   │   ├── local: read #194 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #193 with T = app$Duo[@primitives$F64]
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 3 : @concepts$Int
    │   │   │       └── args[1]: type app$Duo[@primitives$F64] : Type
    │   │   └── body[8] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[164] > type:
    │   │   ├── name: Steps #198
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[165] > verb:
    │   │   ├── signature: Steps() #199
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Steps
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[166] > verb:
    │   │   ├── signature: @primitives$Unit drives() #200
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: s #195 : app$Steps
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Steps
    │   │   │       ├── ctor: Steps #199
    │   │   │       └── args:
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: drive #427 with S = app$Steps
    │   │   │   ├── args[0]: s #195 : app$Steps
    │   │   │   └── args[1] > lambda:
    │   │   │       ├── type: [@primitives$Bool|this app$Steps] mut
    │   │   │       ├── params[0]: this #196 : app$Steps
    │   │   │       ├── body[0] > assign:
    │   │   │       │   ├── target > field:
    │   │   │       │   │   ├── type: @primitives$I64
    │   │   │       │   │   ├── target: this #196 : app$Steps
    │   │   │       │   │   └── field: n (slot 0)
    │   │   │       │   └── value > call:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── callee: @operators$add
    │   │   │       │       ├── args[0] > field:
    │   │   │       │       │   ├── type: @primitives$I64
    │   │   │       │       │   ├── target: this #196 : app$Steps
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
    │   │   │           │   ├── target: this #196 : app$Steps
    │   │   │           │   └── field: n (slot 0)
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$register with S = app$Steps, R = @primitives$Bool
    │   │   │   ├── args[0]: s #195 : app$Steps
    │   │   │   ├── args[1] > construct:
    │   │   │   │   ├── type: @primitives$EventSource
    │   │   │   │   ├── ctor: @primitives$EventSource.every
    │   │   │   │   └── args[0] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 1000 : @concepts$Int
    │   │   │   ├── args[2] > lambda:
    │   │   │   │   ├── type: [@primitives$Bool|this app$Steps] mut
    │   │   │   │   ├── params[0]: this #197 : app$Steps
    │   │   │   │   └── body[0] > return: false : @primitives$Bool
    │   │   │   └── args[3] > lambda:
    │   │   │       ├── type: [@primitives$Bool|@primitives$Bool]
    │   │   │       ├── params[0]: result #198 : @primitives$Bool
    │   │   │       └── body[0] > return: result #198 : @primitives$Bool
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[167] > verb:
    │   │   ├── signature: @primitives$I64 spin(T Type, @primitives$I64) #201
    │   │   └── body: checked per instance
    │   ├── decls[168] > verb:
    │   │   ├── signature: @primitives$I64 spun() #202
    │   │   ├── params:
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: spin #201 with T = @primitives$I64
    │   │       ├── args[0]: type @primitives$I64 : Type
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 3 : @concepts$Int
    │   ├── decls[169] > type:
    │   │   ├── name: Saddlebag #203
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: items : @primitives$List[T]
    │   ├── decls[170] > subscript:
    │   │   ├── signature: (this app$Saddlebag[T])[@primitives$I64] #204
    │   │   └── body: checked per instance
    │   ├── decls[171] > verb:
    │   │   ├── signature: @primitives$Unit tuckIn(this app$Saddlebag[T], T) mut #205
    │   │   └── body: checked per instance
    │   ├── decls[172] > verb:
    │   │   ├── signature: T saddled(this app$Saddlebag[T]) #206
    │   │   └── body: checked per instance
    │   ├── decls[173] > verb:
    │   │   ├── signature: @primitives$Unit retuck(this app$Saddlebag[T]) mut #207
    │   │   └── body: checked per instance
    │   ├── decls[174] > type:
    │   │   ├── name: Mark #208
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[175] > verb:
    │   │   ├── signature: Mark(@primitives$I64) #209
    │   │   ├── params[0]: n #199 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Mark
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value: n #199 : @primitives$I64
    │   ├── decls[176] > verb:
    │   │   ├── signature: @primitives$I64 markOf(T) #210
    │   │   └── body: checked per instance
    │   ├── decls[177] > verb:
    │   │   ├── signature: @primitives$I64 keptOf(&T) #211
    │   │   └── body: checked per instance
    │   ├── decls[178] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(T Either) #212
    │   │   └── body: checked per instance
    │   ├── decls[179] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(^T #Type) #213
    │   │   └── body: checked per instance
    │   ├── decls[180] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(&T #Type) #214
    │   │   └── body: checked per instance
    │   ├── decls[181] > verb:
    │   │   ├── signature: @primitives$I64 sided(T, U) #215
    │   │   └── body: checked per instance
    │   ├── decls[182] > verb:
    │   │   ├── signature: @primitives$I64 sided(U, T) #216
    │   │   └── body: checked per instance
    │   ├── decls[183] > verb:
    │   │   ├── signature: @primitives$I64 storedBy(T) #217
    │   │   └── body: checked per instance
    │   ├── decls[184] > verb:
    │   │   ├── signature: @primitives$I64 storedBy(^T) #218
    │   │   └── body: checked per instance
    │   ├── decls[185] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #219
    │   │   └── body: checked per instance
    │   ├── decls[186] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #220
    │   │   └── body: checked per instance
    │   ├── decls[187] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #221
    │   │   └── body: checked per instance
    │   ├── decls[188] > verb:
    │   │   ├── signature: @primitives$Unit modes() #222
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: mark #200 : app$Mark
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Mark
    │   │   │       ├── ctor: Mark #209
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: held #201 : &app$Mark
    │   │   │   └── value: mark #200 : app$Mark
    │   │   ├── body[2] > let:
    │   │   │   ├── local: byOwner #202 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: markOf #210 with T = app$Mark
    │   │   │       └── args[0]: mark #200 : app$Mark
    │   │   ├── body[3] > let:
    │   │   │   ├── local: byRef #203 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: markOf #210 with T = app$Mark
    │   │   │       └── args[0]: held #201 : &app$Mark
    │   │   ├── body[4] > let:
    │   │   │   ├── local: kept #204 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: keptOf #211 with T = app$Mark
    │   │   │       └── args[0]: held #201 : &app$Mark
    │   │   ├── body[5] > let:
    │   │   │   ├── local: plain #205 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #212 with T = app$Mark
    │   │   │       └── args[0]: type app$Mark : Type
    │   │   ├── body[6] > let:
    │   │   │   ├── local: roaming #206 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #213 with T = app$Mark
    │   │   │       └── args[0]: type ^app$Mark : Type
    │   │   ├── body[7] > let:
    │   │   │   ├── local: lent #207 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #214 with T = app$Mark
    │   │   │       └── args[0]: type &app$Mark : Type
    │   │   ├── body[8] > let:
    │   │   │   ├── local: value #208 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: storedBy #217 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[9] > let:
    │   │   │   ├── local: owner #209 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: storedBy #218 with T = app$Mark
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Mark
    │   │   │           ├── ctor: Mark #209
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[10] > let:
    │   │   │   ├── local: marks #210 : @primitives$ListRef[^app$Mark]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Mark]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Mark
    │   │   │       └── args[0]: type ^app$Mark : Type
    │   │   ├── body[11] > let:
    │   │   │   ├── local: refs #211 : @primitives$ListRef[&app$Mark]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[&app$Mark]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Mark
    │   │   │       └── args[0]: type &app$Mark : Type
    │   │   ├── body[12] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Mark
    │   │   │   ├── args[0]: refs #211 : @primitives$ListRef[&app$Mark]
    │   │   │   └── args[1]: mark #200 : app$Mark
    │   │   ├── body[13] > let:
    │   │   │   ├── local: owners #212 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: listed #220 with T = app$Mark
    │   │   │       └── args[0]: marks #210 : @primitives$ListRef[^app$Mark]
    │   │   ├── body[14] > let:
    │   │   │   ├── local: pointers #213 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: listed #221 with T = app$Mark
    │   │   │       └── args[0]: refs #211 : @primitives$ListRef[&app$Mark]
    │   │   ├── body[15] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$run with T = app$Mark
    │   │   │   ├── args[0]: mark #200 : app$Mark
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: seen #214 : app$Mark
    │   │   │       └── body[0] > let:
    │   │   │           ├── local: n #215 : @primitives$I64
    │   │   │           └── value > field:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── target: seen #214 : app$Mark
    │   │   │               └── field: n (slot 0)
    │   │   ├── body[16] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$run with T = app$Mark
    │   │   │   ├── args[0]: held #201 : &app$Mark
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: again #216 : &app$Mark
    │   │   │       └── body[0] > let:
    │   │   │           ├── local: stays #217 : &app$Mark
    │   │   │           └── value: again #216 : &app$Mark
    │   │   └── body[17] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[189] > type:
    │   │   ├── name: Arrow #223
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[190] > verb:
    │   │   ├── signature: Arrow(@primitives$I64) #224
    │   │   ├── params[0]: tip #218 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Arrow
    │   │       └── fields[0] > field:
    │   │           ├── name: tip (slot 0)
    │   │           └── value: tip #218 : @primitives$I64
    │   ├── decls[191] > type:
    │   │   ├── name: Armory #225
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[192] > verb:
    │   │   ├── signature: Armory(^T #Type) #226
    │   │   └── body: checked per instance
    │   ├── decls[193] > verb:
    │   │   ├── signature: Armory(&T #Type) #227
    │   │   └── body: checked per instance
    │   ├── decls[194] > alias:
    │   │   ├── name: Stocked #228
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[195] > alias:
    │   │   ├── name: Lent #229
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[196] > type:
    │   │   ├── name: Vault #230
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[197] > type:
    │   │   ├── name: Quiver #231
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[198] > verb:
    │   │   ├── signature: Quiver() #232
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
    │   │                   │   ├── ctor: Arrow #224
    │   │                   │   └── args[0] > construct:
    │   │                   │       ├── type: @primitives$I64
    │   │                   │       ├── ctor: @primitives$I64
    │   │                   │       └── args[0]: 1 : @concepts$Int
    │   │                   └── items[1] > construct:
    │   │                       ├── type: app$Arrow
    │   │                       ├── ctor: Arrow #224
    │   │                       └── args[0] > construct:
    │   │                           ├── type: @primitives$I64
    │   │                           ├── ctor: @primitives$I64
    │   │                           └── args[0]: 2 : @concepts$Int
    │   ├── decls[199] > type:
    │   │   ├── name: Sheath #233
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[200] > type:
    │   │   ├── name: Pin #234
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[201] > alias:
    │   │   ├── name: Lending #235
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[202] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #236
    │   │   └── body: checked per instance
    │   ├── decls[203] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #237
    │   │   └── body: checked per instance
    │   ├── decls[204] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #238
    │   │   └── body: checked per instance
    │   ├── decls[205] > verb:
    │   │   ├── signature: @primitives$Unit ownerLists() #239
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: kept #219 : app$Armory[app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Armory[app$Arrow]
    │   │   │       ├── ctor: Armory #226 with T = app$Arrow
    │   │   │       └── args[0]: type ^app$Arrow : Type
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0] > field:
    │   │   │   │   ├── type: @primitives$ListRef[^app$Arrow]
    │   │   │   │   ├── target: kept #219 : app$Armory[app$Arrow]
    │   │   │   │   └── field: racks (slot 0)
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #224
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: first #220 : app$Arrow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #224
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 6 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: lent #221 : app$Armory[&app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Armory[&app$Arrow]
    │   │   │       ├── ctor: Armory #227 with T = app$Arrow
    │   │   │       └── args[0]: type &app$Arrow : Type
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0] > field:
    │   │   │   │   ├── type: @primitives$ListRef[&app$Arrow]
    │   │   │   │   ├── target: lent #221 : app$Armory[&app$Arrow]
    │   │   │   │   └── field: racks (slot 0)
    │   │   │   └── args[1]: first #220 : app$Arrow
    │   │   ├── body[5] > let:
    │   │   │   ├── local: values #222 : @primitives$ListRef[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[@primitives$I64]
    │   │   │       ├── ctor: @primitives$ListRef with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = @primitives$I64
    │   │   │   ├── args[0]: values #222 : @primitives$ListRef[@primitives$I64]
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 4 : @concepts$Int
    │   │   ├── body[7] > let:
    │   │   │   ├── local: owned #223 : @primitives$ListRef[^app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Arrow]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Arrow
    │   │   │       └── args[0]: type ^app$Arrow : Type
    │   │   ├── body[8] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0]: owned #223 : @primitives$ListRef[^app$Arrow]
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #224
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[9] > let:
    │   │   │   ├── local: taken #224 : ^app$Arrow
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── callee: @primitives$remove with T = app$Arrow
    │   │   │       ├── args[0]: owned #223 : @primitives$ListRef[^app$Arrow]
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[10] > let:
    │   │   │   ├── local: total #225 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: @operators$add
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── callee: tallied #236 with T = @primitives$I64
    │   │   │       │   └── args[0]: values #222 : @primitives$ListRef[@primitives$I64]
    │   │   │       └── args[1] > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0] > call:
    │   │   │           │   ├── type: @primitives$I64
    │   │   │           │   ├── callee: tallied #237 with T = app$Arrow
    │   │   │           │   └── args[0] > field:
    │   │   │           │       ├── type: @primitives$ListRef[^app$Arrow]
    │   │   │           │       ├── target: kept #219 : app$Armory[app$Arrow]
    │   │   │           │       └── field: racks (slot 0)
    │   │   │           └── args[1] > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: tallied #238 with T = app$Arrow
    │   │   │               └── args[0] > field:
    │   │   │                   ├── type: @primitives$ListRef[&app$Arrow]
    │   │   │                   ├── target: lent #221 : app$Armory[&app$Arrow]
    │   │   │                   └── field: racks (slot 0)
    │   │   ├── body[11] > let:
    │   │   │   ├── local: quiver #226 : app$Quiver
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Quiver
    │   │   │       ├── ctor: Quiver #232
    │   │   │       └── args:
    │   │   └── body[12] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[206] > type:
    │   │   ├── name: Bow #242
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[207] > verb:
    │   │   ├── signature: Bow() #243
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Bow
    │   │       └── fields[0] > field:
    │   │           ├── name: _arrows (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 3 : @concepts$Int
    │   ├── decls[208] > verb:
    │   │   ├── signature: @primitives$Unit fire(this app$Bow) mut #244
    │   │   ├── params[0]: this #227 : app$Bow
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── target: this #227 : app$Bow
    │   │   │   │   └── field: _arrows (slot 0)
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 2 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[209] > verb:
    │   │   ├── signature: @primitives$Unit volley(this T) mut #245
    │   │   └── body: checked per instance
    │   ├── decls[210] > type:
    │   │   ├── name: Gunrack #246
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[211] > alias:
    │   │   ├── name: Arrayed #247
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[212] > alias:
    │   │   ├── name: Pointed #248
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[213] > type:
    │   │   ├── name: Scoreboard #252
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[214] > verb:
    │   │   ├── signature: Scoreboard() #253
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Scoreboard
    │   │       └── fields[0] > field:
    │   │           ├── name: count (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[215] > verb:
    │   │   ├── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #254
    │   │   ├── params[0]: left #228 : app$Scoreboard
    │   │   ├── params[1]: right #229 : app$Scoreboard
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Scoreboard
    │   │       ├── ctor: Scoreboard #253
    │   │       └── args:
    │   ├── decls[216] > verb:
    │   │   ├── signature: T merged(T) #255
    │   │   └── body: checked per instance
    │   ├── decls[217] > verb:
    │   │   ├── signature: @primitives$Unit salvo(this T) mut #257
    │   │   └── body: checked per instance
    │   ├── decls[218] > type:
    │   │   ├── name: Medal #260
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[219] > verb:
    │   │   ├── signature: Medal(T) #261
    │   │   └── body: checked per instance
    │   ├── decls[220] > verb:
    │   │   ├── signature: @primitives$Unit shine(this app$Medal[T]) #262
    │   │   └── body: checked per instance
    │   ├── decls[221] > verb:
    │   │   ├── signature: @primitives$Unit buffed(T) #263
    │   │   └── body: checked per instance
    │   ├── decls[222] > type:
    │   │   ├── name: Stag #268
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[223] > verb:
    │   │   ├── signature: Stag() #269
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Stag
    │   │       └── fields[0] > field:
    │   │           ├── name: _tines (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 8 : @concepts$Int
    │   ├── decls[224] > verb:
    │   │   ├── signature: @primitives$Unit spotted(this app$Stag) #270
    │   │   ├── params[0]: this #230 : app$Stag
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[225] > type:
    │   │   ├── name: Longbow #271
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[226] > verb:
    │   │   ├── signature: Longbow() #272
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Longbow
    │   │       └── fields[0] > field:
    │   │           ├── name: _draw (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[227] > verb:
    │   │   ├── signature: @primitives$Unit hunt(this app$Longbow, U) #273
    │   │   └── body: checked per instance
    │   ├── decls[228] > verb:
    │   │   ├── signature: @primitives$Unit volleyAt(this T, U) #274
    │   │   └── body: checked per instance
    │   ├── decls[229] > type:
    │   │   ├── name: Javelin #276
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[230] > verb:
    │   │   ├── signature: Javelin() #277
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Javelin
    │   │       └── fields[0] > field:
    │   │           ├── name: _tips (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[231] > verb:
    │   │   ├── signature: @primitives$Unit hunt(this app$Javelin, U) #278
    │   │   └── body: checked per instance
    │   ├── decls[232] > type:
    │   │   ├── name: Ruler #281
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[233] > verb:
    │   │   ├── signature: Ruler() #282
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Ruler
    │   │       └── fields[0] > field:
    │   │           ├── name: _marks (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[234] > verb:
    │   │   ├── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #283
    │   │   └── body: checked per instance
    │   ├── decls[235] > verb:
    │   │   ├── signature: @primitives$Unit measured(T) #284
    │   │   └── body: checked per instance
    │   ├── decls[236] > type:
    │   │   ├── name: Counted #287
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[237] > verb:
    │   │   ├── signature: Counted(@concepts$Int) #288
    │   │   ├── params[0]: value #231 : @concepts$Int
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Counted
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: value #231 : @concepts$Int
    │   ├── decls[238] > verb:
    │   │   ├── signature: T fromZero(T FromLiteral) #289
    │   │   └── body: checked per instance
    │   ├── decls[239] > type:
    │   │   ├── name: Inn #292
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[240] > verb:
    │   │   ├── signature: Inn() #293
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Inn
    │   │       └── fields[0] > field:
    │   │           ├── name: rooms (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 3 : @concepts$Int
    │   ├── decls[241] > verb:
    │   │   ├── signature: @primitives$Unit host(this app$Inn, U Type) #294
    │   │   └── body: checked per instance
    │   ├── decls[242] > verb:
    │   │   ├── signature: @primitives$Unit lodged(T) #295
    │   │   └── body: checked per instance
    │   ├── decls[243] > verb:
    │   │   ├── signature: Inn.cap() #298
    │   │   ├── params:
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 9 : @concepts$Int
    │   ├── decls[244] > verb:
    │   │   ├── signature: @primitives$I64 capOf(T Capped) #299
    │   │   └── body: checked per instance
    │   ├── decls[245] > type:
    │   │   ├── name: Saber #308
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[246] > verb:
    │   │   ├── signature: Saber() #309
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Saber
    │   │       └── fields[0] > field:
    │   │           ├── name: edge (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[247] > verb:
    │   │   ├── signature: @primitives$Unit cut(this app$Saber, U) #310
    │   │   └── body: checked per instance
    │   ├── decls[248] > verb:
    │   │   ├── signature: @primitives$Unit slashed(T) #311
    │   │   └── body: checked per instance
    │   ├── decls[249] > verb:
    │   │   ├── signature: @primitives$Unit buffedUp(T) #319
    │   │   └── body: checked per instance
    │   ├── decls[250] > verb:
    │   │   ├── signature: @primitives$Unit glazed(T) #320
    │   │   └── body: checked per instance
    │   ├── decls[251] > verb:
    │   │   ├── signature: @primitives$Unit varnished(T) #323
    │   │   └── body: checked per instance
    │   ├── decls[252] > type:
    │   │   ├── name: Brooch #324
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[253] > verb:
    │   │   ├── signature: Brooch() #325
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Brooch
    │   │       └── fields[0] > field:
    │   │           ├── name: shine (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[254] > verb:
    │   │   ├── signature: @primitives$Unit burnish(this app$Brooch) #326
    │   │   ├── params[0]: this #232 : app$Brooch
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[255] > verb:
    │   │   ├── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #327
    │   │   ├── params[0]: this #233 : app$Brooch
    │   │   ├── params[1]: n #234 : @primitives$I64
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[256] > verb:
    │   │   ├── signature: @primitives$Unit combed(T) #332
    │   │   └── body: checked per instance
    │   ├── decls[257] > verb:
    │   │   ├── signature: @primitives$Unit grained(T) #333
    │   │   └── body: checked per instance
    │   ├── decls[258] > verb:
    │   │   ├── signature: @primitives$I64 tracking(T) #339
    │   │   └── body: checked per instance
    │   ├── decls[259] > verb:
    │   │   ├── signature: @primitives$I64 volleying(T) #340
    │   │   └── body: checked per instance
    │   ├── decls[260] > type:
    │   │   ├── name: Plank #341
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[261] > verb:
    │   │   ├── signature: Plank() #342
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Plank
    │   │       └── fields[0] > field:
    │   │           ├── name: length (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[262] > verb:
    │   │   ├── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #343
    │   │   ├── params[0]: this #235 : app$Plank
    │   │   ├── params[1]: grit #236 : @primitives$I64
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[263] > verb:
    │   │   ├── signature: Inn.vacancy() #344
    │   │   ├── params:
    │   │   └── body[0] > abort > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 0 : @concepts$Int
    │   ├── decls[264] > type:
    │   │   ├── name: Larder #349
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[265] > verb:
    │   │   ├── signature: Larder() #350
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Larder
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[266] > verb:
    │   │   ├── signature: @primitives$Unit restockFrom(this app$Larder, U Shelving, U.Item) #351
    │   │   └── body: checked per instance
    │   ├── decls[267] > verb:
    │   │   ├── signature: @primitives$Unit stockedUp(T) #352
    │   │   └── body: checked per instance
    │   ├── decls[268] > verb:
    │   │   ├── signature: @primitives$Unit armed() #353
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: bow #237 : app$Bow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Bow
    │   │   │       ├── ctor: Bow #243
    │   │   │       └── args:
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volley #245 with T = app$Bow
    │   │   │   └── args[0]: bow #237 : app$Bow
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: salvo #257 with T = app$Bow
    │   │   │   └── args[0]: bow #237 : app$Bow
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: app$Scoreboard
    │   │   │   ├── callee: merged #255 with T = app$Scoreboard
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Scoreboard
    │   │   │       ├── ctor: Scoreboard #253
    │   │   │       └── args:
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: buffed #263 with T = app$Medal[@primitives$I64]
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Medal[@primitives$I64]
    │   │   │       ├── ctor: Medal #261 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[5] > let:
    │   │   │   ├── local: longbow #238 : app$Longbow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Longbow
    │   │   │       ├── ctor: Longbow #272
    │   │   │       └── args:
    │   │   ├── body[6] > let:
    │   │   │   ├── local: stag #239 : app$Stag
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Stag
    │   │   │       ├── ctor: Stag #269
    │   │   │       └── args:
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volleyAt #274 with T = app$Longbow, U = app$Stag
    │   │   │   ├── args[0]: longbow #238 : app$Longbow
    │   │   │   └── args[1]: stag #239 : app$Stag
    │   │   ├── body[8] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volleyAt #274 with T = app$Javelin, U = app$Stag
    │   │   │   ├── args[0] > construct:
    │   │   │   │   ├── type: app$Javelin
    │   │   │   │   ├── ctor: Javelin #277
    │   │   │   │   └── args:
    │   │   │   └── args[1]: stag #239 : app$Stag
    │   │   ├── body[9] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: measured #284 with T = app$Ruler
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Ruler
    │   │   │       ├── ctor: Ruler #282
    │   │   │       └── args:
    │   │   ├── body[10] > let:
    │   │   │   ├── local: zeroCount #240 : app$Counted
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Counted
    │   │   │       ├── callee: fromZero #289 with T = app$Counted
    │   │   │       └── args[0]: type app$Counted : Type
    │   │   ├── body[11] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: lodged #295 with T = app$Inn
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Inn
    │   │   │       ├── ctor: Inn #293
    │   │   │       └── args:
    │   │   ├── body[12] > let:
    │   │   │   ├── local: innCap #241 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: capOf #299 with T = app$Inn
    │   │   │       └── args[0]: type app$Inn : Type
    │   │   ├── body[13] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: slashed #311 with T = app$Saber
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Saber
    │   │   │       ├── ctor: Saber #309
    │   │   │       └── args:
    │   │   ├── body[14] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: glazed #320 with T = app$Brooch
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Brooch
    │   │   │       ├── ctor: Brooch #325
    │   │   │       └── args:
    │   │   ├── body[15] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: varnished #323 with T = app$Brooch
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Brooch
    │   │   │       ├── ctor: Brooch #325
    │   │   │       └── args:
    │   │   ├── body[16] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: grained #333 with T = app$Plank
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Plank
    │   │   │       ├── ctor: Plank #342
    │   │   │       └── args:
    │   │   ├── body[17] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: stockedUp #352 with T = app$Larder
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Larder
    │   │   │       ├── ctor: Larder #350
    │   │   │       └── args:
    │   │   ├── body[18] > let:
    │   │   │   ├── local: rooms #243 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: Inn.vacancy #344
    │   │   │       ├── args:
    │   │   │       └── handler:
    │   │   │           ├── binder: full #242 : @primitives$I64
    │   │   │           └── body[0] > resolve: full #242 : @primitives$I64
    │   │   └── body[19] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[269] > verb:
    │   │   ├── signature: @primitives$F64 weighed(T) #354
    │   │   └── body: checked per instance
    │   ├── decls[270] > type:
    │   │   ├── name: Level #355
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[271] > verb:
    │   │   ├── signature: Level(@primitives$I64) #356
    │   │   ├── params[0]: value #244 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Level
    │   │       └── fields[0] > field:
    │   │           ├── name: value (slot 0)
    │   │           └── value: value #244 : @primitives$I64
    │   ├── decls[272] > type:
    │   │   ├── name: Knob #357
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[273] > verb:
    │   │   ├── signature: Knob(app$Level) #358
    │   │   ├── params[0]: level #245 : app$Level
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Knob
    │   │       └── fields[0] > field:
    │   │           ├── name: level (slot 0)
    │   │           └── value: level #245 : app$Level
    │   ├── decls[274] > verb:
    │   │   ├── signature: @primitives$I64 sense(&app$Knob) #359
    │   │   ├── params[0]: knob #246 : &app$Knob
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target: knob #246 : &app$Knob
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[275] > verb:
    │   │   ├── signature: @primitives$Unit turn(this app$Level) mut #360
    │   │   ├── params[0]: this #247 : app$Level
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── target: this #247 : app$Level
    │   │   │   │   └── field: value (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: @operators$add
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── target: this #247 : app$Level
    │   │   │       │   └── field: value (slot 0)
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[276] > verb:
    │   │   ├── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #361
    │   │   ├── params[0]: count #248 : @primitives$I64
    │   │   ├── params[1]: body #249 : @concepts$Block[@primitives$I64]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0]: count #248 : @primitives$I64
    │   │   │   └── args[1]: body #249 : @concepts$Block[@primitives$I64]
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[277] > verb:
    │   │   ├── signature: @primitives$Unit branched(@primitives$Bool) #362
    │   │   ├── params[0]: flag #250 : @primitives$Bool
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #251 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #358
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #252 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #358
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #253 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #358
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #254 : &app$Knob
    │   │   │   └── value: knob #251 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #255 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #359
    │   │   │           └── args[0]: view #254 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #256 : &app$Knob
    │   │   │   └── value: spare #252 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: flag #250 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > assign:
    │   │   │       ├── target: other #256 : &app$Knob
    │   │   │       └── value: third #253 : app$Knob
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #360
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #256 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[8] > assign:
    │   │   │   ├── target: other #256 : &app$Knob
    │   │   │   └── value: view #254 : &app$Knob
    │   │   ├── body[9] > assign:
    │   │   │   ├── target: other #256 : &app$Knob
    │   │   │   └── value: spare #252 : app$Knob
    │   │   ├── body[10] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #360
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #256 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[11] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[278] > verb:
    │   │   ├── signature: @primitives$Unit looped() #363
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #257 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #358
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #258 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #358
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #259 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #358
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #260 : &app$Knob
    │   │   │   └── value: knob #257 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #261 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #359
    │   │   │           └── args[0]: view #260 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #262 : &app$Knob
    │   │   │   └── value: spare #258 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #361
    │   │   │   ├── args[0] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 2 : @concepts$Int
    │   │   │   ├── args[1] > block[0] > do > call:
    │   │   │   │   ├── type: @primitives$Unit
    │   │   │   │   ├── callee: turn #360
    │   │   │   │   └── args[0] > field:
    │   │   │   │       ├── type: app$Level
    │   │   │   │       ├── target: other #262 : &app$Knob
    │   │   │   │       └── field: level (slot 0)
    │   │   │   └── args[1] > block[1] > assign:
    │   │   │       ├── target: other #262 : &app$Knob
    │   │   │       └── value: third #259 : app$Knob
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[279] > type:
    │   │   ├── name: Grip #364
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[280] > verb:
    │   │   ├── signature: Grip(&app$Knob) #365
    │   │   ├── params[0]: knob #263 : &app$Knob
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Grip
    │   │       └── fields[0] > field:
    │   │           ├── name: knob (slot 0)
    │   │           └── value: knob #263 : &app$Knob
    │   ├── decls[281] > verb:
    │   │   ├── signature: @primitives$Unit squeeze(this app$Grip) mut #366
    │   │   ├── params[0]: this #264 : app$Grip
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #360
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: this #264 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[282] > verb:
    │   │   ├── signature: @primitives$Unit gripped() #367
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #265 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #358
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #266 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #358
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #267 : &app$Knob
    │   │   │   └── value: knob #265 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: grip #268 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #365
    │   │   │       └── args[0]: spare #266 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #269 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #359
    │   │   │           └── args[0]: view #267 : &app$Knob
    │   │   ├── body[5] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #360
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: grip #268 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: squeeze #366
    │   │   │   └── args[0]: grip #268 : app$Grip
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[283] > verb:
    │   │   ├── signature: @primitives$I64 feel(app$Grip) #368
    │   │   ├── params[0]: grip #270 : app$Grip
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target > field:
    │   │       │   │   ├── type: &app$Knob
    │   │       │   │   ├── target: grip #270 : app$Grip
    │   │       │   │   └── field: knob (slot 0)
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[284] > verb:
    │   │   ├── signature: @primitives$Unit felt() #369
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #271 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #358
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #272 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #358
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: grip #273 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #365
    │   │   │       └── args[0]: spare #272 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #274 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: feel #368
    │   │   │           └── args[0]: grip #273 : app$Grip
    │   │   ├── body[4] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: app$Level
    │   │   │   │   ├── target: knob #271 : app$Knob
    │   │   │   │   └── field: level (slot 0)
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Level
    │   │   │       ├── ctor: Level #356
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[285] > type:
    │   │   ├── name: Dock #370
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[286] > verb:
    │   │   ├── signature: @primitives$I64 docked(&app$Dock) #371
    │   │   ├── params[0]: dock #275 : &app$Dock
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 1 : @concepts$Int
    │   ├── decls[287] > verb:
    │   │   ├── signature: @primitives$Unit bound() #372
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: dock #276 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: other #277 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #278 : &app$Dock
    │   │   │   └── value: dock #276 : app$Dock
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #279 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: docked #371
    │   │   │           └── args[0]: view #278 : &app$Dock
    │   │   ├── body[4] > let:
    │   │   │   ├── local: n #282 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: other #277 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #280 : app$Level <- full
    │   │   │       │   ├── body[0] > do > call:
    │   │   │       │   │   ├── type: @primitives$Unit
    │   │   │       │   │   ├── callee: turn #360
    │   │   │       │   │   └── args[0]: l #280 : app$Level
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #281 : @primitives$I64 <- empty
    │   │   │           └── body[0] > return: u #281 : @primitives$I64
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[288] > verb:
    │   │   ├── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #373
    │   │   ├── params[0]: this #283 : app$Knob
    │   │   ├── params[1]: other #284 : &app$Knob
    │   │   ├── body[0] > let:
    │   │   │   ├── local: seen #285 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #359
    │   │   │           └── args[0]: other #284 : &app$Knob
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #360
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: this #283 : app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[289] > verb:
    │   │   ├── signature: @primitives$Unit shared() #374
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #286 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #358
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #287 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #358
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: share #373
    │   │   │   ├── args[0]: knob #286 : app$Knob
    │   │   │   └── args[1]: spare #287 : app$Knob
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[290] > verb:
    │   │   ├── signature: @primitives$Unit arms() #375
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #288 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #358
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #289 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #358
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #290 : &app$Knob
    │   │   │   └── value: knob #288 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #291 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #359
    │   │   │           └── args[0]: view #290 : &app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: other #292 : &app$Knob
    │   │   │   └── value: spare #289 : app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: dock #293 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: empty
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 0 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: n #296 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: dock #293 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #294 : app$Level <- full
    │   │   │       │   ├── body[0] > assign:
    │   │   │       │   │   ├── target: other #292 : &app$Knob
    │   │   │       │   │   └── value: view #290 : &app$Knob
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #295 : @primitives$I64 <- empty
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: turn #360
    │   │   │           │   └── args[0] > field:
    │   │   │           │       ├── type: app$Level
    │   │   │           │       ├── target: other #292 : &app$Knob
    │   │   │           │       └── field: level (slot 0)
    │   │   │           └── body[1] > return: u #295 : @primitives$I64
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[291] > verb:
    │   │   ├── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #376
    │   │   ├── params[0]: n #297 : @primitives$I64
    │   │   └── body[0] > return: n #297 : @primitives$I64
    │   ├── decls[292] > verb:
    │   │   ├── signature: @primitives$Unit settledFirst() #377
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #298 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #358
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #356
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: view #299 : &app$Knob
    │   │   │   └── value: knob #298 : app$Knob
    │   │   ├── body[2] > let:
    │   │   │   ├── local: halved #301 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: halving #376
    │   │   │           ├── args[0] > construct:
    │   │   │           │   ├── type: @primitives$I64
    │   │   │           │   ├── ctor: @primitives$I64
    │   │   │           │   └── args[0]: 4 : @concepts$Int
    │   │   │           └── handler:
    │   │   │               ├── binder: e #300 : @primitives$String
    │   │   │               ├── body[0] > assign:
    │   │   │               │   ├── target > field:
    │   │   │               │   │   ├── type: app$Level
    │   │   │               │   │   ├── target: knob #298 : app$Knob
    │   │   │               │   │   └── field: level (slot 0)
    │   │   │               │   └── value > construct:
    │   │   │               │       ├── type: app$Level
    │   │   │               │       ├── ctor: Level #356
    │   │   │               │       └── args[0] > construct:
    │   │   │               │           ├── type: @primitives$I64
    │   │   │               │           ├── ctor: @primitives$I64
    │   │   │               │           └── args[0]: 0 : @concepts$Int
    │   │   │               └── body[1] > resolve > construct:
    │   │   │                   ├── type: @primitives$I64
    │   │   │                   ├── ctor: @primitives$I64
    │   │   │                   └── args[0]: 0 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: n #302 : @primitives$I64
    │   │   │   └── value: halved #301 : @primitives$I64
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #303 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #359
    │   │   │           └── args[0]: view #299 : &app$Knob
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[293] > type:
    │   │   ├── name: Coffer #378
    │   │   ├── kind: reference
    │   │   └── struct[0]: coins : @primitives$I64
    │   ├── decls[294] > verb:
    │   │   ├── signature: Coffer(@primitives$I64) #379
    │   │   ├── params[0]: coins #304 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Coffer
    │   │       └── fields[0] > field:
    │   │           ├── name: coins (slot 0)
    │   │           └── value: coins #304 : @primitives$I64
    │   ├── decls[295] > verb:
    │   │   ├── signature: ^T takenIn(^T) #380
    │   │   └── body: checked per instance
    │   ├── decls[296] > verb:
    │   │   ├── signature: ^T takenOwner(^T) #381
    │   │   └── body: checked per instance
    │   ├── decls[297] > verb:
    │   │   ├── signature: @primitives$Unit takenEach(@concepts$Array[^T, n]) #382
    │   │   └── body: checked per instance
    │   ├── decls[298] > verb:
    │   │   ├── signature: ^T takenMade([^T|@primitives$I64]) #383
    │   │   └── body: checked per instance
    │   ├── decls[299] > verb:
    │   │   ├── signature: T takenOn(T) #384
    │   │   └── body: checked per instance
    │   ├── decls[300] > type:
    │   │   ├── name: Cellar #387
    │   │   ├── kind: value
    │   │   └── struct[0]: depth : @primitives$I64
    │   ├── decls[301] > verb:
    │   │   ├── signature: Cellar(@primitives$I64) #388
    │   │   ├── params[0]: depth #305 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Cellar
    │   │       └── fields[0] > field:
    │   │           ├── name: depth (slot 0)
    │   │           └── value: depth #305 : @primitives$I64
    │   ├── decls[302] > alias:
    │   │   ├── name: Cellar.Loot #389
    │   │   └── target: @primitives$I64
    │   ├── decls[303] > type:
    │   │   ├── name: Attic #390
    │   │   ├── kind: value
    │   │   └── struct[0]: height : @primitives$I64
    │   ├── decls[304] > verb:
    │   │   ├── signature: Attic(@primitives$I64) #391
    │   │   ├── params[0]: height #306 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Attic
    │   │       └── fields[0] > field:
    │   │           ├── name: height (slot 0)
    │   │           └── value: height #306 : @primitives$I64
    │   ├── decls[305] > alias:
    │   │   ├── name: Attic.Loot #392
    │   │   └── target: app$Coffer
    │   ├── decls[306] > verb:
    │   │   ├── signature: ^T.Loot looted(T, ^T.Loot) #393
    │   │   └── body: checked per instance
    │   ├── decls[307] > type:
    │   │   ├── name: Crane #396
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: lift : [^app$Boulder|T]
    │   ├── decls[308] > type:
    │   │   ├── name: Boulder #397
    │   │   ├── kind: reference
    │   │   └── struct[0]: weight : @primitives$I64
    │   ├── decls[309] > verb:
    │   │   ├── signature: @primitives$Unit takes() #398
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: a #307 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: takenIn #380 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: b #308 : ^app$Coffer
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Coffer
    │   │   │       ├── callee: takenIn #380 with T = app$Coffer
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Coffer
    │   │   │           ├── ctor: Coffer #379
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: c #309 : ^app$Coffer
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Coffer
    │   │   │       ├── callee: takenOwner #381 with T = app$Coffer
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Coffer
    │   │   │           ├── ctor: Coffer #379
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: takenEach #382 with T = @primitives$I64, n = 2
    │   │   │   └── args[0] > array:
    │   │   │       ├── type: @concepts$Array[@primitives$I64, 2]
    │   │   │       ├── items[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 4 : @concepts$Int
    │   │   │       └── items[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: takenEach #382 with T = app$Coffer, n = 1
    │   │   │   └── args[0] > array:
    │   │   │       ├── type: @concepts$Array[app$Coffer, 1]
    │   │   │       └── items[0] > construct:
    │   │   │           ├── type: app$Coffer
    │   │   │           ├── ctor: Coffer #379
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 6 : @concepts$Int
    │   │   ├── body[5] > let:
    │   │   │   ├── local: d #311 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: takenMade #383 with T = @primitives$I64
    │   │   │       └── args[0] > lambda:
    │   │   │           ├── type: [@primitives$I64|@primitives$I64]
    │   │   │           ├── params[0]: n #310 : @primitives$I64
    │   │   │           └── body[0] > return: n #310 : @primitives$I64
    │   │   ├── body[6] > let:
    │   │   │   ├── local: e #313 : ^app$Coffer
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Coffer
    │   │   │       ├── callee: takenMade #383 with T = app$Coffer
    │   │   │       └── args[0] > lambda:
    │   │   │           ├── type: [^app$Coffer|@primitives$I64]
    │   │   │           ├── params[0]: n #312 : @primitives$I64
    │   │   │           └── body[0] > return > construct:
    │   │   │               ├── type: app$Coffer
    │   │   │               ├── ctor: Coffer #379
    │   │   │               └── args[0]: n #312 : @primitives$I64
    │   │   ├── body[7] > let:
    │   │   │   ├── local: f #314 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: takenOn #384 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 7 : @concepts$Int
    │   │   ├── body[8] > let:
    │   │   │   ├── local: g #315 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: looted #393 with T = app$Cellar
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: app$Cellar
    │   │   │       │   ├── ctor: Cellar #388
    │   │   │       │   └── args[0] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 8 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 9 : @concepts$Int
    │   │   ├── body[9] > let:
    │   │   │   ├── local: h #316 : ^app$Coffer
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Coffer
    │   │   │       ├── callee: looted #393 with T = app$Attic
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: app$Attic
    │   │   │       │   ├── ctor: Attic #391
    │   │   │       │   └── args[0] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 10 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: app$Coffer
    │   │   │           ├── ctor: Coffer #379
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 11 : @concepts$Int
    │   │   └── body[10] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[310] > type:
    │   │   ├── name: Peg #399
    │   │   ├── kind: reference
    │   │   └── struct[0]: depth : @primitives$I64
    │   ├── decls[311] > verb:
    │   │   ├── signature: Peg(@primitives$I64) #400
    │   │   ├── params[0]: depth #317 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Peg
    │   │       └── fields[0] > field:
    │   │           ├── name: depth (slot 0)
    │   │           └── value: depth #317 : @primitives$I64
    │   ├── decls[312] > type:
    │   │   ├── name: Loop #401
    │   │   ├── kind: reference
    │   │   └── struct[0]: peg : &app$Peg
    │   ├── decls[313] > verb:
    │   │   ├── signature: Loop(&app$Peg) #402
    │   │   ├── params[0]: peg #318 : &app$Peg
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Loop
    │   │       └── fields[0] > field:
    │   │           ├── name: peg (slot 0)
    │   │           └── value: peg #318 : &app$Peg
    │   ├── decls[314] > verb:
    │   │   ├── signature: @primitives$Unit mapped(@primitives$Array[@primitives$I64, 2], app$Loop) #403
    │   │   ├── params[0]: values #319 : @primitives$Array[@primitives$I64, 2]
    │   │   ├── params[1]: loop #320 : app$Loop
    │   │   ├── body[0] > let:
    │   │   │   ├── local: halves #322 : @primitives$Array[@primitives$F64, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$Array[@primitives$F64, 2]
    │   │   │       ├── ctor: @primitives$Array.map with T = @primitives$I64, n = 2, R = @primitives$F64
    │   │   │       ├── args[0]: values #319 : @primitives$Array[@primitives$I64, 2]
    │   │   │       └── args[1] > lambda:
    │   │   │           ├── type: [@primitives$F64|@primitives$I64]
    │   │   │           ├── params[0]: value #321 : @primitives$I64
    │   │   │           └── body[0] > return > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.5 : @concepts$Float
    │   │   ├── body[1] > let:
    │   │   │   ├── local: places #326 : @primitives$Array[@primitives$I64, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$Array[@primitives$I64, 2]
    │   │   │       ├── ctor: @primitives$Array.map with T = @primitives$I64, n = 2, R = @primitives$I64, I = @primitives$I64
    │   │   │       ├── args[0]: values #319 : @primitives$Array[@primitives$I64, 2]
    │   │   │       ├── args[1] > lambda:
    │   │   │       │   ├── type: [@primitives$I64|@primitives$I64, @primitives$I64]
    │   │   │       │   ├── params[0]: value #323 : @primitives$I64
    │   │   │       │   ├── params[1]: at #324 : @primitives$I64
    │   │   │       │   └── body[0] > return: at #324 : @primitives$I64
    │   │   │       └── args[2] > lambda:
    │   │   │           ├── type: [@primitives$I64|@primitives$I64]
    │   │   │           ├── params[0]: position #325 : @primitives$I64
    │   │   │           └── body[0] > return: position #325 : @primitives$I64
    │   │   ├── body[2] > let:
    │   │   │   ├── local: depths #329 : @primitives$Array[@primitives$I64, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$Array[@primitives$I64, 2]
    │   │   │       ├── ctor: @primitives$Array.map with T = @primitives$I64, n = 2, R = @primitives$I64, S = app$Loop
    │   │   │       ├── args[0]: values #319 : @primitives$Array[@primitives$I64, 2]
    │   │   │       ├── args[1]: loop #320 : app$Loop
    │   │   │       └── args[2] > lambda:
    │   │   │           ├── type: [@primitives$I64|@primitives$I64, app$Loop]
    │   │   │           ├── params[0]: value #327 : @primitives$I64
    │   │   │           ├── params[1]: from #328 : app$Loop
    │   │   │           └── body[0] > return > field:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── target > field:
    │   │   │               │   ├── type: &app$Peg
    │   │   │               │   ├── target: from #328 : app$Loop
    │   │   │               │   └── field: peg (slot 0)
    │   │   │               └── field: depth (slot 0)
    │   │   ├── body[3] > let:
    │   │   │   ├── local: pegs #334 : @primitives$ArrayRef[app$Peg, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[app$Peg, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.map with T = @primitives$I64, n = 2, R = app$Peg, I = @primitives$I64, S = app$Loop
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$ArrayRef[@primitives$I64, 2]
    │   │   │       │   ├── ctor: @primitives$ArrayRef with T = @primitives$I64, n = 2
    │   │   │       │   └── args[0] > array:
    │   │   │       │       ├── type: @concepts$Array[@primitives$I64, 2]
    │   │   │       │       ├── items[0] > construct:
    │   │   │       │       │   ├── type: @primitives$I64
    │   │   │       │       │   ├── ctor: @primitives$I64
    │   │   │       │       │   └── args[0]: 1 : @concepts$Int
    │   │   │       │       └── items[1] > construct:
    │   │   │       │           ├── type: @primitives$I64
    │   │   │       │           ├── ctor: @primitives$I64
    │   │   │       │           └── args[0]: 2 : @concepts$Int
    │   │   │       ├── args[1]: loop #320 : app$Loop
    │   │   │       ├── args[2] > lambda:
    │   │   │       │   ├── type: [^app$Peg|@primitives$I64, @primitives$I64, app$Loop]
    │   │   │       │   ├── params[0]: value #330 : @primitives$I64
    │   │   │       │   ├── params[1]: at #331 : @primitives$I64
    │   │   │       │   ├── params[2]: from #332 : app$Loop
    │   │   │       │   └── body[0] > return > construct:
    │   │   │       │       ├── type: app$Peg
    │   │   │       │       ├── ctor: Peg #400
    │   │   │       │       └── args[0]: at #331 : @primitives$I64
    │   │   │       └── args[3] > lambda:
    │   │   │           ├── type: [@primitives$I64|@primitives$I64]
    │   │   │           ├── params[0]: position #333 : @primitives$I64
    │   │   │           └── body[0] > return: position #333 : @primitives$I64
    │   │   ├── body[4] > let:
    │   │   │   ├── local: lent #335 : @primitives$ArrayRef[&app$Peg, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[&app$Peg, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.refs with T = app$Peg, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[&app$Peg, 2]
    │   │   │           ├── items[0] > subscript:
    │   │   │           │   ├── type: app$Peg
    │   │   │           │   ├── impl: @primitives$[] with T = app$Peg, n = 2
    │   │   │           │   ├── target: pegs #334 : @primitives$ArrayRef[app$Peg, 2]
    │   │   │           │   └── args[0] > construct:
    │   │   │           │       ├── type: @primitives$I64
    │   │   │           │       ├── ctor: @primitives$I64
    │   │   │           │       └── args[0]: 1 : @concepts$Int
    │   │   │           └── items[1] > subscript:
    │   │   │               ├── type: app$Peg
    │   │   │               ├── impl: @primitives$[] with T = app$Peg, n = 2
    │   │   │               ├── target: pegs #334 : @primitives$ArrayRef[app$Peg, 2]
    │   │   │               └── args[0] > construct:
    │   │   │                   ├── type: @primitives$I64
    │   │   │                   ├── ctor: @primitives$I64
    │   │   │                   └── args[0]: 2 : @concepts$Int
    │   │   ├── body[5] > let:
    │   │   │   ├── local: read #337 : @primitives$ArrayRef[@primitives$I64, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[@primitives$I64, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.map with T = app$Peg, n = 2, R = @primitives$I64
    │   │   │       ├── args[0]: lent #335 : @primitives$ArrayRef[&app$Peg, 2]
    │   │   │       └── args[1] > lambda:
    │   │   │           ├── type: [@primitives$I64|app$Peg]
    │   │   │           ├── params[0]: peg #336 : app$Peg
    │   │   │           └── body[0] > return > field:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── target: peg #336 : app$Peg
    │   │   │               └── field: depth (slot 0)
    │   │   └── body[6] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   └── decls[315] > verb:
    │       ├── signature: @primitives$Unit counts(app$Loop) #404
    │       ├── params[0]: loop #338 : app$Loop
    │       ├── body[0] > let:
    │       │   ├── local: deepen #341 : [@primitives$Unit|this @primitives$I64, app$Loop] mut
    │       │   └── value > lambda:
    │       │       ├── type: [@primitives$Unit|this @primitives$I64, app$Loop] mut
    │       │       ├── params[0]: this #339 : @primitives$I64
    │       │       ├── params[1]: from #340 : app$Loop
    │       │       ├── body[0] > assign:
    │       │       │   ├── target: this #339 : @primitives$I64
    │       │       │   └── value > field:
    │       │       │       ├── type: @primitives$I64
    │       │       │       ├── target > field:
    │       │       │       │   ├── type: &app$Peg
    │       │       │       │   ├── target: from #340 : app$Loop
    │       │       │       │   └── field: peg (slot 0)
    │       │       │       └── field: depth (slot 0)
    │       │       └── body[1] > return > construct:
    │       │           ├── type: @primitives$Unit
    │       │           ├── ctor: @primitives$Unit
    │       │           └── args:
    │       ├── body[1] > let:
    │       │   ├── local: reset #343 : [@primitives$Unit|this @primitives$I64] mut
    │       │   └── value > lambda:
    │       │       ├── type: [@primitives$Unit|this @primitives$I64] mut
    │       │       ├── params[0]: this #342 : @primitives$I64
    │       │       ├── body[0] > assign:
    │       │       │   ├── target: this #342 : @primitives$I64
    │       │       │   └── value > construct:
    │       │       │       ├── type: @primitives$I64
    │       │       │       ├── ctor: @primitives$I64
    │       │       │       └── args[0]: 0 : @concepts$Int
    │       │       └── body[1] > return > construct:
    │       │           ├── type: @primitives$Unit
    │       │           ├── ctor: @primitives$Unit
    │       │           └── args:
    │       ├── body[2] > let:
    │       │   ├── local: count #344 : @primitives$I64
    │       │   └── value > construct:
    │       │       ├── type: @primitives$I64
    │       │       ├── ctor: @primitives$I64
    │       │       └── args[0]: 0 : @concepts$Int
    │       ├── body[3] > do > call_value:
    │       │   ├── type: @primitives$Unit
    │       │   ├── callee: deepen #341 : [@primitives$Unit|this @primitives$I64, app$Loop] mut
    │       │   ├── args[0]: count #344 : @primitives$I64
    │       │   └── args[1]: loop #338 : app$Loop
    │       ├── body[4] > do > call_value:
    │       │   ├── type: @primitives$Unit
    │       │   ├── callee: reset #343 : [@primitives$Unit|this @primitives$I64] mut
    │       │   └── args[0]: count #344 : @primitives$I64
    │       ├── body[5] > do > call:
    │       │   ├── type: @primitives$Unit
    │       │   ├── callee: @controlflow$run with T = @primitives$I64
    │       │   ├── args[0] > construct:
    │       │   │   ├── type: @primitives$I64
    │       │   │   ├── ctor: @primitives$I64
    │       │   │   └── args[0]: 1 : @concepts$Int
    │       │   ├── args[1] > block[0] > let:
    │       │   │   ├── local: near #345 : app$Peg
    │       │   │   └── value > construct:
    │       │   │       ├── type: app$Peg
    │       │   │       ├── ctor: Peg #400
    │       │   │       └── args[0] > construct:
    │       │   │           ├── type: @primitives$I64
    │       │   │           ├── ctor: @primitives$I64
    │       │   │           └── args[0]: 2 : @concepts$Int
    │       │   ├── args[1] > block[1] > let:
    │       │   │   ├── local: tie #346 : app$Loop
    │       │   │   └── value > construct:
    │       │   │       ├── type: app$Loop
    │       │   │       ├── ctor: Loop #402
    │       │   │       └── args[0]: near #345 : app$Peg
    │       │   └── args[1] > block[2] > do > call_value:
    │       │       ├── type: @primitives$Unit
    │       │       ├── callee: deepen #341 : [@primitives$Unit|this @primitives$I64, app$Loop] mut
    │       │       ├── args[0]: count #344 : @primitives$I64
    │       │       └── args[1]: tie #346 : app$Loop
    │       └── body[6] > return > construct:
    │           ├── type: @primitives$Unit
    │           ├── ctor: @primitives$Unit
    │           └── args:
    ├── packages[1] > package:
    │   ├── name: shapes
    │   ├── decls[0] > alias:
    │   │   ├── name: Float #405
    │   │   └── target: @primitives$F64
    │   ├── decls[1] > alias:
    │   │   ├── name: Unit #406
    │   │   └── target: @primitives$Unit
    │   ├── decls[2] > alias:
    │   │   ├── name: String #407
    │   │   └── target: @primitives$String
    │   ├── decls[3] > type:
    │   │   ├── name: Vec2 #408
    │   │   ├── kind: value
    │   │   ├── struct[0]: x : @primitives$F64
    │   │   └── struct[1]: y : @primitives$F64
    │   ├── decls[4] > verb:
    │   │   ├── signature: Vec2(@primitives$F64, @primitives$F64) #409
    │   │   ├── params[0]: x #347 : @primitives$F64
    │   │   ├── params[1]: y #348 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #347 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #348 : @primitives$F64
    │   ├── decls[5] > verb:
    │   │   ├── signature: Vec2.zero() #410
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
    │   │   ├── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #411
    │   │   ├── params[0]: x #351 : @primitives$F64
    │   │   ├── params[1]: y #352 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #351 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #352 : @primitives$F64
    │   ├── decls[7] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #412
    │   │   ├── params[0]: left #353 : shapes$Vec2
    │   │   ├── params[1]: right #354 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #409
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$add
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: left #353 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: right #354 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #353 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #354 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[8] > verb:
    │   │   ├── signature: shapes$Vec2 ~(shapes$Vec2) #413
    │   │   ├── params[0]: value #355 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #409
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$negate
    │   │       │   └── args[0] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: value #355 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$negate
    │   │           └── args[0] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: value #355 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[9] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #414
    │   │   ├── params[0]: left #356 : shapes$Vec2
    │   │   ├── params[1]: right #357 : @concepts$Float
    │   │   └── body[0] > return > op:
    │   │       ├── type: shapes$Vec2
    │   │       ├── op: +
    │   │       ├── impl: + #412
    │   │       ├── left: left #356 : shapes$Vec2
    │   │       └── right > construct:
    │   │           ├── type: shapes$Vec2
    │   │           ├── ctor: Vec2 #417
    │   │           └── args[0]: right #357 : @concepts$Float
    │   ├── decls[10] > verb:
    │   │   ├── signature: @primitives$F64 length(this shapes$Vec2) #415
    │   │   ├── params[0]: this #358 : shapes$Vec2
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$multiply
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: this #358 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: this #358 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$multiply
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: this #358 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: this #358 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[11] > verb:
    │   │   ├── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #416
    │   │   ├── params[0]: this #359 : shapes$Vec2
    │   │   ├── params[1]: by #360 : @primitives$F64
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #359 : shapes$Vec2
    │   │   │   │   └── field: x (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #359 : shapes$Vec2
    │   │   │       │   └── field: x (slot 0)
    │   │   │       └── args[1]: by #360 : @primitives$F64
    │   │   ├── body[1] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #359 : shapes$Vec2
    │   │   │   │   └── field: y (slot 1)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #359 : shapes$Vec2
    │   │   │       │   └── field: y (slot 1)
    │   │   │       └── args[1]: by #360 : @primitives$F64
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[12] > verb:
    │   │   ├── signature: implicit Vec2(@concepts$Float) #417
    │   │   ├── params[0]: value #361 : @concepts$Float
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value > construct:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── ctor: @primitives$F64
    │   │       │       └── args[0]: value #361 : @concepts$Float
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: value #361 : @concepts$Float
    │   ├── decls[13] > type:
    │   │   ├── name: Shape #418
    │   │   ├── kind: reference
    │   │   ├── variant[0]: circle : @primitives$F64
    │   │   ├── variant[1]: square : @primitives$F64
    │   │   └── variant[2]: point : shapes$Vec2
    │   ├── decls[14] > type:
    │   │   ├── name: Corner #419
    │   │   ├── kind: value
    │   │   ├── enum[0]: topLeft
    │   │   ├── enum[1]: topRight
    │   │   ├── enum[2]: bottomLeft
    │   │   └── enum[3]: bottomRight
    │   ├── decls[15] > enum_map:
    │   │   ├── map: shapes$Corner.label #420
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
    │   │   ├── name: Meters #421
    │   │   ├── kind: value
    │   │   └── struct[0]: _value : @primitives$F64
    │   ├── decls[17] > verb:
    │   │   ├── signature: Meters(@primitives$F64) #422
    │   │   ├── params[0]: value #362 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Meters
    │   │       └── fields[0] > field:
    │   │           ├── name: _value (slot 0)
    │   │           └── value: value #362 : @primitives$F64
    │   ├── decls[18] > verb:
    │   │   ├── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #423
    │   │   ├── params[0]: left #363 : shapes$Meters
    │   │   ├── params[1]: right #364 : shapes$Meters
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Meters
    │   │       ├── ctor: Meters #422
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #363 : shapes$Meters
    │   │           │   └── field: _value (slot 0)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #364 : shapes$Meters
    │   │               └── field: _value (slot 0)
    │   ├── decls[19] > verb:
    │   │   ├── signature: @primitives$F64 inFeet(shapes$Meters) #424
    │   │   ├── params[0]: distance #365 : shapes$Meters
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$multiply
    │   │       ├── args[0] > field:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── target: distance #365 : shapes$Meters
    │   │       │   └── field: _value (slot 0)
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 3.28 : @concepts$Float
    │   ├── decls[20] > verb:
    │   │   ├── signature: @primitives$F64 _half(@primitives$F64) #425
    │   │   ├── params[0]: value #366 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$divide
    │   │       ├── args[0]: value #366 : @primitives$F64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 2.0 : @concepts$Float
    │   ├── decls[21] > verb:
    │   │   ├── signature: @primitives$F64 area(&shapes$Shape) #426
    │   │   ├── params[0]: shape #367 : &shapes$Shape
    │   │   └── body[0] > return > match:
    │   │       ├── type: @primitives$F64
    │   │       ├── scrutinees[0]: shape #367 : &shapes$Shape
    │   │       ├── arms[0] > arm:
    │   │       │   ├── patterns[0]: r #368 : @primitives$F64 <- circle
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: @operators$multiply
    │   │       │       ├── args[0]: r #368 : @primitives$F64
    │   │       │       └── args[1]: r #368 : @primitives$F64
    │   │       ├── arms[1] > arm:
    │   │       │   ├── patterns[0]: s #369 : @primitives$F64 <- square
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: _half #425
    │   │       │       └── args[0] > call:
    │   │       │           ├── type: @primitives$F64
    │   │       │           ├── callee: @operators$add
    │   │       │           ├── args[0]: s #369 : @primitives$F64
    │   │       │           └── args[1]: s #369 : @primitives$F64
    │   │       └── arms[2] > arm:
    │   │           ├── patterns[0]: point
    │   │           └── body[0] > return > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: 0.0 : @concepts$Float
    │   ├── decls[22] > verb:
    │   │   ├── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #427
    │   │   └── body: checked per instance
    │   ├── decls[23] > verb:
    │   │   ├── signature: implicit @primitives$String(shapes$Vec2) #428
    │   │   ├── params[0]: v #370 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$String
    │   │       ├── ctor: @primitives$String
    │   │       └── args[0]: "vec2" : @concepts$String
    │   └── decls[24] > verb:
    │       ├── signature: @primitives$F64 heft(shapes$Vec2) #431
    │       ├── params[0]: of #371 : shapes$Vec2
    │       └── body[0] > return > field:
    │           ├── type: @primitives$F64
    │           ├── target: of #371 : shapes$Vec2
    │           └── field: x (slot 0)
    ├── instances[0] > instance:
    │   ├── of: pitchOf #16 with T = app$Lute
    │   ├── params[0]: x #596 : app$Lute
    │   └── body[0] > return: Lute.pitch #14 : @primitives$I64
    ├── instances[1] > instance:
    │   ├── of: volleyed #33 with T = app$Yeoman
    │   ├── params[0]: a #588 : app$Yeoman
    │   ├── body[0] > let:
    │   │   ├── local: b #589 : app$Fletched
    │   │   └── value > call:
    │   │       ├── type: app$Fletched
    │   │       ├── callee: nocked #32
    │   │       └── args[0]: a #588 : app$Yeoman
    │   ├── body[1] > let:
    │   │   ├── local: n #590 : @primitives$I64
    │   │   └── value > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: sharpness #26
    │   │       └── args[0]: b #589 : app$Fletched
    │   └── body[2] > return: n #590 : @primitives$I64
    ├── instances[2] > instance:
    │   ├── of: Butt #35 with T = app$Yeoman
    │   ├── params[0]: a #594 : app$Yeoman
    │   └── body[0] > return > init:
    │       ├── type: app$Butt[app$Yeoman]
    │       ├── fields[0] > field:
    │       │   ├── name: bolt (slot 0)
    │       │   └── value > call:
    │       │       ├── type: app$Fletched
    │       │       ├── callee: nocked #32
    │       │       └── args[0]: a #594 : app$Yeoman
    │       └── fields[1] > field:
    │           ├── name: count (slot 1)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 1 : @concepts$Int
    ├── instances[3] > instance:
    │   ├── of: quivered #36 with T = app$Yeoman
    │   ├── params[0]: b #592 : app$Butt[app$Yeoman]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: sharpness #26
    │       └── args[0] > field:
    │           ├── type: app$Fletched
    │           ├── target: b #592 : app$Butt[app$Yeoman]
    │           └── field: bolt (slot 0)
    ├── instances[4] > instance:
    │   ├── of: each #58 with T = app$Lamp
    │   ├── params[0]: values #582 : &@primitives$ListRef[^app$Lamp]
    │   ├── params[1]: body #583 : @concepts$Block[app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = app$Lamp
    │   │   │   └── args[0]: values #582 : &@primitives$ListRef[^app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #584 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = app$Lamp
    │   │           │   ├── target: values #582 : &@primitives$ListRef[^app$Lamp]
    │   │           │   └── args[0]: position #584 : @primitives$I64
    │   │           └── args[1]: body #583 : @concepts$Block[app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[5] > instance:
    │   ├── of: each #59 with T = app$Lamp
    │   ├── params[0]: values #579 : &@primitives$ListRef[&app$Lamp]
    │   ├── params[1]: body #580 : @concepts$Block[&app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = app$Lamp
    │   │   │   └── args[0]: values #579 : &@primitives$ListRef[&app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #581 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: &app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = app$Lamp
    │   │           │   ├── target: values #579 : &@primitives$ListRef[&app$Lamp]
    │   │           │   └── args[0]: position #581 : @primitives$I64
    │   │           └── args[1]: body #580 : @concepts$Block[&app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[6] > instance:
    │   ├── of: Crate #71 with T = @primitives$I64
    │   ├── params[0]: held #567 : ^@primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Crate[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #567 : @primitives$I64
    ├── instances[7] > instance:
    │   ├── of: Crate #71 with T = app$Gauge
    │   ├── params[0]: held #578 : ^app$Gauge
    │   └── body[0] > return > init:
    │       ├── type: app$Crate[app$Gauge]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #578 : app$Gauge
    ├── instances[8] > instance:
    │   ├── of: Slot #73 with T = @primitives$I64
    │   ├── params[0]: held #574 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Slot[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #574 : @primitives$I64
    ├── instances[9] > instance:
    │   ├── of: Pointer #75 with T = app$Gauge
    │   ├── params[0]: at #570 : &app$Gauge
    │   └── body[0] > return > init:
    │       ├── type: app$Pointer[app$Gauge]
    │       └── fields[0] > field:
    │           ├── name: at (slot 0)
    │           └── value: at #570 : &app$Gauge
    ├── instances[10] > instance:
    │   ├── of: packed #76 with T = @primitives$I64
    │   ├── params[0]: held #576 : ^@primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[@primitives$I64]
    │       ├── ctor: Crate #71 with T = @primitives$I64
    │       └── args[0]: held #576 : @primitives$I64
    ├── instances[11] > instance:
    │   ├── of: packed #76 with T = app$Gauge
    │   ├── params[0]: held #577 : ^app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[app$Gauge]
    │       ├── ctor: Crate #71 with T = app$Gauge
    │       └── args[0]: held #577 : app$Gauge
    ├── instances[12] > instance:
    │   ├── of: slotted #77 with T = @primitives$I64
    │   ├── params[0]: held #572 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Slot[@primitives$I64]
    │       ├── ctor: Slot #73 with T = @primitives$I64
    │       └── args[0]: held #572 : @primitives$I64
    ├── instances[13] > instance:
    │   ├── of: touched #78 with T = app$Gauge
    │   ├── params[0]: at #569 : &app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[14] > instance:
    │   ├── of: widened #79 with T = @primitives$I64
    │   ├── params[0]: held #565 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[@primitives$I64]
    │       ├── ctor: Crate #71 with T = @primitives$I64
    │       └── args[0]: held #565 : @primitives$I64
    ├── instances[15] > instance:
    │   ├── of: forwarded #80 with T = app$Gauge
    │   ├── params[0]: at #563 : &app$Gauge
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: touched #78 with T = app$Gauge
    │       └── args[0]: at #563 : &app$Gauge
    ├── instances[16] > instance:
    │   ├── of: anywhere #81 with T = app$Gauge
    │   ├── params[0]: at #560 : &app$Gauge
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: counted #82 with T = app$Gauge
    │       └── args[0]: at #560 : &app$Gauge
    ├── instances[17] > instance:
    │   ├── of: counted #82 with T = app$Gauge
    │   ├── params[0]: x #562 : app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[18] > instance:
    │   ├── of: weighed #83 with S = @primitives$I64
    │   ├── params[0]: this #557 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[19] > instance:
    │   ├── of: weighed #83 with S = app$Gauge
    │   ├── params[0]: this #558 : app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[20] > instance:
    │   ├── of: matched #95 with T = @concepts$Int
    │   ├── params[0]: a #542 : @concepts$Int
    │   ├── params[1]: b #543 : @concepts$Int
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Bool
    │       ├── callee: @concepts$equal
    │       ├── args[0]: a #542 : @concepts$Int
    │       └── args[1]: b #543 : @concepts$Int
    ├── instances[21] > instance:
    │   ├── of: matched #95 with T = app$Coin
    │   ├── params[0]: a #538 : app$Coin
    │   ├── params[1]: b #539 : app$Coin
    │   └── body[0] > return > coerce:
    │       ├── type: @primitives$Bool
    │       ├── ctor: @primitives$Bool #87
    │       └── value > op:
    │           ├── type: app$Verdict
    │           ├── op: ==
    │           ├── impl: == #90
    │           ├── left: a #538 : app$Coin
    │           └── right: b #539 : app$Coin
    ├── instances[22] > instance:
    │   ├── of: matched #95 with T = app$Dial
    │   ├── params[0]: a #546 : app$Dial
    │   ├── params[1]: b #547 : app$Dial
    │   └── body[0] > return > op:
    │       ├── type: @primitives$Bool
    │       ├── op: ==
    │       ├── impl: == #93
    │       ├── left: a #546 : app$Dial
    │       └── right: b #547 : app$Dial
    ├── instances[23] > instance:
    │   ├── of: matched #95 with T = app$Tab
    │   ├── params[0]: a #513 : app$Tab
    │   ├── params[1]: b #514 : app$Tab
    │   └── body[0] > return > coerce:
    │       ├── type: @primitives$Bool
    │       ├── ctor: @primitives$Bool #110 with T = @primitives$I64
    │       └── value > op:
    │           ├── type: app$Score[@primitives$I64]
    │           ├── op: ==
    │           ├── impl: == #113
    │           ├── left: a #513 : app$Tab
    │           └── right: b #514 : app$Tab
    ├── instances[24] > instance:
    │   ├── of: unmatched #96 with T = @concepts$String
    │   ├── params[0]: a #522 : @concepts$String
    │   ├── params[1]: b #523 : @concepts$String
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Bool
    │       ├── callee: @operators$not
    │       └── args[0] > call:
    │           ├── type: @primitives$Bool
    │           ├── callee: @concepts$equal
    │           ├── args[0]: a #522 : @concepts$String
    │           └── args[1]: b #523 : @concepts$String
    ├── instances[25] > instance:
    │   ├── of: unmatched #96 with T = app$Bag[app$Verdict]
    │   ├── params[0]: a #506 : app$Bag[app$Verdict]
    │   ├── params[1]: b #507 : app$Bag[app$Verdict]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Bool
    │       ├── callee: @operators$not
    │       └── args[0] > coerce:
    │           ├── type: @primitives$Bool
    │           ├── ctor: @primitives$Bool #87
    │           └── value > op:
    │               ├── type: app$Verdict
    │               ├── op: ==
    │               ├── impl: == #116 with T = app$Verdict
    │               ├── left: a #506 : app$Bag[app$Verdict]
    │               └── right: b #507 : app$Bag[app$Verdict]
    ├── instances[26] > instance:
    │   ├── of: unmatched #96 with T = app$Coin
    │   ├── params[0]: a #544 : app$Coin
    │   ├── params[1]: b #545 : app$Coin
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Bool
    │       ├── callee: @operators$not
    │       └── args[0] > coerce:
    │           ├── type: @primitives$Bool
    │           ├── ctor: @primitives$Bool #87
    │           └── value > op:
    │               ├── type: app$Verdict
    │               ├── op: ==
    │               ├── impl: == #90
    │               ├── left: a #544 : app$Coin
    │               └── right: b #545 : app$Coin
    ├── instances[27] > instance:
    │   ├── of: reversed #97 with T = app$Coin
    │   ├── params[0]: a #520 : app$Coin
    │   ├── params[1]: b #521 : app$Coin
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Bool
    │       ├── callee: @operators$not
    │       └── args[0] > coerce:
    │           ├── type: @primitives$Bool
    │           ├── ctor: @primitives$Bool #87
    │           └── value > op:
    │               ├── type: app$Verdict
    │               ├── op: ==
    │               ├── impl: == #90
    │               ├── left: a #520 : app$Coin
    │               └── right: b #521 : app$Coin
    ├── instances[28] > instance:
    │   ├── of: spanned #99 with T = @primitives$I64
    │   ├── params[0]: x #529 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[29] > instance:
    │   ├── of: spannedAgain #100 with T = @primitives$I64
    │   ├── params[0]: x #527 : @primitives$I64
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: spanned #99 with T = @primitives$I64
    │       └── args[0]: x #527 : @primitives$I64
    ├── instances[30] > instance:
    │   ├── of: spannedBack #101 with T = @primitives$I64
    │   ├── params[0]: x #525 : @primitives$I64
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: spannedAgain #100 with T = @primitives$I64
    │       └── args[0]: x #525 : @primitives$I64
    ├── instances[31] > instance:
    │   ├── of: equated #102 with T = @concepts$Int
    │   ├── params[0]: a #540 : @concepts$Int
    │   ├── params[1]: b #541 : @concepts$Int
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Bool
    │       ├── callee: matched #95 with T = @concepts$Int
    │       ├── args[0]: a #540 : @concepts$Int
    │       └── args[1]: b #541 : @concepts$Int
    ├── instances[32] > instance:
    │   ├── of: equated #102 with T = app$Coin
    │   ├── params[0]: a #536 : app$Coin
    │   ├── params[1]: b #537 : app$Coin
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Bool
    │       ├── callee: matched #95 with T = app$Coin
    │       ├── args[0]: a #536 : app$Coin
    │       └── args[1]: b #537 : app$Coin
    ├── instances[33] > instance:
    │   ├── of: equatedAgain #103 with T = app$Coin
    │   ├── params[0]: a #532 : app$Coin
    │   ├── params[1]: b #533 : app$Coin
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Bool
    │       ├── callee: equated #102 with T = app$Coin
    │       ├── args[0]: a #532 : app$Coin
    │       └── args[1]: b #533 : app$Coin
    ├── instances[34] > instance:
    │   ├── of: keyed #104 with K = @concepts$Int, V = app$Gauge
    │   ├── params[0]: values #555 : @concepts$Map[@concepts$Int, app$Gauge]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[35] > instance:
    │   ├── of: refKeyed #105 with K = @concepts$Int, V = app$Gauge
    │   ├── params[0]: values #553 : @concepts$Map[@concepts$Int, &app$Gauge]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: keyed #104 with K = @concepts$Int, V = app$Gauge
    │       └── args[0]: values #553 : @concepts$Map[@concepts$Int, &app$Gauge]
    ├── instances[36] > instance:
    │   ├── of: alike #106 with T = app$Coin
    │   ├── params[0]: a #550 : app$Coin
    │   ├── params[1]: b #551 : app$Coin
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Bool
    │       ├── callee: matched #95 with T = app$Coin
    │       ├── args[0]: a #550 : app$Coin
    │       └── args[1]: b #551 : app$Coin
    ├── instances[37] > instance:
    │   ├── of: Score #109 with T = @primitives$I64
    │   ├── params[0]: held #516 : @primitives$Bool
    │   ├── params[1]: tag #517 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Score[@primitives$I64]
    │       ├── fields[0] > field:
    │       │   ├── name: held (slot 0)
    │       │   └── value: held #516 : @primitives$Bool
    │       └── fields[1] > field:
    │           ├── name: tag (slot 1)
    │           └── value: tag #517 : @primitives$I64
    ├── instances[38] > instance:
    │   ├── of: @primitives$Bool #110 with T = @primitives$I64
    │   ├── params[0]: v #515 : app$Score[@primitives$I64]
    │   └── body[0] > return > field:
    │       ├── type: @primitives$Bool
    │       ├── target: v #515 : app$Score[@primitives$I64]
    │       └── field: held (slot 0)
    ├── instances[39] > instance:
    │   ├── of: Bag #115 with T = app$Verdict
    │   ├── params[0]: item #510 : app$Verdict
    │   └── body[0] > return > init:
    │       ├── type: app$Bag[app$Verdict]
    │       └── fields[0] > field:
    │           ├── name: item (slot 0)
    │           └── value: item #510 : app$Verdict
    ├── instances[40] > instance:
    │   ├── of: == #116 with T = app$Verdict
    │   ├── params[0]: left #508 : app$Bag[app$Verdict]
    │   ├── params[1]: right #509 : app$Bag[app$Verdict]
    │   └── body[0] > return > field:
    │       ├── type: app$Verdict
    │       ├── target: left #508 : app$Bag[app$Verdict]
    │       └── field: item (slot 0)
    ├── instances[41] > instance:
    │   ├── of: differ #122 with T = app$Till
    │   ├── params[0]: s #501 : app$Till
    │   ├── params[1]: a #502 : app$Coin
    │   ├── params[2]: b #503 : app$Coin
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Bool
    │       ├── callee: @operators$not
    │       └── args[0] > coerce:
    │           ├── type: @primitives$Bool
    │           ├── ctor: @primitives$Bool #87
    │           └── value > op:
    │               ├── type: app$Verdict
    │               ├── op: ==
    │               ├── impl: == #90
    │               ├── left: a #502 : app$Coin
    │               └── right: b #503 : app$Coin
    ├── instances[42] > instance:
    │   ├── of: Pocket #124 with T = app$Coin
    │   ├── params[0]: probe #497 : app$Coin
    │   └── body[0] > return > init:
    │       ├── type: app$Pocket[app$Coin]
    │       ├── fields[0] > field:
    │       │   ├── name: slots (slot 0)
    │       │   └── value > construct:
    │       │       ├── type: @primitives$Array[@primitives$I64, 2]
    │       │       ├── ctor: @primitives$Array with T = @primitives$I64, n = 2
    │       │       └── args[0] > array:
    │       │           ├── type: @concepts$Array[@primitives$I64, 2]
    │       │           ├── items[0] > construct:
    │       │           │   ├── type: @primitives$I64
    │       │           │   ├── ctor: @primitives$I64
    │       │           │   └── args[0]: 1 : @concepts$Int
    │       │           └── items[1] > construct:
    │       │               ├── type: @primitives$I64
    │       │               ├── ctor: @primitives$I64
    │       │               └── args[0]: 2 : @concepts$Int
    │       └── fields[1] > field:
    │           ├── name: probe (slot 1)
    │           └── value: probe #497 : app$Coin
    ├── instances[43] > instance:
    │   ├── of: [] #126 with T = app$Coin
    │   ├── params[0]: this #90 : app$Pocket[app$Coin]
    │   ├── params[1]: a #91 : app$Coin
    │   ├── params[2]: b #92 : app$Coin
    │   └── value > subscript:
    │       ├── type: @primitives$I64
    │       ├── impl: @primitives$[] with T = @primitives$I64, n = 2
    │       ├── target > field:
    │       │   ├── type: @primitives$Array[@primitives$I64, 2]
    │       │   ├── target: this #90 : app$Pocket[app$Coin]
    │       │   └── field: slots (slot 0)
    │       └── args[0] > call:
    │           ├── type: @primitives$I64
    │           ├── callee: pick #125
    │           └── args[0] > call:
    │               ├── type: @primitives$Bool
    │               ├── callee: @operators$not
    │               └── args[0] > coerce:
    │                   ├── type: @primitives$Bool
    │                   ├── ctor: @primitives$Bool #87
    │                   └── value > op:
    │                       ├── type: app$Verdict
    │                       ├── op: ==
    │                       ├── impl: == #90
    │                       ├── left: a #91 : app$Coin
    │                       └── right: b #92 : app$Coin
    ├── instances[44] > instance:
    │   ├── of: Vector #129 with T = @primitives$I64
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Vector[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: size (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[45] > instance:
    │   ├── of: pick #146 with T = @primitives$F64
    │   ├── params[0]: first #482 : @primitives$F64
    │   ├── params[1]: second #483 : @primitives$F64
    │   ├── params[2]: takeFirst #484 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #485 : @primitives$F64
    │   │   └── value: second #483 : @primitives$F64
    │   ├── body[1] > let:
    │   │   ├── local: ran #486 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #139
    │   │       ├── args[0]: takeFirst #484 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #485 : @primitives$F64
    │   │           └── value: first #482 : @primitives$F64
    │   └── body[2] > return: chosen #485 : @primitives$F64
    ├── instances[46] > instance:
    │   ├── of: pick #146 with T = @primitives$I64
    │   ├── params[0]: first #487 : @primitives$I64
    │   ├── params[1]: second #488 : @primitives$I64
    │   ├── params[2]: takeFirst #489 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #490 : @primitives$I64
    │   │   └── value: second #488 : @primitives$I64
    │   ├── body[1] > let:
    │   │   ├── local: ran #491 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #139
    │   │       ├── args[0]: takeFirst #489 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #490 : @primitives$I64
    │   │           └── value: first #487 : @primitives$I64
    │   └── body[2] > return: chosen #490 : @primitives$I64
    ├── instances[47] > instance:
    │   ├── of: Pair #148 with T = @primitives$F64
    │   ├── params[0]: left #492 : @primitives$F64
    │   ├── params[1]: right #493 : @primitives$F64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$F64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #492 : @primitives$F64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #493 : @primitives$F64
    ├── instances[48] > instance:
    │   ├── of: Pair #148 with T = @primitives$I64
    │   ├── params[0]: left #494 : @primitives$I64
    │   ├── params[1]: right #495 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$I64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #494 : @primitives$I64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #495 : @primitives$I64
    ├── instances[49] > instance:
    │   ├── of: leftHalf #149 with T = @primitives$F64
    │   ├── params[0]: pair #480 : app$Pair[@primitives$F64]
    │   └── body[0] > return > field:
    │       ├── type: @primitives$F64
    │       ├── target: pair #480 : app$Pair[@primitives$F64]
    │       └── field: left (slot 0)
    ├── instances[50] > instance:
    │   ├── of: leftHalf #149 with T = @primitives$I64
    │   ├── params[0]: pair #481 : app$Pair[@primitives$I64]
    │   └── body[0] > return > field:
    │       ├── type: @primitives$I64
    │       ├── target: pair #481 : app$Pair[@primitives$I64]
    │       └── field: left (slot 0)
    ├── instances[51] > instance:
    │   ├── of: elementCount #150 with T = @primitives$I64, n = 3
    │   ├── params[0]: values #479 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[52] > instance:
    │   ├── of: measured #151 with n = 3
    │   ├── params[0]: values #477 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[53] > instance:
    │   ├── of: relayed #152 with n = 3
    │   ├── params[0]: values #473 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: measured #151 with n = 3
    │       ├── args[0]: values #473 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: n = 3 : @concepts$Int
    ├── instances[54] > instance:
    │   ├── of: forwarded #153 with count = 3
    │   ├── params[0]: values #472 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: relayed #152 with n = 3
    │       ├── args[0]: values #472 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: count = 3 : @concepts$Int
    ├── instances[55] > instance:
    │   ├── of: sizedLike #154 with n = 3
    │   ├── params[0]: values #474 : @primitives$Array[@primitives$I64, 3]
    │   ├── body[0] > let:
    │   │   ├── local: measure #476 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │   └── value > lambda:
    │   │       ├── type: [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │       ├── params[0]: held #475 : @primitives$Array[@primitives$I64, 3]
    │   │       └── body[0] > return > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: n = 3 : @concepts$Int
    │   └── body[1] > return > call_value:
    │       ├── type: @primitives$I64
    │       ├── callee: measure #476 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │       └── args[0]: values #474 : @primitives$Array[@primitives$I64, 3]
    ├── instances[56] > instance:
    │   ├── of: Holder #163 with T = @primitives$I64
    │   ├── params[0]: item #471 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Holder[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: item (slot 0)
    │           └── value: item #471 : @primitives$I64
    ├── instances[57] > instance:
    │   ├── of: relayed #164 with T = @primitives$I64
    │   ├── params[0]: seed #469 : ^@primitives$I64
    │   ├── body[0] > let:
    │   │   ├── local: kept #470 : @primitives$I64
    │   │   └── value: seed #469 : @primitives$I64
    │   └── body[1] > return: kept #470 : @primitives$I64
    ├── instances[58] > instance:
    │   ├── of: relayed #164 with T = shapes$Shape
    │   ├── params[0]: seed #467 : ^shapes$Shape
    │   ├── body[0] > let:
    │   │   ├── local: kept #468 : ^shapes$Shape
    │   │   └── value: seed #467 : shapes$Shape
    │   └── body[1] > return: kept #468 : shapes$Shape
    ├── instances[59] > instance:
    │   ├── of: zeroed #165 with T = app$Grain
    │   ├── params[0]: like #463 : app$Grain
    │   ├── body[0] > let:
    │   │   ├── local: made #464 : app$Grain
    │   │   └── value > construct:
    │   │       ├── type: app$Grain
    │   │       ├── ctor: Grain #179
    │   │       └── args[0]: 0 : @concepts$Int
    │   └── body[1] > return: made #464 : app$Grain
    ├── instances[60] > instance:
    │   ├── of: Pair.zeros #180 with T = app$Grain
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[app$Grain]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value > construct:
    │       │       ├── type: app$Grain
    │       │       ├── ctor: Grain #179
    │       │       └── args[0]: 0 : @concepts$Int
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value > construct:
    │               ├── type: app$Grain
    │               ├── ctor: Grain #179
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[61] > instance:
    │   ├── of: Rack #184 with T = @primitives$I64
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Rack[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: duos (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[^app$Duo[@primitives$I64]]
    │               ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │               └── args[0]: type ^app$Duo[@primitives$I64] : Type
    ├── instances[62] > instance:
    │   ├── of: Tally #185 with T = @primitives$Array[@primitives$I64, 4], n = 4
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[@primitives$Array[@primitives$I64, 4], 4]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[63] > instance:
    │   ├── of: Tally #185 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[64] > instance:
    │   ├── of: Tally #185 with T = [@primitives$I64|@primitives$F64], n = 1
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[[@primitives$I64|@primitives$F64], 1]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[65] > instance:
    │   ├── of: Tally #185 with T = app$Duo[&shapes$Shape], n = 3
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[app$Duo[&shapes$Shape], 3]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[66] > instance:
    │   ├── of: Tally #186 with T = shapes$Shape, n = 2
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[&shapes$Shape, 2]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[67] > instance:
    │   ├── of: Grid #188 with T = @primitives$I64, n = 4
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Grid[@primitives$I64, 4]
    │       └── fields[0] > field:
    │           ├── name: rows (slot 0)
    │           └── value > construct:
    │               ├── type: app$Tally[@primitives$Array[@primitives$I64, 4], 4]
    │               ├── ctor: Tally #185 with T = @primitives$Array[@primitives$I64, 4], n = 4
    │               ├── args[0]: type @primitives$Array[@primitives$I64, 4] : Type
    │               └── args[1]: n = 4 : @concepts$Int
    ├── instances[68] > instance:
    │   ├── of: emptyOf #190 with T = [@primitives$I64|@primitives$F64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │       ├── ctor: @primitives$ListRef with T = [@primitives$I64|@primitives$F64]
    │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    ├── instances[69] > instance:
    │   ├── of: emptyOf #191 with T = app$Duo[&shapes$Shape]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[^app$Duo[&shapes$Shape]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[&shapes$Shape]
    │       └── args[0]: type ^app$Duo[&shapes$Shape] : Type
    ├── instances[70] > instance:
    │   ├── of: emptyOf #191 with T = app$Duo[@primitives$I64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[^app$Duo[@primitives$I64]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │       └── args[0]: type ^app$Duo[@primitives$I64] : Type
    ├── instances[71] > instance:
    │   ├── of: zeroOf #192 with T = app$Grain
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: app$Grain
    │       ├── ctor: Grain #179
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[72] > instance:
    │   ├── of: sized #193 with T = app$Duo[@primitives$F64]
    │   ├── params[0]: this #457 : @primitives$I64
    │   └── body[0] > return: this #457 : @primitives$I64
    ├── instances[73] > instance:
    │   ├── of: sized #194 with T = shapes$Shape
    │   ├── params[0]: this #460 : @primitives$I64
    │   └── body[0] > return: this #460 : @primitives$I64
    ├── instances[74] > instance:
    │   ├── of: bump #195 with T = app$Duo[@primitives$I64]
    │   ├── params[0]: this #459 : @primitives$I64
    │   ├── body[0] > assign:
    │   │   ├── target: this #459 : @primitives$I64
    │   │   └── value > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0]: this #459 : @primitives$I64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 1 : @concepts$Int
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[75] > instance:
    │   ├── of: spin #201 with T = @primitives$I64
    │   ├── params[0]: n #452 : @primitives$I64
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: spin #201 with T = @primitives$I64
    │       ├── args[0]: type @primitives$I64 : Type
    │       └── args[1]: n #452 : @primitives$I64
    ├── instances[76] > instance:
    │   ├── of: markOf #210 with T = app$Mark
    │   ├── params[0]: value #451 : app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[77] > instance:
    │   ├── of: keptOf #211 with T = app$Mark
    │   ├── params[0]: value #449 : &app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[78] > instance:
    │   ├── of: modeNamed #212 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[79] > instance:
    │   ├── of: modeNamed #213 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[80] > instance:
    │   ├── of: modeNamed #214 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 3 : @concepts$Int
    ├── instances[81] > instance:
    │   ├── of: storedBy #217 with T = @primitives$I64
    │   ├── params[0]: value #447 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[82] > instance:
    │   ├── of: storedBy #218 with T = app$Mark
    │   ├── params[0]: value #445 : ^app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[83] > instance:
    │   ├── of: listed #220 with T = app$Mark
    │   ├── params[0]: values #443 : &@primitives$ListRef[^app$Mark]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 3 : @concepts$Int
    ├── instances[84] > instance:
    │   ├── of: listed #221 with T = app$Mark
    │   ├── params[0]: values #441 : &@primitives$ListRef[&app$Mark]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[85] > instance:
    │   ├── of: Armory #226 with T = app$Arrow
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Armory[app$Arrow]
    │       └── fields[0] > field:
    │           ├── name: racks (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[^app$Arrow]
    │               ├── ctor: @primitives$ListRef with T = app$Arrow
    │               └── args[0]: type ^app$Arrow : Type
    ├── instances[86] > instance:
    │   ├── of: Armory #227 with T = app$Arrow
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Armory[&app$Arrow]
    │       └── fields[0] > field:
    │           ├── name: racks (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[&app$Arrow]
    │               ├── ctor: @primitives$ListRef with T = app$Arrow
    │               └── args[0]: type &app$Arrow : Type
    ├── instances[87] > instance:
    │   ├── of: tallied #236 with T = @primitives$I64
    │   ├── params[0]: values #439 : &@primitives$ListRef[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = @primitives$I64
    │       └── args[0]: values #439 : &@primitives$ListRef[@primitives$I64]
    ├── instances[88] > instance:
    │   ├── of: tallied #237 with T = app$Arrow
    │   ├── params[0]: values #438 : &@primitives$ListRef[^app$Arrow]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = app$Arrow
    │       └── args[0]: values #438 : &@primitives$ListRef[^app$Arrow]
    ├── instances[89] > instance:
    │   ├── of: tallied #238 with T = app$Arrow
    │   ├── params[0]: values #437 : &@primitives$ListRef[&app$Arrow]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = app$Arrow
    │       └── args[0]: values #437 : &@primitives$ListRef[&app$Arrow]
    ├── instances[90] > instance:
    │   ├── of: volley #245 with T = app$Bow
    │   ├── params[0]: this #436 : app$Bow
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: fire #244
    │   │   └── args[0]: this #436 : app$Bow
    │   ├── body[1] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: fire #244
    │   │   └── args[0]: this #436 : app$Bow
    │   └── body[2] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[91] > instance:
    │   ├── of: merged #255 with T = app$Scoreboard
    │   ├── params[0]: x #432 : app$Scoreboard
    │   └── body[0] > return > op:
    │       ├── type: app$Scoreboard
    │       ├── op: +
    │       ├── impl: + #254
    │       ├── left: x #432 : app$Scoreboard
    │       └── right: x #432 : app$Scoreboard
    ├── instances[92] > instance:
    │   ├── of: salvo #257 with T = app$Bow
    │   ├── params[0]: this #434 : app$Bow
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: volley #245 with T = app$Bow
    │   │   └── args[0]: this #434 : app$Bow
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[93] > instance:
    │   ├── of: Medal #261 with T = @primitives$I64
    │   ├── params[0]: held #430 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Medal[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #430 : @primitives$I64
    ├── instances[94] > instance:
    │   ├── of: shine #262 with T = @primitives$I64
    │   ├── params[0]: this #429 : app$Medal[@primitives$I64]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[95] > instance:
    │   ├── of: buffed #263 with T = app$Medal[@primitives$I64]
    │   ├── params[0]: x #428 : app$Medal[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: shine #262 with T = @primitives$I64
    │       └── args[0]: x #428 : app$Medal[@primitives$I64]
    ├── instances[96] > instance:
    │   ├── of: hunt #273 with U = app$Stag
    │   ├── params[0]: this #425 : app$Longbow
    │   ├── params[1]: target #426 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: spotted #270
    │       └── args[0]: target #426 : app$Stag
    ├── instances[97] > instance:
    │   ├── of: volleyAt #274 with T = app$Javelin, U = app$Stag
    │   ├── params[0]: this #415 : app$Javelin
    │   ├── params[1]: at #416 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: hunt #278 with U = app$Stag
    │       ├── args[0]: this #415 : app$Javelin
    │       └── args[1]: at #416 : app$Stag
    ├── instances[98] > instance:
    │   ├── of: volleyAt #274 with T = app$Longbow, U = app$Stag
    │   ├── params[0]: this #421 : app$Longbow
    │   ├── params[1]: at #422 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: hunt #273 with U = app$Stag
    │       ├── args[0]: this #421 : app$Longbow
    │       └── args[1]: at #422 : app$Stag
    ├── instances[99] > instance:
    │   ├── of: hunt #278 with U = app$Stag
    │   ├── params[0]: this #419 : app$Javelin
    │   ├── params[1]: target #420 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: spotted #270
    │       └── args[0]: target #420 : app$Stag
    ├── instances[100] > instance:
    │   ├── of: measured #284 with T = app$Ruler
    │   ├── params[0]: x #412 : app$Ruler
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[101] > instance:
    │   ├── of: fromZero #289 with T = app$Counted
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: app$Counted
    │       ├── ctor: Counted #288
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[102] > instance:
    │   ├── of: lodged #295 with T = app$Inn
    │   ├── params[0]: x #410 : app$Inn
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[103] > instance:
    │   ├── of: capOf #299 with T = app$Inn
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: Inn.cap #298
    │       └── args:
    ├── instances[104] > instance:
    │   ├── of: slashed #311 with T = app$Saber
    │   ├── params[0]: b #408 : app$Saber
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[105] > instance:
    │   ├── of: buffedUp #319 with T = app$Brooch
    │   ├── params[0]: x #406 : app$Brooch
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[106] > instance:
    │   ├── of: glazed #320 with T = app$Brooch
    │   ├── params[0]: x #404 : app$Brooch
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: burnish #326
    │   │   └── args[0]: x #404 : app$Brooch
    │   ├── body[1] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: rub #327
    │   │   ├── args[0]: x #404 : app$Brooch
    │   │   └── args[1] > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 2 : @concepts$Int
    │   ├── body[2] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: buffedUp #319 with T = app$Brooch
    │   │   └── args[0]: x #404 : app$Brooch
    │   └── body[3] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[107] > instance:
    │   ├── of: varnished #323 with T = app$Brooch
    │   ├── params[0]: x #402 : app$Brooch
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: burnish #326
    │   │   └── args[0]: x #402 : app$Brooch
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[108] > instance:
    │   ├── of: combed #332 with T = app$Plank
    │   ├── params[0]: x #400 : app$Plank
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: sand #343
    │   │   ├── args[0]: x #400 : app$Plank
    │   │   └── args[1] > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 80 : @concepts$Int
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[109] > instance:
    │   ├── of: grained #333 with T = app$Plank
    │   ├── params[0]: x #398 : app$Plank
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: combed #332 with T = app$Plank
    │       └── args[0]: x #398 : app$Plank
    ├── instances[110] > instance:
    │   ├── of: stockedUp #352 with T = app$Larder
    │   ├── params[0]: x #396 : app$Larder
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[111] > instance:
    │   ├── of: takenIn #380 with T = @primitives$I64
    │   ├── params[0]: value #393 : ^@primitives$I64
    │   ├── body[0] > let:
    │   │   ├── local: moved #394 : @primitives$I64
    │   │   └── value: value #393 : @primitives$I64
    │   └── body[1] > return: moved #394 : @primitives$I64
    ├── instances[112] > instance:
    │   ├── of: takenIn #380 with T = app$Coffer
    │   ├── params[0]: value #391 : ^app$Coffer
    │   ├── body[0] > let:
    │   │   ├── local: moved #392 : ^app$Coffer
    │   │   └── value: value #391 : app$Coffer
    │   └── body[1] > return: moved #392 : app$Coffer
    ├── instances[113] > instance:
    │   ├── of: takenOwner #381 with T = app$Coffer
    │   ├── params[0]: value #388 : ^app$Coffer
    │   └── body[0] > return: value #388 : app$Coffer
    ├── instances[114] > instance:
    │   ├── of: takenEach #382 with T = @primitives$I64, n = 2
    │   ├── params[0]: values #387 : @concepts$Array[^@primitives$I64, 2]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[115] > instance:
    │   ├── of: takenEach #382 with T = app$Coffer, n = 1
    │   ├── params[0]: values #386 : @concepts$Array[^app$Coffer, 1]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[116] > instance:
    │   ├── of: takenMade #383 with T = @primitives$I64
    │   ├── params[0]: make #384 : [^@primitives$I64|@primitives$I64]
    │   └── body[0] > return > call_value:
    │       ├── type: @primitives$I64
    │       ├── callee: make #384 : [^@primitives$I64|@primitives$I64]
    │       └── args[0] > construct:
    │           ├── type: @primitives$I64
    │           ├── ctor: @primitives$I64
    │           └── args[0]: 1 : @concepts$Int
    ├── instances[117] > instance:
    │   ├── of: takenMade #383 with T = app$Coffer
    │   ├── params[0]: make #383 : [^app$Coffer|@primitives$I64]
    │   └── body[0] > return > call_value:
    │       ├── type: app$Coffer
    │       ├── callee: make #383 : [^app$Coffer|@primitives$I64]
    │       └── args[0] > construct:
    │           ├── type: @primitives$I64
    │           ├── ctor: @primitives$I64
    │           └── args[0]: 1 : @concepts$Int
    ├── instances[118] > instance:
    │   ├── of: takenOn #384 with T = @primitives$I64
    │   ├── params[0]: value #381 : @primitives$I64
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: takenIn #380 with T = @primitives$I64
    │       └── args[0]: value #381 : @primitives$I64
    ├── instances[119] > instance:
    │   ├── of: looted #393 with T = app$Attic
    │   ├── params[0]: vault #375 : app$Attic
    │   ├── params[1]: loot #376 : ^app$Coffer
    │   ├── body[0] > let:
    │   │   ├── local: carried #377 : ^app$Coffer
    │   │   └── value: loot #376 : app$Coffer
    │   └── body[1] > return: carried #377 : app$Coffer
    ├── instances[120] > instance:
    │   ├── of: looted #393 with T = app$Cellar
    │   ├── params[0]: vault #378 : app$Cellar
    │   ├── params[1]: loot #379 : ^@primitives$I64
    │   ├── body[0] > let:
    │   │   ├── local: carried #380 : @primitives$I64
    │   │   └── value: loot #379 : @primitives$I64
    │   └── body[1] > return: carried #380 : @primitives$I64
    └── instances[121] > instance:
        ├── of: drive #427 with S = app$Steps
        ├── params[0]: this #453 : app$Steps
        ├── params[1]: step #454 : [@primitives$Bool|this app$Steps] mut
        ├── body[0] > do > call:
        │   ├── type: @primitives$Unit
        │   ├── callee: @controlflow$work with S = app$Steps, R = @primitives$Bool
        │   ├── args[0]: this #453 : app$Steps
        │   ├── args[1]: step #454 : [@primitives$Bool|this app$Steps] mut
        │   └── args[2] > lambda:
        │       ├── type: [@primitives$Bool|@primitives$Bool]
        │       ├── params[0]: result #455 : @primitives$Bool
        │       └── body[0] > return: result #455 : @primitives$Bool
        └── body[1] > return > construct:
            ├── type: @primitives$Unit
            ├── ctor: @primitives$Unit
            └── args:
