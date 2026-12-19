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
    │   │   │   ├── callee: times #347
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
    │   │   │   ├── callee: times #347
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
    │   │   │   ├── callee: times #347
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
    │   │   └── body[11] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[62] > type:
    │   │   ├── name: Verdict #85
    │   │   ├── kind: value
    │   │   └── struct[0]: held : @primitives$Bool
    │   ├── decls[63] > verb:
    │   │   ├── signature: implicit Verdict(@primitives$Bool) #86
    │   │   ├── params[0]: held #47 : @primitives$Bool
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Verdict
    │   │       └── fields[0] > field:
    │   │           ├── name: held (slot 0)
    │   │           └── value: held #47 : @primitives$Bool
    │   ├── decls[64] > verb:
    │   │   ├── signature: implicit @primitives$Bool(app$Verdict) #87
    │   │   ├── params[0]: v #48 : app$Verdict
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$Bool
    │   │       ├── target: v #48 : app$Verdict
    │   │       └── field: held (slot 0)
    │   ├── decls[65] > type:
    │   │   ├── name: Coin #88
    │   │   ├── kind: value
    │   │   └── struct[0]: face : @primitives$I64
    │   ├── decls[66] > verb:
    │   │   ├── signature: Coin(@primitives$I64) #89
    │   │   ├── params[0]: face #49 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Coin
    │   │       └── fields[0] > field:
    │   │           ├── name: face (slot 0)
    │   │           └── value: face #49 : @primitives$I64
    │   ├── decls[67] > verb:
    │   │   ├── signature: app$Verdict ==(app$Coin, app$Coin) #90
    │   │   ├── params[0]: left #50 : app$Coin
    │   │   ├── params[1]: right #51 : app$Coin
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Verdict
    │   │       ├── ctor: Verdict #86
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$Bool
    │   │           ├── callee: @operators$equal
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$I64
    │   │           │   ├── target: left #50 : app$Coin
    │   │           │   └── field: face (slot 0)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$I64
    │   │               ├── target: right #51 : app$Coin
    │   │               └── field: face (slot 0)
    │   ├── decls[68] > type:
    │   │   ├── name: Dial #91
    │   │   ├── kind: value
    │   │   └── struct[0]: notch : @primitives$I64
    │   ├── decls[69] > verb:
    │   │   ├── signature: Dial(@primitives$I64) #92
    │   │   ├── params[0]: notch #52 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Dial
    │   │       └── fields[0] > field:
    │   │           ├── name: notch (slot 0)
    │   │           └── value: notch #52 : @primitives$I64
    │   ├── decls[70] > verb:
    │   │   ├── signature: @primitives$Bool ==(app$Dial, app$Dial) #93
    │   │   ├── params[0]: left #53 : app$Dial
    │   │   ├── params[1]: right #54 : app$Dial
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: @operators$equal
    │   │       ├── args[0] > field:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── target: left #53 : app$Dial
    │   │       │   └── field: notch (slot 0)
    │   │       └── args[1] > field:
    │   │           ├── type: @primitives$I64
    │   │           ├── target: right #54 : app$Dial
    │   │           └── field: notch (slot 0)
    │   ├── decls[71] > verb:
    │   │   ├── signature: @primitives$Bool <(app$Dial, app$Dial) #94
    │   │   ├── params[0]: left #55 : app$Dial
    │   │   ├── params[1]: right #56 : app$Dial
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: @operators$lessThan
    │   │       ├── args[0] > field:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── target: left #55 : app$Dial
    │   │       │   └── field: notch (slot 0)
    │   │       └── args[1] > field:
    │   │           ├── type: @primitives$I64
    │   │           ├── target: right #56 : app$Dial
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
    │   │   ├── signature: @primitives$Bool alike(T, T) #99
    │   │   └── body: checked per instance
    │   ├── decls[76] > verb:
    │   │   ├── signature: @primitives$Unit compared() #100
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: coins #57 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: alike #99 with T = app$Coin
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
    │   │   │   ├── local: dials #58 : @primitives$Bool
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
    │   │   │   ├── local: apart #59 : @primitives$Bool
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
    │   │   │   ├── local: ones #60 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @concepts$equal
    │   │   │       ├── args[0]: 1 : @concepts$Int
    │   │   │       └── args[1]: 01 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: halves #61 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$not
    │   │   │       └── args[0] > call:
    │   │   │           ├── type: @primitives$Bool
    │   │   │           ├── callee: @concepts$equal
    │   │   │           ├── args[0]: 0.5 : @concepts$Float
    │   │   │           └── args[1]: 0.50 : @concepts$Float
    │   │   ├── body[5] > let:
    │   │   │   ├── local: texts #62 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @concepts$equal
    │   │   │       ├── args[0]: "a" : @concepts$String
    │   │   │       └── args[1]: "b" : @concepts$String
    │   │   ├── body[6] > let:
    │   │   │   ├── local: literals #63 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: matched #95 with T = @concepts$Int
    │   │   │       ├── args[0]: 1 : @concepts$Int
    │   │   │       └── args[1]: 2 : @concepts$Int
    │   │   ├── body[7] > let:
    │   │   │   ├── local: strings #64 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: unmatched #96 with T = @concepts$String
    │   │   │       ├── args[0]: "a" : @concepts$String
    │   │   │       └── args[1]: "b" : @concepts$String
    │   │   ├── body[8] > let:
    │   │   │   ├── local: flipped #65 : @primitives$Bool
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
    │   │   ├── body[9] > let:
    │   │   │   ├── local: raw #66 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @concepts$equal
    │   │   │       ├── args[0]: 1 : @concepts$Int
    │   │   │       └── args[1]: 2 : @concepts$Int
    │   │   ├── body[10] > let:
    │   │   │   ├── local: unraw #67 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$not
    │   │   │       └── args[0]: raw #66 : @primitives$Bool
    │   │   ├── body[11] > let:
    │   │   │   ├── local: negated #68 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$not
    │   │   │       └── args[0] > call:
    │   │   │           ├── type: @primitives$Bool
    │   │   │           ├── callee: @concepts$equal
    │   │   │           ├── args[0]: 1 : @concepts$Int
    │   │   │           └── args[1]: 2 : @concepts$Int
    │   │   ├── body[12] > let:
    │   │   │   ├── local: turned #69 : @primitives$Bool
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
    │   │   ├── body[13] > let:
    │   │   │   ├── local: below #70 : @primitives$Bool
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
    │   │   ├── body[14] > let:
    │   │   │   ├── local: above #71 : @primitives$Bool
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
    │   │   └── body[15] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[77] > type:
    │   │   ├── name: Score #101
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: held : @primitives$Bool
    │   │   └── struct[1]: tag : T
    │   ├── decls[78] > verb:
    │   │   ├── signature: Score(@primitives$Bool, T) #102
    │   │   └── body: checked per instance
    │   ├── decls[79] > verb:
    │   │   ├── signature: implicit @primitives$Bool(app$Score[T]) #103
    │   │   └── body: checked per instance
    │   ├── decls[80] > type:
    │   │   ├── name: Tab #104
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[81] > verb:
    │   │   ├── signature: Tab(@primitives$I64) #105
    │   │   ├── params[0]: n #72 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Tab
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value: n #72 : @primitives$I64
    │   ├── decls[82] > verb:
    │   │   ├── signature: app$Score[@primitives$I64] ==(app$Tab, app$Tab) #106
    │   │   ├── params[0]: left #73 : app$Tab
    │   │   ├── params[1]: right #74 : app$Tab
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Score[@primitives$I64]
    │   │       ├── ctor: Score #102 with T = @primitives$I64
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$Bool
    │   │       │   ├── callee: @operators$equal
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$I64
    │   │       │   │   ├── target: left #73 : app$Tab
    │   │       │   │   └── field: n (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$I64
    │   │       │       ├── target: right #74 : app$Tab
    │   │       │       └── field: n (slot 0)
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 0 : @concepts$Int
    │   ├── decls[83] > type:
    │   │   ├── name: Bag #107
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: item : T
    │   ├── decls[84] > verb:
    │   │   ├── signature: Bag(T) #108
    │   │   └── body: checked per instance
    │   ├── decls[85] > verb:
    │   │   ├── signature: T ==(app$Bag[T], app$Bag[T]) #109
    │   │   └── body: checked per instance
    │   ├── decls[86] > type:
    │   │   ├── name: Till #112
    │   │   ├── kind: value
    │   │   └── struct[0]: coin : app$Coin
    │   ├── decls[87] > verb:
    │   │   ├── signature: Till(app$Coin) #113
    │   │   ├── params[0]: coin #75 : app$Coin
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Till
    │   │       └── fields[0] > field:
    │   │           ├── name: coin (slot 0)
    │   │           └── value: coin #75 : app$Coin
    │   ├── decls[88] > alias:
    │   │   ├── name: Till.Item #114
    │   │   └── target: app$Coin
    │   ├── decls[89] > verb:
    │   │   ├── signature: @primitives$Bool differ(T, T.Item, T.Item) #115
    │   │   └── body: checked per instance
    │   ├── decls[90] > type:
    │   │   ├── name: Pocket #116
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: slots : @primitives$Array[@primitives$I64, 2]
    │   │   └── struct[1]: probe : T
    │   ├── decls[91] > verb:
    │   │   ├── signature: Pocket(T) #117
    │   │   └── body: checked per instance
    │   ├── decls[92] > verb:
    │   │   ├── signature: @primitives$I64 pick(@primitives$Bool) #118
    │   │   ├── params[0]: moved #76 : @primitives$Bool
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 1 : @concepts$Int
    │   ├── decls[93] > subscript:
    │   │   ├── signature: (this app$Pocket[T])[T, T] #119
    │   │   └── body: checked per instance
    │   ├── decls[94] > verb:
    │   │   ├── signature: @primitives$Unit scored() #120
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: tabs #77 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: matched #95 with T = app$Tab
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: app$Tab
    │   │   │       │   ├── ctor: Tab #105
    │   │   │       │   └── args[0] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: app$Tab
    │   │   │           ├── ctor: Tab #105
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: bags #78 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: unmatched #96 with T = app$Bag[app$Verdict]
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: app$Bag[app$Verdict]
    │   │   │       │   ├── ctor: Bag #108 with T = app$Verdict
    │   │   │       │   └── args[0] > construct:
    │   │   │       │       ├── type: app$Verdict
    │   │   │       │       ├── ctor: Verdict #86
    │   │   │       │       └── args[0]: true : @primitives$Bool
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: app$Bag[app$Verdict]
    │   │   │           ├── ctor: Bag #108 with T = app$Verdict
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: app$Verdict
    │   │   │               ├── ctor: Verdict #86
    │   │   │               └── args[0]: false : @primitives$Bool
    │   │   ├── body[2] > let:
    │   │   │   ├── local: tills #79 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: differ #115 with T = app$Till
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: app$Till
    │   │   │       │   ├── ctor: Till #113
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
    │   │   │   ├── local: pocket #80 : app$Pocket[app$Coin]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pocket[app$Coin]
    │   │   │       ├── ctor: Pocket #117 with T = app$Coin
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Coin
    │   │   │           ├── ctor: Coin #89
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: picked #87 : @primitives$I64
    │   │   │   └── value > subscript:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── impl: [] #119 with T = app$Coin
    │   │   │       ├── target: pocket #80 : app$Pocket[app$Coin]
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
    │   ├── decls[95] > alias:
    │   │   ├── name: Int #121
    │   │   └── target: @primitives$I64
    │   ├── decls[96] > alias:
    │   │   ├── name: Float #122
    │   │   └── target: @primitives$F64
    │   ├── decls[97] > alias:
    │   │   ├── name: Bool #123
    │   │   └── target: @primitives$Bool
    │   ├── decls[98] > alias:
    │   │   ├── name: Unit #124
    │   │   └── target: @primitives$Unit
    │   ├── decls[99] > alias:
    │   │   ├── name: String #125
    │   │   └── target: @primitives$String
    │   ├── decls[100] > alias:
    │   │   ├── name: Array #126
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[101] > verb:
    │   │   ├── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #127
    │   │   ├── params[0]: condition #88 : @primitives$Bool
    │   │   ├── params[1]: body #89 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: condition #88 : @primitives$Bool
    │   │   │   └── args[1]: body #89 : @concepts$Block[@primitives$Unit]
    │   │   └── body[1] > return: condition #88 : @primitives$Bool
    │   ├── decls[102] > verb:
    │   │   ├── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #128
    │   │   ├── params[0]: this #90 : @primitives$Bool
    │   │   ├── params[1]: condition #91 : @primitives$Bool
    │   │   ├── params[2]: body #92 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$conjoin
    │   │   │   │   ├── args[0] > call:
    │   │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   │   ├── callee: @operators$not
    │   │   │   │   │   └── args[0]: this #90 : @primitives$Bool
    │   │   │   │   └── args[1]: condition #91 : @primitives$Bool
    │   │   │   └── args[1]: body #92 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[1] > assign:
    │   │   │   ├── target: this #90 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$disjoin
    │   │   │       ├── args[0]: this #90 : @primitives$Bool
    │   │   │       └── args[1]: condition #91 : @primitives$Bool
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[103] > verb:
    │   │   ├── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #129
    │   │   ├── params[0]: this #93 : @primitives$Bool
    │   │   ├── params[1]: body #94 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$not
    │   │   │   │   └── args[0]: this #93 : @primitives$Bool
    │   │   │   └── args[1]: body #94 : @concepts$Block[@primitives$Unit]
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[104] > verb:
    │   │   ├── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #130
    │   │   ├── params[0]: this #95 : @primitives$I64
    │   │   ├── params[1]: end #96 : @primitives$I64
    │   │   ├── params[2]: body #97 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── callee: @operators$add
    │   │   │   │   ├── args[0] > call:
    │   │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   │   ├── callee: @operators$add
    │   │   │   │   │   ├── args[0]: end #96 : @primitives$I64
    │   │   │   │   │   └── args[1] > call:
    │   │   │   │   │       ├── type: @primitives$I64
    │   │   │   │   │       ├── callee: @operators$negate
    │   │   │   │   │       └── args[0]: this #95 : @primitives$I64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 1 : @concepts$Int
    │   │   │   ├── args[1] > block[0] > do > call:
    │   │   │   │   ├── type: @primitives$Unit
    │   │   │   │   ├── callee: @controlflow$branch
    │   │   │   │   ├── args[0]: true : @primitives$Bool
    │   │   │   │   └── args[1]: body #97 : @concepts$Block[@primitives$Unit]
    │   │   │   └── args[1] > block[1] > assign:
    │   │   │       ├── target: this #95 : @primitives$I64
    │   │   │       └── value > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0]: this #95 : @primitives$I64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[105] > type:
    │   │   ├── name: Out #131
    │   │   ├── kind: reference
    │   │   └── struct[0]: console : &@capabilities$Console
    │   ├── decls[106] > verb:
    │   │   ├── signature: Out(&@capabilities$Console) #132
    │   │   ├── params[0]: console #98 : &@capabilities$Console
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Out
    │   │       └── fields[0] > field:
    │   │           ├── name: console (slot 0)
    │   │           └── value: console #98 : &@capabilities$Console
    │   ├── decls[107] > verb:
    │   │   ├── signature: @primitives$Unit say(this app$Out, @primitives$String) mut #133
    │   │   ├── params[0]: this #99 : app$Out
    │   │   ├── params[1]: text #100 : @primitives$String
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @capabilities$print
    │   │   │   ├── args[0] > field:
    │   │   │   │   ├── type: &@capabilities$Console
    │   │   │   │   ├── target: this #99 : app$Out
    │   │   │   │   └── field: console (slot 0)
    │   │   │   └── args[1]: text #100 : @primitives$String
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[108] > verb:
    │   │   ├── signature: T pick(T, T, @primitives$Bool) #134
    │   │   └── body: checked per instance
    │   ├── decls[109] > type:
    │   │   ├── name: Pair #135
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[110] > verb:
    │   │   ├── signature: Pair(T, T) #136
    │   │   └── body: checked per instance
    │   ├── decls[111] > verb:
    │   │   ├── signature: T leftHalf(app$Pair[T]) #137
    │   │   └── body: checked per instance
    │   ├── decls[112] > verb:
    │   │   ├── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #138
    │   │   └── body: checked per instance
    │   ├── decls[113] > verb:
    │   │   ├── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #139
    │   │   └── body: checked per instance
    │   ├── decls[114] > verb:
    │   │   ├── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #140
    │   │   └── body: checked per instance
    │   ├── decls[115] > verb:
    │   │   ├── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #141
    │   │   └── body: checked per instance
    │   ├── decls[116] > verb:
    │   │   ├── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #142
    │   │   └── body: checked per instance
    │   ├── decls[117] > verb:
    │   │   ├── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #143
    │   │   ├── params[0]: x #101 : @concepts$Int
    │   │   ├── params[1]: y #102 : @concepts$Int
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$I64]
    │   │       ├── ctor: Pair #136 with T = @primitives$I64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── ctor: @primitives$I64
    │   │       │   └── args[0]: x #101 : @concepts$Int
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: y #102 : @concepts$Int
    │   ├── decls[118] > verb:
    │   │   ├── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #144
    │   │   ├── params[0]: x #103 : @concepts$Float
    │   │   ├── params[1]: y #104 : @concepts$Float
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$F64]
    │   │       ├── ctor: Pair #136 with T = @primitives$F64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── ctor: @primitives$F64
    │   │       │   └── args[0]: x #103 : @concepts$Float
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: y #104 : @concepts$Float
    │   ├── decls[119] > verb:
    │   │   ├── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #145
    │   │   ├── params[0]: numerator #105 : @primitives$F64
    │   │   ├── params[1]: denominator #106 : @primitives$F64
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Bool
    │   │   │   ├── callee: if #127
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$equal
    │   │   │   │   ├── args[0]: denominator #106 : @primitives$F64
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
    │   │   │   ├── callee: if #127
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$lessThan
    │   │   │   │   ├── args[0]: denominator #106 : @primitives$F64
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
    │   │       ├── args[0]: numerator #105 : @primitives$F64
    │   │       └── args[1]: denominator #106 : @primitives$F64
    │   ├── decls[120] > type:
    │   │   ├── name: Crew #146
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[121] > verb:
    │   │   ├── signature: Crew(^shapes$Shape, &shapes$Shape) #147
    │   │   ├── params[0]: lead #107 : ^shapes$Shape
    │   │   ├── params[1]: backup #108 : &shapes$Shape
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Crew
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: lead (slot 0)
    │   │       │   └── value: lead #107 : shapes$Shape
    │   │       └── fields[1] > field:
    │   │           ├── name: backup (slot 1)
    │   │           └── value: backup #108 : &shapes$Shape
    │   ├── decls[122] > verb:
    │   │   ├── signature: ^shapes$Shape grown(^shapes$Shape) #148
    │   │   ├── params[0]: shape #109 : ^shapes$Shape
    │   │   ├── body[0] > let:
    │   │   │   ├── local: kept #110 : ^shapes$Shape
    │   │   │   └── value: shape #109 : shapes$Shape
    │   │   └── body[1] > return: kept #110 : shapes$Shape
    │   ├── decls[123] > verb:
    │   │   ├── signature: &shapes$Shape leadOf(&app$Crew) #149
    │   │   ├── params[0]: crew #111 : &app$Crew
    │   │   └── body[0] > return > field:
    │   │       ├── type: shapes$Shape
    │   │       ├── target: crew #111 : &app$Crew
    │   │       └── field: lead (slot 0)
    │   ├── decls[124] > type:
    │   │   ├── name: Holder #150
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[125] > verb:
    │   │   ├── signature: Holder(T) #151
    │   │   └── body: checked per instance
    │   ├── decls[126] > verb:
    │   │   ├── signature: ^T relayed(^T) #152
    │   │   └── body: checked per instance
    │   ├── decls[127] > verb:
    │   │   ├── signature: ^T zeroed(T) #153
    │   │   └── body: checked per instance
    │   ├── decls[128] > verb:
    │   │   ├── signature: @primitives$String describe(shapes$Corner) #154
    │   │   ├── params[0]: corner #112 : shapes$Corner
    │   │   └── body[0] > return > match:
    │   │       ├── type: @primitives$String
    │   │       ├── scrutinees[0]: corner #112 : shapes$Corner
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
    │   ├── decls[129] > verb:
    │   │   ├── signature: @primitives$Unit?@primitives$String main() #155
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: out #113 : app$Out
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Out
    │   │   │       ├── ctor: Out #132
    │   │   │       └── args[0]: @instance$console : @capabilities$Console
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #133
    │   │   │   ├── args[0]: out #113 : app$Out
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "hello" : @concepts$String
    │   │   ├── body[2] > let:
    │   │   │   ├── local: origin #114 : shapes$Vec2
    │   │   │   └── value > construct:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2.zero #369
    │   │   │       └── args:
    │   │   ├── body[3] > let:
    │   │   │   ├── local: moved #115 : shapes$Vec2
    │   │   │   └── value > op:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── op: +
    │   │   │       ├── impl: + #373
    │   │   │       ├── left: origin #114 : shapes$Vec2
    │   │   │       └── right: 3.0 : @concepts$Float
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: scale #375
    │   │   │   ├── args[0]: moved #115 : shapes$Vec2
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── ctor: @primitives$F64
    │   │   │       └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[5] > let:
    │   │   │   ├── local: flat #116 : shapes$Vec2
    │   │   │   └── value > construct_fields:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2 #370
    │   │   │       └── fields[0] > field:
    │   │   │           ├── name: x (slot 0)
    │   │   │           └── value > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 1.0 : @concepts$Float
    │   │   ├── body[6] > let:
    │   │   │   ├── local: size #117 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: length #374
    │   │   │       └── args[0]: moved #115 : shapes$Vec2
    │   │   ├── body[7] > let:
    │   │   │   ├── local: shape #118 : shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[8] > let:
    │   │   │   ├── local: covered #119 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: area #385
    │   │   │       └── args[0]: shape #118 : shapes$Shape
    │   │   ├── body[9] > let:
    │   │   │   ├── local: radius #120 : @primitives$F64
    │   │   │   └── value > case_read:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── target: shape #118 : shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── handler:
    │   │   │           ├── binder: none
    │   │   │           └── body[0] > resolve > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.0 : @concepts$Float
    │   │   ├── body[10] > let:
    │   │   │   ├── local: half #122 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: safeDivide #145
    │   │   │       ├── args[0]: covered #119 : @primitives$F64
    │   │   │       ├── args[1] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 2.0 : @concepts$Float
    │   │   │       └── handler:
    │   │   │           ├── binder: reason #121 : @primitives$String
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: say #133
    │   │   │           │   ├── args[0]: out #113 : app$Out
    │   │   │           │   └── args[1]: reason #121 : @primitives$String
    │   │   │           └── body[1] > resolve > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.0 : @concepts$Float
    │   │   ├── body[11] > let:
    │   │   │   ├── local: picked #123 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: pick #134 with T = @primitives$I64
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
    │   │   │   ├── local: chance #124 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: pick #134 with T = @primitives$F64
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
    │   │   │   ├── local: pair #125 : app$Pair[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── ctor: Pair #136 with T = @primitives$I64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 3 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[14] > let:
    │   │   │   ├── local: total #126 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: leftHalf #137 with T = @primitives$I64
    │   │   │       └── args[0]: pair #125 : app$Pair[@primitives$I64]
    │   │   ├── body[15] > let:
    │   │   │   ├── local: floats #127 : app$Pair[@primitives$F64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── ctor: Pair #136 with T = @primitives$F64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 1.0 : @concepts$Float
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[16] > let:
    │   │   │   ├── local: both #128 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: leftHalf #137 with T = @primitives$F64
    │   │   │       └── args[0]: floats #127 : app$Pair[@primitives$F64]
    │   │   ├── body[17] > let:
    │   │   │   ├── local: grainZeros #129 : app$Pair[app$Grain]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[app$Grain]
    │   │   │       ├── ctor: Pair.zeros #166 with T = app$Grain
    │   │   │       └── args[0]: type app$Grain : Type
    │   │   ├── body[18] > let:
    │   │   │   ├── local: spare #130 : ^shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 1.0 : @concepts$Float
    │   │   ├── body[19] > assign:
    │   │   │   ├── target: spare #130 : shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── callee: grown #148
    │   │   │       └── args[0]: spare #130 : shapes$Shape
    │   │   ├── body[20] > let:
    │   │   │   ├── local: crew #131 : app$Crew
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Crew
    │   │   │       ├── ctor: Crew #147
    │   │   │       ├── args[0]: spare #130 : shapes$Shape
    │   │   │       └── args[1]: shape #118 : shapes$Shape
    │   │   ├── body[21] > let:
    │   │   │   ├── local: lead #132 : &shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: &shapes$Shape
    │   │   │       ├── callee: leadOf #149
    │   │   │       └── args[0]: crew #131 : app$Crew
    │   │   ├── body[22] > let:
    │   │   │   ├── local: shapes #133 : @primitives$ArrayRef[shapes$Shape, 2]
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
    │   │   │   ├── local: second #134 : &shapes$Shape
    │   │   │   └── value > subscript:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── impl: @primitives$[] with T = shapes$Shape, n = 2
    │   │   │       ├── target: shapes #133 : @primitives$ArrayRef[shapes$Shape, 2]
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[24] > let:
    │   │   │   ├── local: tiles #137 : @primitives$ArrayRef[@primitives$I64, 4]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[@primitives$I64, 4]
    │   │   │       ├── ctor: @primitives$ArrayRef.fill with T = @primitives$I64, n = 4, I = @primitives$I64
    │   │   │       ├── args[0]: 4 : @concepts$Int
    │   │   │       ├── args[1] > lambda:
    │   │   │       │   ├── type: [@primitives$I64|@primitives$I64]
    │   │   │       │   ├── params[0]: n #135 : @primitives$I64
    │   │   │       │   └── body[0] > return > call:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── callee: @operators$multiply
    │   │   │       │       ├── args[0]: n #135 : @primitives$I64
    │   │   │       │       └── args[1]: n #135 : @primitives$I64
    │   │   │       └── args[2] > lambda:
    │   │   │           ├── type: [@primitives$I64|@primitives$I64]
    │   │   │           ├── params[0]: position #136 : @primitives$I64
    │   │   │           └── body[0] > return: position #136 : @primitives$I64
    │   │   ├── body[25] > let:
    │   │   │   ├── local: corners #138 : @primitives$ArrayRef[@primitives$I64, 2]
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
    │   │   │   ├── local: leads #139 : @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.refs with T = shapes$Shape, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[&shapes$Shape, 2]
    │   │   │           ├── items[0]: lead #132 : &shapes$Shape
    │   │   │           └── items[1]: second #134 : &shapes$Shape
    │   │   ├── body[27] > let:
    │   │   │   ├── local: pointed #140 : @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.refs with T = shapes$Shape, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[&shapes$Shape, 2]
    │   │   │           ├── items[0]: shape #118 : shapes$Shape
    │   │   │           └── items[1]: lead #132 : &shapes$Shape
    │   │   ├── body[28] > let:
    │   │   │   ├── local: numbers #141 : @primitives$Array[@primitives$I64, 3]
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
    │   │   │   ├── local: first #142 : @primitives$I64
    │   │   │   └── value > subscript:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── impl: @primitives$[] with T = @primitives$I64, n = 3
    │   │   │       ├── target: numbers #141 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[30] > let:
    │   │   │   ├── local: length #143 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: elementCount #138 with T = @primitives$I64, n = 3
    │   │   │       └── args[0]: numbers #141 : @primitives$Array[@primitives$I64, 3]
    │   │   ├── body[31] > let:
    │   │   │   ├── local: sized #144 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: measured #139 with n = 3
    │   │   │       ├── args[0]: numbers #141 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[32] > let:
    │   │   │   ├── local: like #145 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sizedLike #142 with n = 3
    │   │   │       ├── args[0]: numbers #141 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[33] > let:
    │   │   │   ├── local: passed #146 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: forwarded #141 with count = 3
    │   │   │       ├── args[0]: numbers #141 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[34] > let:
    │   │   │   ├── local: ints #147 : app$Pair[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── callee: pairOf #143
    │   │   │       ├── args[0]: 2 : @concepts$Int
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[35] > let:
    │   │   │   ├── local: decimals #148 : app$Pair[@primitives$F64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── callee: pairOf #144
    │   │   │       ├── args[0]: 2.5 : @concepts$Float
    │   │   │       └── args[1]: 3.5 : @concepts$Float
    │   │   ├── body[36] > let:
    │   │   │   ├── local: label #149 : @primitives$String
    │   │   │   └── value > map_read:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── target: .topLeft : shapes$Corner
    │   │   │       └── map: label #379
    │   │   ├── body[37] > let:
    │   │   │   ├── local: named #150 : @primitives$String
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String #387
    │   │   │       └── args[0]: moved #115 : shapes$Vec2
    │   │   ├── body[38] > let:
    │   │   │   ├── local: stopped #151 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: if #127
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$Bool
    │   │   │       │   ├── callee: @operators$not
    │   │   │       │   └── args[0]: true : @primitives$Bool
    │   │   │       └── args[1] > block[0] > abort: named #150 : @primitives$String
    │   │   ├── body[39] > let:
    │   │   │   ├── local: side #152 : @primitives$String
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── callee: describe #154
    │   │   │       └── args[0]: .bottomRight : shapes$Corner
    │   │   ├── body[40] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #133
    │   │   │   ├── args[0]: out #113 : app$Out
    │   │   │   └── args[1]: side #152 : @primitives$String
    │   │   ├── body[41] > let:
    │   │   │   ├── local: i #153 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 1 : @concepts$Int
    │   │   ├── body[42] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: to #130
    │   │   │   ├── args[0]: i #153 : @primitives$I64
    │   │   │   ├── args[1] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 3 : @concepts$Int
    │   │   │   └── args[2] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #133
    │   │   │       ├── args[0]: out #113 : app$Out
    │   │   │       └── args[1] > call:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── callee: describe #154
    │   │   │           └── args[0]: .topLeft : shapes$Corner
    │   │   ├── body[43] > let:
    │   │   │   ├── local: double #155 : [@primitives$F64|@primitives$F64]
    │   │   │   └── value > lambda:
    │   │   │       ├── type: [@primitives$F64|@primitives$F64]
    │   │   │       ├── params[0]: value #154 : @primitives$F64
    │   │   │       └── body[0] > return > call:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── callee: @operators$multiply
    │   │   │           ├── args[0]: value #154 : @primitives$F64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[44] > let:
    │   │   │   ├── local: doubled #156 : @primitives$F64
    │   │   │   └── value > call_value:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: double #155 : [@primitives$F64|@primitives$F64]
    │   │   │       └── args[0]: half #122 : @primitives$F64
    │   │   ├── body[45] > let:
    │   │   │   ├── local: chain #157 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: if #127
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$Bool
    │   │   │       │   ├── callee: @operators$lessThan
    │   │   │       │   ├── args[0]: total #126 : @primitives$I64
    │   │   │       │   └── args[1] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 5 : @concepts$Int
    │   │   │       └── args[1] > block[0] > do > call:
    │   │   │           ├── type: @primitives$Unit
    │   │   │           ├── callee: say #133
    │   │   │           ├── args[0]: out #113 : app$Out
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$String
    │   │   │               ├── ctor: @primitives$String
    │   │   │               └── args[0]: "small" : @concepts$String
    │   │   ├── body[46] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: elif #128
    │   │   │   ├── args[0]: chain #157 : @primitives$Bool
    │   │   │   ├── args[1] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$equal
    │   │   │   │   ├── args[0]: total #126 : @primitives$I64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 7 : @concepts$Int
    │   │   │   └── args[2] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #133
    │   │   │       ├── args[0]: out #113 : app$Out
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── ctor: @primitives$String
    │   │   │           └── args[0]: "seven" : @concepts$String
    │   │   ├── body[47] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: else #129
    │   │   │   ├── args[0]: chain #157 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #133
    │   │   │       ├── args[0]: out #113 : app$Out
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── ctor: @primitives$String
    │   │   │           └── args[0]: "large" : @concepts$String
    │   │   ├── body[48] > let:
    │   │   │   ├── local: drawn #158 : ^shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 5.0 : @concepts$Float
    │   │   ├── body[49] > let:
    │   │   │   ├── local: team #159 : ^app$Crew
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Crew
    │   │   │       ├── ctor: Crew #147
    │   │   │       ├── args[0]: drawn #158 : shapes$Shape
    │   │   │       └── args[1]: shape #118 : shapes$Shape
    │   │   ├── body[50] > let:
    │   │   │   ├── local: kept #160 : app$Crew
    │   │   │   └── value: team #159 : app$Crew
    │   │   ├── body[51] > let:
    │   │   │   ├── local: boxed #161 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #151 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[52] > let:
    │   │   │   ├── local: spelled #162 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #151 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[53] > let:
    │   │   │   ├── local: shelf #163 : app$Holder[@primitives$I64]
    │   │   │   └── value: boxed #161 : app$Holder[@primitives$I64]
    │   │   ├── body[54] > let:
    │   │   │   ├── local: relayedInt #164 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: relayed #152 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[55] > let:
    │   │   │   ├── local: relayedShape #165 : shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── callee: relayed #152 with T = shapes$Shape
    │   │   │       └── args[0] > case:
    │   │   │           ├── type: shapes$Shape
    │   │   │           ├── case: circle
    │   │   │           └── payload > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 6.0 : @concepts$Float
    │   │   ├── body[56] > let:
    │   │   │   ├── local: nothing #166 : app$Grain
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Grain
    │   │   │       ├── callee: zeroed #153 with T = app$Grain
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Grain
    │   │   │           ├── ctor: Grain #165
    │   │   │           └── args[0]: 7 : @concepts$Int
    │   │   ├── body[57] > let:
    │   │   │   ├── local: who #167 : @primitives$String
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "world" : @concepts$String
    │   │   ├── body[58] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #133
    │   │   │   ├── args[0]: out #113 : app$Out
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String.escaped
    │   │   │       └── args[0] > text:
    │   │   │           ├── type: @concepts$String
    │   │   │           ├── pieces[0]: "hello "
    │   │   │           ├── pieces[1]: who #167 : @primitives$String
    │   │   │           └── pieces[2]: "\\n"
    │   │   └── body[59] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[130] > verb:
    │   │   ├── signature: T twice(T) #158
    │   │   └── body: checked per instance
    │   ├── decls[131] > verb:
    │   │   ├── signature: @primitives$I64 lowByte(@primitives$I64) #159
    │   │   ├── params[0]: value #168 : @primitives$I64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: @math$bitAnd
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── callee: @math$shiftRightLogical
    │   │       │   ├── args[0]: value #168 : @primitives$I64
    │   │       │   └── args[1] > construct:
    │   │       │       ├── type: @primitives$I64
    │   │       │       ├── ctor: @primitives$I64
    │   │       │       └── args[0]: 8 : @concepts$Int
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 255 : @concepts$Int
    │   ├── decls[132] > verb:
    │   │   ├── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #160
    │   │   ├── params[0]: a #169 : @primitives$F64
    │   │   ├── params[1]: b #170 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @math$sqrt
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @math$fma
    │   │           ├── args[0]: a #169 : @primitives$F64
    │   │           ├── args[1]: a #169 : @primitives$F64
    │   │           └── args[2] > call:
    │   │               ├── type: @primitives$F64
    │   │               ├── callee: @operators$multiply
    │   │               ├── args[0]: b #170 : @primitives$F64
    │   │               └── args[1]: b #170 : @primitives$F64
    │   ├── decls[133] > verb:
    │   │   ├── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #161
    │   │   ├── params[0]: y #171 : @primitives$F64
    │   │   ├── params[1]: x #172 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @math$atan2
    │   │       ├── args[0]: y #171 : @primitives$F64
    │   │       └── args[1]: x #172 : @primitives$F64
    │   ├── decls[134] > type:
    │   │   ├── name: Grain #164
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[135] > verb:
    │   │   ├── signature: Grain(@concepts$Int) #165
    │   │   ├── params[0]: value #173 : @concepts$Int
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Grain
    │   │       └── fields[0] > field:
    │   │           ├── name: count (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: value #173 : @concepts$Int
    │   ├── decls[136] > verb:
    │   │   ├── signature: Pair.zeros(T Zeroable) #166
    │   │   └── body: checked per instance
    │   ├── decls[137] > type:
    │   │   ├── name: Duo #167
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[138] > type:
    │   │   ├── name: Rack #168
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[139] > type:
    │   │   ├── name: Tally #169
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[140] > verb:
    │   │   ├── signature: Rack(T Type) #170
    │   │   └── body: checked per instance
    │   ├── decls[141] > verb:
    │   │   ├── signature: Tally(T Either, n @concepts$Int) #171
    │   │   └── body: checked per instance
    │   ├── decls[142] > verb:
    │   │   ├── signature: Tally(&T #Type, n @concepts$Int) #172
    │   │   └── body: checked per instance
    │   ├── decls[143] > type:
    │   │   ├── name: Grid #173
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[144] > verb:
    │   │   ├── signature: Grid(T Type, n @concepts$Int) #174
    │   │   └── body: checked per instance
    │   ├── decls[145] > verb:
    │   │   ├── signature: @primitives$Unit racks() #175
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: ints #174 : app$Rack[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Rack[@primitives$I64]
    │   │   │       ├── ctor: Rack #170 with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: duos #175 : @primitives$ListRef[^app$Duo[@primitives$F64]]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Duo[@primitives$F64]]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$F64]
    │   │   │       └── args[0]: type ^app$Duo[@primitives$F64] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: pointed #176 : app$Tally[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[&shapes$Shape, 2]
    │   │   │       ├── ctor: Tally #172 with T = shapes$Shape, n = 2
    │   │   │       ├── args[0]: type &shapes$Shape : Type
    │   │   │       └── args[1]: 2 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: paired #177 : app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │       ├── ctor: Tally #171 with T = app$Duo[&shapes$Shape], n = 3
    │   │   │       ├── args[0]: type app$Duo[&shapes$Shape] : Type
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: grid #178 : app$Grid[@primitives$I64, 4]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grid[@primitives$I64, 4]
    │   │   │       ├── ctor: Grid #174 with T = @primitives$I64, n = 4
    │   │   │       ├── args[0]: type @primitives$I64 : Type
    │   │   │       └── args[1]: 4 : @concepts$Int
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #179 : app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │       ├── ctor: Tally #171 with T = [@primitives$I64|@primitives$F64], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: failing #180 : app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │       ├── ctor: Tally #171 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[146] > verb:
    │   │   ├── signature: ^@primitives$ListRef[T] emptyOf(T Type) #176
    │   │   └── body: checked per instance
    │   ├── decls[147] > verb:
    │   │   ├── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #177
    │   │   └── body: checked per instance
    │   ├── decls[148] > verb:
    │   │   ├── signature: T zeroOf(T Zeroable) #178
    │   │   └── body: checked per instance
    │   ├── decls[149] > verb:
    │   │   ├── signature: @primitives$I64 sized(this @primitives$I64, T Either) #179
    │   │   └── body: checked per instance
    │   ├── decls[150] > verb:
    │   │   ├── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #180
    │   │   └── body: checked per instance
    │   ├── decls[151] > verb:
    │   │   ├── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #181
    │   │   └── body: checked per instance
    │   ├── decls[152] > verb:
    │   │   ├── signature: T unusedZero(T Zeroable) #182
    │   │   └── body: checked per instance
    │   ├── decls[153] > verb:
    │   │   ├── signature: @primitives$Unit takers() #183
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: duos #181 : ^@primitives$ListRef[^app$Duo[@primitives$I64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[^app$Duo[@primitives$I64]]
    │   │   │       ├── callee: emptyOf #177 with T = app$Duo[@primitives$I64]
    │   │   │       └── args[0]: type ^app$Duo[@primitives$I64] : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: pointed #182 : ^@primitives$ListRef[^app$Duo[&shapes$Shape]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[^app$Duo[&shapes$Shape]]
    │   │   │       ├── callee: emptyOf #177 with T = app$Duo[&shapes$Shape]
    │   │   │       └── args[0]: type ^app$Duo[&shapes$Shape] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: shapes #183 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #180 with T = shapes$Shape
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 2 : @concepts$Int
    │   │   │       └── args[1]: type &shapes$Shape : Type
    │   │   ├── body[3] > let:
    │   │   │   ├── local: bumped #184 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 0 : @concepts$Int
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: bump #181 with T = app$Duo[@primitives$I64]
    │   │   │   ├── args[0]: bumped #184 : @primitives$I64
    │   │   │   └── args[1]: type app$Duo[@primitives$I64] : Type
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #185 : ^@primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │       ├── callee: emptyOf #176 with T = [@primitives$I64|@primitives$F64]
    │   │   │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   ├── body[6] > let:
    │   │   │   ├── local: zero #186 : app$Grain
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Grain
    │   │   │       ├── callee: zeroOf #178 with T = app$Grain
    │   │   │       └── args[0]: type app$Grain : Type
    │   │   ├── body[7] > let:
    │   │   │   ├── local: read #187 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #179 with T = app$Duo[@primitives$F64]
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 3 : @concepts$Int
    │   │   │       └── args[1]: type app$Duo[@primitives$F64] : Type
    │   │   └── body[8] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[154] > type:
    │   │   ├── name: Steps #184
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[155] > verb:
    │   │   ├── signature: Steps() #185
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Steps
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[156] > verb:
    │   │   ├── signature: @primitives$Unit drives() #186
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: s #188 : app$Steps
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Steps
    │   │   │       ├── ctor: Steps #185
    │   │   │       └── args:
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: drive #386 with S = app$Steps
    │   │   │   ├── args[0]: s #188 : app$Steps
    │   │   │   └── args[1] > lambda:
    │   │   │       ├── type: [@primitives$Bool|this app$Steps] mut
    │   │   │       ├── params[0]: this #189 : app$Steps
    │   │   │       ├── body[0] > assign:
    │   │   │       │   ├── target > field:
    │   │   │       │   │   ├── type: @primitives$I64
    │   │   │       │   │   ├── target: this #189 : app$Steps
    │   │   │       │   │   └── field: n (slot 0)
    │   │   │       │   └── value > call:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── callee: @operators$add
    │   │   │       │       ├── args[0] > field:
    │   │   │       │       │   ├── type: @primitives$I64
    │   │   │       │       │   ├── target: this #189 : app$Steps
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
    │   │   │           │   ├── target: this #189 : app$Steps
    │   │   │           │   └── field: n (slot 0)
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$register with S = app$Steps, R = @primitives$Bool
    │   │   │   ├── args[0]: s #188 : app$Steps
    │   │   │   ├── args[1] > construct:
    │   │   │   │   ├── type: @primitives$EventSource
    │   │   │   │   ├── ctor: @primitives$EventSource.every
    │   │   │   │   └── args[0] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 1000 : @concepts$Int
    │   │   │   ├── args[2] > lambda:
    │   │   │   │   ├── type: [@primitives$Bool|this app$Steps] mut
    │   │   │   │   ├── params[0]: this #190 : app$Steps
    │   │   │   │   └── body[0] > return: false : @primitives$Bool
    │   │   │   └── args[3] > lambda:
    │   │   │       ├── type: [@primitives$Bool|@primitives$Bool]
    │   │   │       ├── params[0]: result #191 : @primitives$Bool
    │   │   │       └── body[0] > return: result #191 : @primitives$Bool
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[157] > verb:
    │   │   ├── signature: @primitives$I64 spin(T Type, @primitives$I64) #187
    │   │   └── body: checked per instance
    │   ├── decls[158] > verb:
    │   │   ├── signature: @primitives$I64 spun() #188
    │   │   ├── params:
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: spin #187 with T = @primitives$I64
    │   │       ├── args[0]: type @primitives$I64 : Type
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 3 : @concepts$Int
    │   ├── decls[159] > type:
    │   │   ├── name: Saddlebag #189
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: items : @primitives$List[T]
    │   ├── decls[160] > subscript:
    │   │   ├── signature: (this app$Saddlebag[T])[@primitives$I64] #190
    │   │   └── body: checked per instance
    │   ├── decls[161] > verb:
    │   │   ├── signature: @primitives$Unit tuckIn(this app$Saddlebag[T], T) mut #191
    │   │   └── body: checked per instance
    │   ├── decls[162] > verb:
    │   │   ├── signature: T saddled(this app$Saddlebag[T]) #192
    │   │   └── body: checked per instance
    │   ├── decls[163] > verb:
    │   │   ├── signature: @primitives$Unit retuck(this app$Saddlebag[T]) mut #193
    │   │   └── body: checked per instance
    │   ├── decls[164] > type:
    │   │   ├── name: Mark #194
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[165] > verb:
    │   │   ├── signature: Mark(@primitives$I64) #195
    │   │   ├── params[0]: n #192 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Mark
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value: n #192 : @primitives$I64
    │   ├── decls[166] > verb:
    │   │   ├── signature: @primitives$I64 markOf(T) #196
    │   │   └── body: checked per instance
    │   ├── decls[167] > verb:
    │   │   ├── signature: @primitives$I64 keptOf(&T) #197
    │   │   └── body: checked per instance
    │   ├── decls[168] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(T Either) #198
    │   │   └── body: checked per instance
    │   ├── decls[169] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(^T #Type) #199
    │   │   └── body: checked per instance
    │   ├── decls[170] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(&T #Type) #200
    │   │   └── body: checked per instance
    │   ├── decls[171] > verb:
    │   │   ├── signature: @primitives$I64 sided(T, U) #201
    │   │   └── body: checked per instance
    │   ├── decls[172] > verb:
    │   │   ├── signature: @primitives$I64 sided(U, T) #202
    │   │   └── body: checked per instance
    │   ├── decls[173] > verb:
    │   │   ├── signature: @primitives$I64 storedBy(T) #203
    │   │   └── body: checked per instance
    │   ├── decls[174] > verb:
    │   │   ├── signature: @primitives$I64 storedBy(^T) #204
    │   │   └── body: checked per instance
    │   ├── decls[175] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #205
    │   │   └── body: checked per instance
    │   ├── decls[176] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #206
    │   │   └── body: checked per instance
    │   ├── decls[177] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #207
    │   │   └── body: checked per instance
    │   ├── decls[178] > verb:
    │   │   ├── signature: @primitives$Unit modes() #208
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: mark #193 : app$Mark
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Mark
    │   │   │       ├── ctor: Mark #195
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: held #194 : &app$Mark
    │   │   │   └── value: mark #193 : app$Mark
    │   │   ├── body[2] > let:
    │   │   │   ├── local: byOwner #195 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: markOf #196 with T = app$Mark
    │   │   │       └── args[0]: mark #193 : app$Mark
    │   │   ├── body[3] > let:
    │   │   │   ├── local: byRef #196 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: markOf #196 with T = app$Mark
    │   │   │       └── args[0]: held #194 : &app$Mark
    │   │   ├── body[4] > let:
    │   │   │   ├── local: kept #197 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: keptOf #197 with T = app$Mark
    │   │   │       └── args[0]: held #194 : &app$Mark
    │   │   ├── body[5] > let:
    │   │   │   ├── local: plain #198 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #198 with T = app$Mark
    │   │   │       └── args[0]: type app$Mark : Type
    │   │   ├── body[6] > let:
    │   │   │   ├── local: roaming #199 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #199 with T = app$Mark
    │   │   │       └── args[0]: type ^app$Mark : Type
    │   │   ├── body[7] > let:
    │   │   │   ├── local: lent #200 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #200 with T = app$Mark
    │   │   │       └── args[0]: type &app$Mark : Type
    │   │   ├── body[8] > let:
    │   │   │   ├── local: value #201 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: storedBy #203 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[9] > let:
    │   │   │   ├── local: owner #202 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: storedBy #204 with T = app$Mark
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Mark
    │   │   │           ├── ctor: Mark #195
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[10] > let:
    │   │   │   ├── local: marks #203 : @primitives$ListRef[^app$Mark]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Mark]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Mark
    │   │   │       └── args[0]: type ^app$Mark : Type
    │   │   ├── body[11] > let:
    │   │   │   ├── local: refs #204 : @primitives$ListRef[&app$Mark]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[&app$Mark]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Mark
    │   │   │       └── args[0]: type &app$Mark : Type
    │   │   ├── body[12] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Mark
    │   │   │   ├── args[0]: refs #204 : @primitives$ListRef[&app$Mark]
    │   │   │   └── args[1]: mark #193 : app$Mark
    │   │   ├── body[13] > let:
    │   │   │   ├── local: owners #205 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: listed #206 with T = app$Mark
    │   │   │       └── args[0]: marks #203 : @primitives$ListRef[^app$Mark]
    │   │   ├── body[14] > let:
    │   │   │   ├── local: pointers #206 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: listed #207 with T = app$Mark
    │   │   │       └── args[0]: refs #204 : @primitives$ListRef[&app$Mark]
    │   │   ├── body[15] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$run with T = app$Mark
    │   │   │   ├── args[0]: mark #193 : app$Mark
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: seen #207 : app$Mark
    │   │   │       └── body[0] > let:
    │   │   │           ├── local: n #208 : @primitives$I64
    │   │   │           └── value > field:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── target: seen #207 : app$Mark
    │   │   │               └── field: n (slot 0)
    │   │   ├── body[16] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$run with T = app$Mark
    │   │   │   ├── args[0]: held #194 : &app$Mark
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: again #209 : &app$Mark
    │   │   │       └── body[0] > let:
    │   │   │           ├── local: stays #210 : &app$Mark
    │   │   │           └── value: again #209 : &app$Mark
    │   │   └── body[17] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[179] > type:
    │   │   ├── name: Arrow #209
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[180] > verb:
    │   │   ├── signature: Arrow(@primitives$I64) #210
    │   │   ├── params[0]: tip #211 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Arrow
    │   │       └── fields[0] > field:
    │   │           ├── name: tip (slot 0)
    │   │           └── value: tip #211 : @primitives$I64
    │   ├── decls[181] > type:
    │   │   ├── name: Armory #211
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[182] > verb:
    │   │   ├── signature: Armory(^T #Type) #212
    │   │   └── body: checked per instance
    │   ├── decls[183] > verb:
    │   │   ├── signature: Armory(&T #Type) #213
    │   │   └── body: checked per instance
    │   ├── decls[184] > alias:
    │   │   ├── name: Stocked #214
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[185] > alias:
    │   │   ├── name: Lent #215
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[186] > type:
    │   │   ├── name: Vault #216
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[187] > type:
    │   │   ├── name: Quiver #217
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[188] > verb:
    │   │   ├── signature: Quiver() #218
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
    │   │                   │   ├── ctor: Arrow #210
    │   │                   │   └── args[0] > construct:
    │   │                   │       ├── type: @primitives$I64
    │   │                   │       ├── ctor: @primitives$I64
    │   │                   │       └── args[0]: 1 : @concepts$Int
    │   │                   └── items[1] > construct:
    │   │                       ├── type: app$Arrow
    │   │                       ├── ctor: Arrow #210
    │   │                       └── args[0] > construct:
    │   │                           ├── type: @primitives$I64
    │   │                           ├── ctor: @primitives$I64
    │   │                           └── args[0]: 2 : @concepts$Int
    │   ├── decls[189] > type:
    │   │   ├── name: Sheath #219
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[190] > type:
    │   │   ├── name: Pin #220
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[191] > alias:
    │   │   ├── name: Lending #221
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[192] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #222
    │   │   └── body: checked per instance
    │   ├── decls[193] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #223
    │   │   └── body: checked per instance
    │   ├── decls[194] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #224
    │   │   └── body: checked per instance
    │   ├── decls[195] > verb:
    │   │   ├── signature: @primitives$Unit ownerLists() #225
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: kept #212 : app$Armory[app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Armory[app$Arrow]
    │   │   │       ├── ctor: Armory #212 with T = app$Arrow
    │   │   │       └── args[0]: type ^app$Arrow : Type
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0] > field:
    │   │   │   │   ├── type: @primitives$ListRef[^app$Arrow]
    │   │   │   │   ├── target: kept #212 : app$Armory[app$Arrow]
    │   │   │   │   └── field: racks (slot 0)
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #210
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: first #213 : app$Arrow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #210
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 6 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: lent #214 : app$Armory[&app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Armory[&app$Arrow]
    │   │   │       ├── ctor: Armory #213 with T = app$Arrow
    │   │   │       └── args[0]: type &app$Arrow : Type
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0] > field:
    │   │   │   │   ├── type: @primitives$ListRef[&app$Arrow]
    │   │   │   │   ├── target: lent #214 : app$Armory[&app$Arrow]
    │   │   │   │   └── field: racks (slot 0)
    │   │   │   └── args[1]: first #213 : app$Arrow
    │   │   ├── body[5] > let:
    │   │   │   ├── local: values #215 : @primitives$ListRef[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[@primitives$I64]
    │   │   │       ├── ctor: @primitives$ListRef with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = @primitives$I64
    │   │   │   ├── args[0]: values #215 : @primitives$ListRef[@primitives$I64]
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 4 : @concepts$Int
    │   │   ├── body[7] > let:
    │   │   │   ├── local: owned #216 : @primitives$ListRef[^app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Arrow]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Arrow
    │   │   │       └── args[0]: type ^app$Arrow : Type
    │   │   ├── body[8] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0]: owned #216 : @primitives$ListRef[^app$Arrow]
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #210
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[9] > let:
    │   │   │   ├── local: taken #217 : ^app$Arrow
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── callee: @primitives$remove with T = app$Arrow
    │   │   │       ├── args[0]: owned #216 : @primitives$ListRef[^app$Arrow]
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[10] > let:
    │   │   │   ├── local: total #218 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: @operators$add
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── callee: tallied #222 with T = @primitives$I64
    │   │   │       │   └── args[0]: values #215 : @primitives$ListRef[@primitives$I64]
    │   │   │       └── args[1] > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0] > call:
    │   │   │           │   ├── type: @primitives$I64
    │   │   │           │   ├── callee: tallied #223 with T = app$Arrow
    │   │   │           │   └── args[0] > field:
    │   │   │           │       ├── type: @primitives$ListRef[^app$Arrow]
    │   │   │           │       ├── target: kept #212 : app$Armory[app$Arrow]
    │   │   │           │       └── field: racks (slot 0)
    │   │   │           └── args[1] > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: tallied #224 with T = app$Arrow
    │   │   │               └── args[0] > field:
    │   │   │                   ├── type: @primitives$ListRef[&app$Arrow]
    │   │   │                   ├── target: lent #214 : app$Armory[&app$Arrow]
    │   │   │                   └── field: racks (slot 0)
    │   │   ├── body[11] > let:
    │   │   │   ├── local: quiver #219 : app$Quiver
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Quiver
    │   │   │       ├── ctor: Quiver #218
    │   │   │       └── args:
    │   │   └── body[12] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[196] > type:
    │   │   ├── name: Bow #228
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[197] > verb:
    │   │   ├── signature: Bow() #229
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Bow
    │   │       └── fields[0] > field:
    │   │           ├── name: _arrows (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 3 : @concepts$Int
    │   ├── decls[198] > verb:
    │   │   ├── signature: @primitives$Unit fire(this app$Bow) mut #230
    │   │   ├── params[0]: this #220 : app$Bow
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── target: this #220 : app$Bow
    │   │   │   │   └── field: _arrows (slot 0)
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 2 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[199] > verb:
    │   │   ├── signature: @primitives$Unit volley(this T) mut #231
    │   │   └── body: checked per instance
    │   ├── decls[200] > type:
    │   │   ├── name: Gunrack #232
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[201] > alias:
    │   │   ├── name: Arrayed #233
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[202] > alias:
    │   │   ├── name: Pointed #234
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[203] > type:
    │   │   ├── name: Scoreboard #238
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[204] > verb:
    │   │   ├── signature: Scoreboard() #239
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Scoreboard
    │   │       └── fields[0] > field:
    │   │           ├── name: count (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[205] > verb:
    │   │   ├── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #240
    │   │   ├── params[0]: left #221 : app$Scoreboard
    │   │   ├── params[1]: right #222 : app$Scoreboard
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Scoreboard
    │   │       ├── ctor: Scoreboard #239
    │   │       └── args:
    │   ├── decls[206] > verb:
    │   │   ├── signature: T merged(T) #241
    │   │   └── body: checked per instance
    │   ├── decls[207] > verb:
    │   │   ├── signature: @primitives$Unit salvo(this T) mut #243
    │   │   └── body: checked per instance
    │   ├── decls[208] > type:
    │   │   ├── name: Medal #246
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[209] > verb:
    │   │   ├── signature: Medal(T) #247
    │   │   └── body: checked per instance
    │   ├── decls[210] > verb:
    │   │   ├── signature: @primitives$Unit shine(this app$Medal[T]) #248
    │   │   └── body: checked per instance
    │   ├── decls[211] > verb:
    │   │   ├── signature: @primitives$Unit buffed(T) #249
    │   │   └── body: checked per instance
    │   ├── decls[212] > type:
    │   │   ├── name: Stag #254
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[213] > verb:
    │   │   ├── signature: Stag() #255
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Stag
    │   │       └── fields[0] > field:
    │   │           ├── name: _tines (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 8 : @concepts$Int
    │   ├── decls[214] > verb:
    │   │   ├── signature: @primitives$Unit spotted(this app$Stag) #256
    │   │   ├── params[0]: this #223 : app$Stag
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[215] > type:
    │   │   ├── name: Longbow #257
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[216] > verb:
    │   │   ├── signature: Longbow() #258
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Longbow
    │   │       └── fields[0] > field:
    │   │           ├── name: _draw (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[217] > verb:
    │   │   ├── signature: @primitives$Unit hunt(this app$Longbow, U) #259
    │   │   └── body: checked per instance
    │   ├── decls[218] > verb:
    │   │   ├── signature: @primitives$Unit volleyAt(this T, U) #260
    │   │   └── body: checked per instance
    │   ├── decls[219] > type:
    │   │   ├── name: Javelin #262
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[220] > verb:
    │   │   ├── signature: Javelin() #263
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Javelin
    │   │       └── fields[0] > field:
    │   │           ├── name: _tips (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[221] > verb:
    │   │   ├── signature: @primitives$Unit hunt(this app$Javelin, U) #264
    │   │   └── body: checked per instance
    │   ├── decls[222] > type:
    │   │   ├── name: Ruler #267
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[223] > verb:
    │   │   ├── signature: Ruler() #268
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Ruler
    │   │       └── fields[0] > field:
    │   │           ├── name: _marks (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[224] > verb:
    │   │   ├── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #269
    │   │   └── body: checked per instance
    │   ├── decls[225] > verb:
    │   │   ├── signature: @primitives$Unit measured(T) #270
    │   │   └── body: checked per instance
    │   ├── decls[226] > type:
    │   │   ├── name: Counted #273
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[227] > verb:
    │   │   ├── signature: Counted(@concepts$Int) #274
    │   │   ├── params[0]: value #224 : @concepts$Int
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Counted
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: value #224 : @concepts$Int
    │   ├── decls[228] > verb:
    │   │   ├── signature: T fromZero(T FromLiteral) #275
    │   │   └── body: checked per instance
    │   ├── decls[229] > type:
    │   │   ├── name: Inn #278
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[230] > verb:
    │   │   ├── signature: Inn() #279
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Inn
    │   │       └── fields[0] > field:
    │   │           ├── name: rooms (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 3 : @concepts$Int
    │   ├── decls[231] > verb:
    │   │   ├── signature: @primitives$Unit host(this app$Inn, U Type) #280
    │   │   └── body: checked per instance
    │   ├── decls[232] > verb:
    │   │   ├── signature: @primitives$Unit lodged(T) #281
    │   │   └── body: checked per instance
    │   ├── decls[233] > verb:
    │   │   ├── signature: Inn.cap() #284
    │   │   ├── params:
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 9 : @concepts$Int
    │   ├── decls[234] > verb:
    │   │   ├── signature: @primitives$I64 capOf(T Capped) #285
    │   │   └── body: checked per instance
    │   ├── decls[235] > type:
    │   │   ├── name: Saber #294
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[236] > verb:
    │   │   ├── signature: Saber() #295
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Saber
    │   │       └── fields[0] > field:
    │   │           ├── name: edge (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[237] > verb:
    │   │   ├── signature: @primitives$Unit cut(this app$Saber, U) #296
    │   │   └── body: checked per instance
    │   ├── decls[238] > verb:
    │   │   ├── signature: @primitives$Unit slashed(T) #297
    │   │   └── body: checked per instance
    │   ├── decls[239] > verb:
    │   │   ├── signature: @primitives$Unit buffedUp(T) #305
    │   │   └── body: checked per instance
    │   ├── decls[240] > verb:
    │   │   ├── signature: @primitives$Unit glazed(T) #306
    │   │   └── body: checked per instance
    │   ├── decls[241] > verb:
    │   │   ├── signature: @primitives$Unit varnished(T) #309
    │   │   └── body: checked per instance
    │   ├── decls[242] > type:
    │   │   ├── name: Brooch #310
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[243] > verb:
    │   │   ├── signature: Brooch() #311
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Brooch
    │   │       └── fields[0] > field:
    │   │           ├── name: shine (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[244] > verb:
    │   │   ├── signature: @primitives$Unit burnish(this app$Brooch) #312
    │   │   ├── params[0]: this #225 : app$Brooch
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[245] > verb:
    │   │   ├── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #313
    │   │   ├── params[0]: this #226 : app$Brooch
    │   │   ├── params[1]: n #227 : @primitives$I64
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[246] > verb:
    │   │   ├── signature: @primitives$Unit combed(T) #318
    │   │   └── body: checked per instance
    │   ├── decls[247] > verb:
    │   │   ├── signature: @primitives$Unit grained(T) #319
    │   │   └── body: checked per instance
    │   ├── decls[248] > verb:
    │   │   ├── signature: @primitives$I64 tracking(T) #325
    │   │   └── body: checked per instance
    │   ├── decls[249] > verb:
    │   │   ├── signature: @primitives$I64 volleying(T) #326
    │   │   └── body: checked per instance
    │   ├── decls[250] > type:
    │   │   ├── name: Plank #327
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[251] > verb:
    │   │   ├── signature: Plank() #328
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Plank
    │   │       └── fields[0] > field:
    │   │           ├── name: length (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[252] > verb:
    │   │   ├── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #329
    │   │   ├── params[0]: this #228 : app$Plank
    │   │   ├── params[1]: grit #229 : @primitives$I64
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[253] > verb:
    │   │   ├── signature: Inn.vacancy() #330
    │   │   ├── params:
    │   │   └── body[0] > abort > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 0 : @concepts$Int
    │   ├── decls[254] > type:
    │   │   ├── name: Larder #335
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[255] > verb:
    │   │   ├── signature: Larder() #336
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Larder
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[256] > verb:
    │   │   ├── signature: @primitives$Unit restockFrom(this app$Larder, U Shelving, U.Item) #337
    │   │   └── body: checked per instance
    │   ├── decls[257] > verb:
    │   │   ├── signature: @primitives$Unit stockedUp(T) #338
    │   │   └── body: checked per instance
    │   ├── decls[258] > verb:
    │   │   ├── signature: @primitives$Unit armed() #339
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: bow #230 : app$Bow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Bow
    │   │   │       ├── ctor: Bow #229
    │   │   │       └── args:
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volley #231 with T = app$Bow
    │   │   │   └── args[0]: bow #230 : app$Bow
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: salvo #243 with T = app$Bow
    │   │   │   └── args[0]: bow #230 : app$Bow
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: app$Scoreboard
    │   │   │   ├── callee: merged #241 with T = app$Scoreboard
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Scoreboard
    │   │   │       ├── ctor: Scoreboard #239
    │   │   │       └── args:
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: buffed #249 with T = app$Medal[@primitives$I64]
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Medal[@primitives$I64]
    │   │   │       ├── ctor: Medal #247 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[5] > let:
    │   │   │   ├── local: longbow #231 : app$Longbow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Longbow
    │   │   │       ├── ctor: Longbow #258
    │   │   │       └── args:
    │   │   ├── body[6] > let:
    │   │   │   ├── local: stag #232 : app$Stag
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Stag
    │   │   │       ├── ctor: Stag #255
    │   │   │       └── args:
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volleyAt #260 with T = app$Longbow, U = app$Stag
    │   │   │   ├── args[0]: longbow #231 : app$Longbow
    │   │   │   └── args[1]: stag #232 : app$Stag
    │   │   ├── body[8] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volleyAt #260 with T = app$Javelin, U = app$Stag
    │   │   │   ├── args[0] > construct:
    │   │   │   │   ├── type: app$Javelin
    │   │   │   │   ├── ctor: Javelin #263
    │   │   │   │   └── args:
    │   │   │   └── args[1]: stag #232 : app$Stag
    │   │   ├── body[9] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: measured #270 with T = app$Ruler
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Ruler
    │   │   │       ├── ctor: Ruler #268
    │   │   │       └── args:
    │   │   ├── body[10] > let:
    │   │   │   ├── local: zeroCount #233 : app$Counted
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Counted
    │   │   │       ├── callee: fromZero #275 with T = app$Counted
    │   │   │       └── args[0]: type app$Counted : Type
    │   │   ├── body[11] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: lodged #281 with T = app$Inn
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Inn
    │   │   │       ├── ctor: Inn #279
    │   │   │       └── args:
    │   │   ├── body[12] > let:
    │   │   │   ├── local: innCap #234 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: capOf #285 with T = app$Inn
    │   │   │       └── args[0]: type app$Inn : Type
    │   │   ├── body[13] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: slashed #297 with T = app$Saber
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Saber
    │   │   │       ├── ctor: Saber #295
    │   │   │       └── args:
    │   │   ├── body[14] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: glazed #306 with T = app$Brooch
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Brooch
    │   │   │       ├── ctor: Brooch #311
    │   │   │       └── args:
    │   │   ├── body[15] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: varnished #309 with T = app$Brooch
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Brooch
    │   │   │       ├── ctor: Brooch #311
    │   │   │       └── args:
    │   │   ├── body[16] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: grained #319 with T = app$Plank
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Plank
    │   │   │       ├── ctor: Plank #328
    │   │   │       └── args:
    │   │   ├── body[17] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: stockedUp #338 with T = app$Larder
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Larder
    │   │   │       ├── ctor: Larder #336
    │   │   │       └── args:
    │   │   ├── body[18] > let:
    │   │   │   ├── local: rooms #236 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: Inn.vacancy #330
    │   │   │       ├── args:
    │   │   │       └── handler:
    │   │   │           ├── binder: full #235 : @primitives$I64
    │   │   │           └── body[0] > resolve: full #235 : @primitives$I64
    │   │   └── body[19] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[259] > verb:
    │   │   ├── signature: @primitives$F64 weighed(T) #340
    │   │   └── body: checked per instance
    │   ├── decls[260] > type:
    │   │   ├── name: Level #341
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[261] > verb:
    │   │   ├── signature: Level(@primitives$I64) #342
    │   │   ├── params[0]: value #237 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Level
    │   │       └── fields[0] > field:
    │   │           ├── name: value (slot 0)
    │   │           └── value: value #237 : @primitives$I64
    │   ├── decls[262] > type:
    │   │   ├── name: Knob #343
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[263] > verb:
    │   │   ├── signature: Knob(app$Level) #344
    │   │   ├── params[0]: level #238 : app$Level
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Knob
    │   │       └── fields[0] > field:
    │   │           ├── name: level (slot 0)
    │   │           └── value: level #238 : app$Level
    │   ├── decls[264] > verb:
    │   │   ├── signature: @primitives$I64 sense(&app$Knob) #345
    │   │   ├── params[0]: knob #239 : &app$Knob
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target: knob #239 : &app$Knob
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[265] > verb:
    │   │   ├── signature: @primitives$Unit turn(this app$Level) mut #346
    │   │   ├── params[0]: this #240 : app$Level
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── target: this #240 : app$Level
    │   │   │   │   └── field: value (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: @operators$add
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── target: this #240 : app$Level
    │   │   │       │   └── field: value (slot 0)
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[266] > verb:
    │   │   ├── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #347
    │   │   ├── params[0]: count #241 : @primitives$I64
    │   │   ├── params[1]: body #242 : @concepts$Block[@primitives$I64]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0]: count #241 : @primitives$I64
    │   │   │   └── args[1]: body #242 : @concepts$Block[@primitives$I64]
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[267] > verb:
    │   │   ├── signature: @primitives$Unit branched(@primitives$Bool) #348
    │   │   ├── params[0]: flag #243 : @primitives$Bool
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #244 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #344
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #245 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #344
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #246 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #344
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #247 : &app$Knob
    │   │   │   └── value: knob #244 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #248 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #345
    │   │   │           └── args[0]: view #247 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #249 : &app$Knob
    │   │   │   └── value: spare #245 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: flag #243 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > assign:
    │   │   │       ├── target: other #249 : &app$Knob
    │   │   │       └── value: third #246 : app$Knob
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #346
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #249 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[8] > assign:
    │   │   │   ├── target: other #249 : &app$Knob
    │   │   │   └── value: view #247 : &app$Knob
    │   │   ├── body[9] > assign:
    │   │   │   ├── target: other #249 : &app$Knob
    │   │   │   └── value: spare #245 : app$Knob
    │   │   ├── body[10] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #346
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #249 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[11] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[268] > verb:
    │   │   ├── signature: @primitives$Unit looped() #349
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #250 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #344
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #251 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #344
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #252 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #344
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #253 : &app$Knob
    │   │   │   └── value: knob #250 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #254 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #345
    │   │   │           └── args[0]: view #253 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #255 : &app$Knob
    │   │   │   └── value: spare #251 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #347
    │   │   │   ├── args[0] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 2 : @concepts$Int
    │   │   │   ├── args[1] > block[0] > do > call:
    │   │   │   │   ├── type: @primitives$Unit
    │   │   │   │   ├── callee: turn #346
    │   │   │   │   └── args[0] > field:
    │   │   │   │       ├── type: app$Level
    │   │   │   │       ├── target: other #255 : &app$Knob
    │   │   │   │       └── field: level (slot 0)
    │   │   │   └── args[1] > block[1] > assign:
    │   │   │       ├── target: other #255 : &app$Knob
    │   │   │       └── value: third #252 : app$Knob
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[269] > type:
    │   │   ├── name: Grip #350
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[270] > verb:
    │   │   ├── signature: Grip(&app$Knob) #351
    │   │   ├── params[0]: knob #256 : &app$Knob
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Grip
    │   │       └── fields[0] > field:
    │   │           ├── name: knob (slot 0)
    │   │           └── value: knob #256 : &app$Knob
    │   ├── decls[271] > verb:
    │   │   ├── signature: @primitives$Unit squeeze(this app$Grip) mut #352
    │   │   ├── params[0]: this #257 : app$Grip
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #346
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: this #257 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[272] > verb:
    │   │   ├── signature: @primitives$Unit gripped() #353
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #258 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #344
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #259 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #344
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #260 : &app$Knob
    │   │   │   └── value: knob #258 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: grip #261 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #351
    │   │   │       └── args[0]: spare #259 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #262 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #345
    │   │   │           └── args[0]: view #260 : &app$Knob
    │   │   ├── body[5] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #346
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: grip #261 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: squeeze #352
    │   │   │   └── args[0]: grip #261 : app$Grip
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[273] > verb:
    │   │   ├── signature: @primitives$I64 feel(app$Grip) #354
    │   │   ├── params[0]: grip #263 : app$Grip
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target > field:
    │   │       │   │   ├── type: &app$Knob
    │   │       │   │   ├── target: grip #263 : app$Grip
    │   │       │   │   └── field: knob (slot 0)
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[274] > verb:
    │   │   ├── signature: @primitives$Unit felt() #355
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #264 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #344
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #265 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #344
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: grip #266 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #351
    │   │   │       └── args[0]: spare #265 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #267 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: feel #354
    │   │   │           └── args[0]: grip #266 : app$Grip
    │   │   ├── body[4] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: app$Level
    │   │   │   │   ├── target: knob #264 : app$Knob
    │   │   │   │   └── field: level (slot 0)
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Level
    │   │   │       ├── ctor: Level #342
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[275] > type:
    │   │   ├── name: Dock #356
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[276] > verb:
    │   │   ├── signature: @primitives$I64 docked(&app$Dock) #357
    │   │   ├── params[0]: dock #268 : &app$Dock
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 1 : @concepts$Int
    │   ├── decls[277] > verb:
    │   │   ├── signature: @primitives$Unit bound() #358
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: dock #269 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: other #270 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #271 : &app$Dock
    │   │   │   └── value: dock #269 : app$Dock
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #272 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: docked #357
    │   │   │           └── args[0]: view #271 : &app$Dock
    │   │   ├── body[4] > let:
    │   │   │   ├── local: n #275 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: other #270 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #273 : app$Level <- full
    │   │   │       │   ├── body[0] > do > call:
    │   │   │       │   │   ├── type: @primitives$Unit
    │   │   │       │   │   ├── callee: turn #346
    │   │   │       │   │   └── args[0]: l #273 : app$Level
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #274 : @primitives$I64 <- empty
    │   │   │           └── body[0] > return: u #274 : @primitives$I64
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[278] > verb:
    │   │   ├── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #359
    │   │   ├── params[0]: this #276 : app$Knob
    │   │   ├── params[1]: other #277 : &app$Knob
    │   │   ├── body[0] > let:
    │   │   │   ├── local: seen #278 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #345
    │   │   │           └── args[0]: other #277 : &app$Knob
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #346
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: this #276 : app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[279] > verb:
    │   │   ├── signature: @primitives$Unit shared() #360
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #279 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #344
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #280 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #344
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: share #359
    │   │   │   ├── args[0]: knob #279 : app$Knob
    │   │   │   └── args[1]: spare #280 : app$Knob
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[280] > verb:
    │   │   ├── signature: @primitives$Unit arms() #361
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #281 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #344
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #282 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #344
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #342
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #283 : &app$Knob
    │   │   │   └── value: knob #281 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #284 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #345
    │   │   │           └── args[0]: view #283 : &app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: other #285 : &app$Knob
    │   │   │   └── value: spare #282 : app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: dock #286 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: empty
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 0 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: n #289 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: dock #286 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #287 : app$Level <- full
    │   │   │       │   ├── body[0] > assign:
    │   │   │       │   │   ├── target: other #285 : &app$Knob
    │   │   │       │   │   └── value: view #283 : &app$Knob
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #288 : @primitives$I64 <- empty
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: turn #346
    │   │   │           │   └── args[0] > field:
    │   │   │           │       ├── type: app$Level
    │   │   │           │       ├── target: other #285 : &app$Knob
    │   │   │           │       └── field: level (slot 0)
    │   │   │           └── body[1] > return: u #288 : @primitives$I64
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[281] > verb:
    │   │   ├── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #362
    │   │   ├── params[0]: n #290 : @primitives$I64
    │   │   └── body[0] > return: n #290 : @primitives$I64
    │   └── decls[282] > verb:
    │       ├── signature: @primitives$Unit settledFirst() #363
    │       ├── params:
    │       ├── body[0] > let:
    │       │   ├── local: knob #291 : app$Knob
    │       │   └── value > construct:
    │       │       ├── type: app$Knob
    │       │       ├── ctor: Knob #344
    │       │       └── args[0] > construct:
    │       │           ├── type: app$Level
    │       │           ├── ctor: Level #342
    │       │           └── args[0] > construct:
    │       │               ├── type: @primitives$I64
    │       │               ├── ctor: @primitives$I64
    │       │               └── args[0]: 1 : @concepts$Int
    │       ├── body[1] > let:
    │       │   ├── local: view #292 : &app$Knob
    │       │   └── value: knob #291 : app$Knob
    │       ├── body[2] > let:
    │       │   ├── local: halved #294 : @primitives$I64
    │       │   └── value > spawn:
    │       │       ├── type: @primitives$I64
    │       │       └── call > call:
    │       │           ├── type: @primitives$I64
    │       │           ├── callee: halving #362
    │       │           ├── args[0] > construct:
    │       │           │   ├── type: @primitives$I64
    │       │           │   ├── ctor: @primitives$I64
    │       │           │   └── args[0]: 4 : @concepts$Int
    │       │           └── handler:
    │       │               ├── binder: e #293 : @primitives$String
    │       │               ├── body[0] > assign:
    │       │               │   ├── target > field:
    │       │               │   │   ├── type: app$Level
    │       │               │   │   ├── target: knob #291 : app$Knob
    │       │               │   │   └── field: level (slot 0)
    │       │               │   └── value > construct:
    │       │               │       ├── type: app$Level
    │       │               │       ├── ctor: Level #342
    │       │               │       └── args[0] > construct:
    │       │               │           ├── type: @primitives$I64
    │       │               │           ├── ctor: @primitives$I64
    │       │               │           └── args[0]: 0 : @concepts$Int
    │       │               └── body[1] > resolve > construct:
    │       │                   ├── type: @primitives$I64
    │       │                   ├── ctor: @primitives$I64
    │       │                   └── args[0]: 0 : @concepts$Int
    │       ├── body[3] > let:
    │       │   ├── local: n #295 : @primitives$I64
    │       │   └── value: halved #294 : @primitives$I64
    │       ├── body[4] > let:
    │       │   ├── local: seen #296 : @primitives$I64
    │       │   └── value > spawn:
    │       │       ├── type: @primitives$I64
    │       │       └── call > call:
    │       │           ├── type: @primitives$I64
    │       │           ├── callee: sense #345
    │       │           └── args[0]: view #292 : &app$Knob
    │       └── body[5] > return > construct:
    │           ├── type: @primitives$Unit
    │           ├── ctor: @primitives$Unit
    │           └── args:
    ├── packages[1] > package:
    │   ├── name: shapes
    │   ├── decls[0] > alias:
    │   │   ├── name: Float #364
    │   │   └── target: @primitives$F64
    │   ├── decls[1] > alias:
    │   │   ├── name: Unit #365
    │   │   └── target: @primitives$Unit
    │   ├── decls[2] > alias:
    │   │   ├── name: String #366
    │   │   └── target: @primitives$String
    │   ├── decls[3] > type:
    │   │   ├── name: Vec2 #367
    │   │   ├── kind: value
    │   │   ├── struct[0]: x : @primitives$F64
    │   │   └── struct[1]: y : @primitives$F64
    │   ├── decls[4] > verb:
    │   │   ├── signature: Vec2(@primitives$F64, @primitives$F64) #368
    │   │   ├── params[0]: x #297 : @primitives$F64
    │   │   ├── params[1]: y #298 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #297 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #298 : @primitives$F64
    │   ├── decls[5] > verb:
    │   │   ├── signature: Vec2.zero() #369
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
    │   │   ├── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #370
    │   │   ├── params[0]: x #301 : @primitives$F64
    │   │   ├── params[1]: y #302 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #301 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #302 : @primitives$F64
    │   ├── decls[7] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #371
    │   │   ├── params[0]: left #303 : shapes$Vec2
    │   │   ├── params[1]: right #304 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #368
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$add
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: left #303 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: right #304 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #303 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #304 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[8] > verb:
    │   │   ├── signature: shapes$Vec2 ~(shapes$Vec2) #372
    │   │   ├── params[0]: value #305 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #368
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$negate
    │   │       │   └── args[0] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: value #305 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$negate
    │   │           └── args[0] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: value #305 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[9] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #373
    │   │   ├── params[0]: left #306 : shapes$Vec2
    │   │   ├── params[1]: right #307 : @concepts$Float
    │   │   └── body[0] > return > op:
    │   │       ├── type: shapes$Vec2
    │   │       ├── op: +
    │   │       ├── impl: + #371
    │   │       ├── left: left #306 : shapes$Vec2
    │   │       └── right > construct:
    │   │           ├── type: shapes$Vec2
    │   │           ├── ctor: Vec2 #376
    │   │           └── args[0]: right #307 : @concepts$Float
    │   ├── decls[10] > verb:
    │   │   ├── signature: @primitives$F64 length(this shapes$Vec2) #374
    │   │   ├── params[0]: this #308 : shapes$Vec2
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$multiply
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: this #308 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: this #308 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$multiply
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: this #308 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: this #308 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[11] > verb:
    │   │   ├── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #375
    │   │   ├── params[0]: this #309 : shapes$Vec2
    │   │   ├── params[1]: by #310 : @primitives$F64
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #309 : shapes$Vec2
    │   │   │   │   └── field: x (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #309 : shapes$Vec2
    │   │   │       │   └── field: x (slot 0)
    │   │   │       └── args[1]: by #310 : @primitives$F64
    │   │   ├── body[1] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #309 : shapes$Vec2
    │   │   │   │   └── field: y (slot 1)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #309 : shapes$Vec2
    │   │   │       │   └── field: y (slot 1)
    │   │   │       └── args[1]: by #310 : @primitives$F64
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[12] > verb:
    │   │   ├── signature: implicit Vec2(@concepts$Float) #376
    │   │   ├── params[0]: value #311 : @concepts$Float
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value > construct:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── ctor: @primitives$F64
    │   │       │       └── args[0]: value #311 : @concepts$Float
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: value #311 : @concepts$Float
    │   ├── decls[13] > type:
    │   │   ├── name: Shape #377
    │   │   ├── kind: reference
    │   │   ├── variant[0]: circle : @primitives$F64
    │   │   ├── variant[1]: square : @primitives$F64
    │   │   └── variant[2]: point : shapes$Vec2
    │   ├── decls[14] > type:
    │   │   ├── name: Corner #378
    │   │   ├── kind: value
    │   │   ├── enum[0]: topLeft
    │   │   ├── enum[1]: topRight
    │   │   ├── enum[2]: bottomLeft
    │   │   └── enum[3]: bottomRight
    │   ├── decls[15] > enum_map:
    │   │   ├── map: shapes$Corner.label #379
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
    │   │   ├── name: Meters #380
    │   │   ├── kind: value
    │   │   └── struct[0]: _value : @primitives$F64
    │   ├── decls[17] > verb:
    │   │   ├── signature: Meters(@primitives$F64) #381
    │   │   ├── params[0]: value #312 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Meters
    │   │       └── fields[0] > field:
    │   │           ├── name: _value (slot 0)
    │   │           └── value: value #312 : @primitives$F64
    │   ├── decls[18] > verb:
    │   │   ├── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #382
    │   │   ├── params[0]: left #313 : shapes$Meters
    │   │   ├── params[1]: right #314 : shapes$Meters
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Meters
    │   │       ├── ctor: Meters #381
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #313 : shapes$Meters
    │   │           │   └── field: _value (slot 0)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #314 : shapes$Meters
    │   │               └── field: _value (slot 0)
    │   ├── decls[19] > verb:
    │   │   ├── signature: @primitives$F64 inFeet(shapes$Meters) #383
    │   │   ├── params[0]: distance #315 : shapes$Meters
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$multiply
    │   │       ├── args[0] > field:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── target: distance #315 : shapes$Meters
    │   │       │   └── field: _value (slot 0)
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 3.28 : @concepts$Float
    │   ├── decls[20] > verb:
    │   │   ├── signature: @primitives$F64 _half(@primitives$F64) #384
    │   │   ├── params[0]: value #316 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$divide
    │   │       ├── args[0]: value #316 : @primitives$F64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 2.0 : @concepts$Float
    │   ├── decls[21] > verb:
    │   │   ├── signature: @primitives$F64 area(&shapes$Shape) #385
    │   │   ├── params[0]: shape #317 : &shapes$Shape
    │   │   └── body[0] > return > match:
    │   │       ├── type: @primitives$F64
    │   │       ├── scrutinees[0]: shape #317 : &shapes$Shape
    │   │       ├── arms[0] > arm:
    │   │       │   ├── patterns[0]: r #318 : @primitives$F64 <- circle
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: @operators$multiply
    │   │       │       ├── args[0]: r #318 : @primitives$F64
    │   │       │       └── args[1]: r #318 : @primitives$F64
    │   │       ├── arms[1] > arm:
    │   │       │   ├── patterns[0]: s #319 : @primitives$F64 <- square
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: _half #384
    │   │       │       └── args[0] > call:
    │   │       │           ├── type: @primitives$F64
    │   │       │           ├── callee: @operators$add
    │   │       │           ├── args[0]: s #319 : @primitives$F64
    │   │       │           └── args[1]: s #319 : @primitives$F64
    │   │       └── arms[2] > arm:
    │   │           ├── patterns[0]: point
    │   │           └── body[0] > return > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: 0.0 : @concepts$Float
    │   ├── decls[22] > verb:
    │   │   ├── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #386
    │   │   └── body: checked per instance
    │   ├── decls[23] > verb:
    │   │   ├── signature: implicit @primitives$String(shapes$Vec2) #387
    │   │   ├── params[0]: v #320 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$String
    │   │       ├── ctor: @primitives$String
    │   │       └── args[0]: "vec2" : @concepts$String
    │   └── decls[24] > verb:
    │       ├── signature: @primitives$F64 heft(shapes$Vec2) #390
    │       ├── params[0]: of #321 : shapes$Vec2
    │       └── body[0] > return > field:
    │           ├── type: @primitives$F64
    │           ├── target: of #321 : shapes$Vec2
    │           └── field: x (slot 0)
    ├── instances[0] > instance:
    │   ├── of: pitchOf #16 with T = app$Lute
    │   ├── params[0]: x #495 : app$Lute
    │   └── body[0] > return: Lute.pitch #14 : @primitives$I64
    ├── instances[1] > instance:
    │   ├── of: volleyed #33 with T = app$Yeoman
    │   ├── params[0]: a #487 : app$Yeoman
    │   ├── body[0] > let:
    │   │   ├── local: b #488 : app$Fletched
    │   │   └── value > call:
    │   │       ├── type: app$Fletched
    │   │       ├── callee: nocked #32
    │   │       └── args[0]: a #487 : app$Yeoman
    │   ├── body[1] > let:
    │   │   ├── local: n #489 : @primitives$I64
    │   │   └── value > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: sharpness #26
    │   │       └── args[0]: b #488 : app$Fletched
    │   └── body[2] > return: n #489 : @primitives$I64
    ├── instances[2] > instance:
    │   ├── of: Butt #35 with T = app$Yeoman
    │   ├── params[0]: a #493 : app$Yeoman
    │   └── body[0] > return > init:
    │       ├── type: app$Butt[app$Yeoman]
    │       ├── fields[0] > field:
    │       │   ├── name: bolt (slot 0)
    │       │   └── value > call:
    │       │       ├── type: app$Fletched
    │       │       ├── callee: nocked #32
    │       │       └── args[0]: a #493 : app$Yeoman
    │       └── fields[1] > field:
    │           ├── name: count (slot 1)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 1 : @concepts$Int
    ├── instances[3] > instance:
    │   ├── of: quivered #36 with T = app$Yeoman
    │   ├── params[0]: b #491 : app$Butt[app$Yeoman]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: sharpness #26
    │       └── args[0] > field:
    │           ├── type: app$Fletched
    │           ├── target: b #491 : app$Butt[app$Yeoman]
    │           └── field: bolt (slot 0)
    ├── instances[4] > instance:
    │   ├── of: each #58 with T = app$Lamp
    │   ├── params[0]: values #481 : &@primitives$ListRef[^app$Lamp]
    │   ├── params[1]: body #482 : @concepts$Block[app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = app$Lamp
    │   │   │   └── args[0]: values #481 : &@primitives$ListRef[^app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #483 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = app$Lamp
    │   │           │   ├── target: values #481 : &@primitives$ListRef[^app$Lamp]
    │   │           │   └── args[0]: position #483 : @primitives$I64
    │   │           └── args[1]: body #482 : @concepts$Block[app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[5] > instance:
    │   ├── of: each #59 with T = app$Lamp
    │   ├── params[0]: values #478 : &@primitives$ListRef[&app$Lamp]
    │   ├── params[1]: body #479 : @concepts$Block[&app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = app$Lamp
    │   │   │   └── args[0]: values #478 : &@primitives$ListRef[&app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #480 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: &app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = app$Lamp
    │   │           │   ├── target: values #478 : &@primitives$ListRef[&app$Lamp]
    │   │           │   └── args[0]: position #480 : @primitives$I64
    │   │           └── args[1]: body #479 : @concepts$Block[&app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[6] > instance:
    │   ├── of: Crate #71 with T = @primitives$I64
    │   ├── params[0]: held #467 : ^@primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Crate[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #467 : @primitives$I64
    ├── instances[7] > instance:
    │   ├── of: Crate #71 with T = app$Gauge
    │   ├── params[0]: held #477 : ^app$Gauge
    │   └── body[0] > return > init:
    │       ├── type: app$Crate[app$Gauge]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #477 : app$Gauge
    ├── instances[8] > instance:
    │   ├── of: Slot #73 with T = @primitives$I64
    │   ├── params[0]: held #473 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Slot[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #473 : @primitives$I64
    ├── instances[9] > instance:
    │   ├── of: Pointer #75 with T = app$Gauge
    │   ├── params[0]: at #470 : &app$Gauge
    │   └── body[0] > return > init:
    │       ├── type: app$Pointer[app$Gauge]
    │       └── fields[0] > field:
    │           ├── name: at (slot 0)
    │           └── value: at #470 : &app$Gauge
    ├── instances[10] > instance:
    │   ├── of: packed #76 with T = @primitives$I64
    │   ├── params[0]: held #475 : ^@primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[@primitives$I64]
    │       ├── ctor: Crate #71 with T = @primitives$I64
    │       └── args[0]: held #475 : @primitives$I64
    ├── instances[11] > instance:
    │   ├── of: packed #76 with T = app$Gauge
    │   ├── params[0]: held #476 : ^app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[app$Gauge]
    │       ├── ctor: Crate #71 with T = app$Gauge
    │       └── args[0]: held #476 : app$Gauge
    ├── instances[12] > instance:
    │   ├── of: slotted #77 with T = @primitives$I64
    │   ├── params[0]: held #471 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Slot[@primitives$I64]
    │       ├── ctor: Slot #73 with T = @primitives$I64
    │       └── args[0]: held #471 : @primitives$I64
    ├── instances[13] > instance:
    │   ├── of: touched #78 with T = app$Gauge
    │   ├── params[0]: at #469 : &app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[14] > instance:
    │   ├── of: widened #79 with T = @primitives$I64
    │   ├── params[0]: held #465 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[@primitives$I64]
    │       ├── ctor: Crate #71 with T = @primitives$I64
    │       └── args[0]: held #465 : @primitives$I64
    ├── instances[15] > instance:
    │   ├── of: forwarded #80 with T = app$Gauge
    │   ├── params[0]: at #463 : &app$Gauge
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: touched #78 with T = app$Gauge
    │       └── args[0]: at #463 : &app$Gauge
    ├── instances[16] > instance:
    │   ├── of: anywhere #81 with T = app$Gauge
    │   ├── params[0]: at #460 : &app$Gauge
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: counted #82 with T = app$Gauge
    │       └── args[0]: at #460 : &app$Gauge
    ├── instances[17] > instance:
    │   ├── of: counted #82 with T = app$Gauge
    │   ├── params[0]: x #462 : app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[18] > instance:
    │   ├── of: weighed #83 with S = @primitives$I64
    │   ├── params[0]: this #457 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[19] > instance:
    │   ├── of: weighed #83 with S = app$Gauge
    │   ├── params[0]: this #458 : app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[20] > instance:
    │   ├── of: matched #95 with T = @concepts$Int
    │   ├── params[0]: a #444 : @concepts$Int
    │   ├── params[1]: b #445 : @concepts$Int
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Bool
    │       ├── callee: @concepts$equal
    │       ├── args[0]: a #444 : @concepts$Int
    │       └── args[1]: b #445 : @concepts$Int
    ├── instances[21] > instance:
    │   ├── of: matched #95 with T = app$Coin
    │   ├── params[0]: a #454 : app$Coin
    │   ├── params[1]: b #455 : app$Coin
    │   └── body[0] > return > coerce:
    │       ├── type: @primitives$Bool
    │       ├── ctor: @primitives$Bool #87
    │       └── value > op:
    │           ├── type: app$Verdict
    │           ├── op: ==
    │           ├── impl: == #90
    │           ├── left: a #454 : app$Coin
    │           └── right: b #455 : app$Coin
    ├── instances[22] > instance:
    │   ├── of: matched #95 with T = app$Dial
    │   ├── params[0]: a #448 : app$Dial
    │   ├── params[1]: b #449 : app$Dial
    │   └── body[0] > return > op:
    │       ├── type: @primitives$Bool
    │       ├── op: ==
    │       ├── impl: == #93
    │       ├── left: a #448 : app$Dial
    │       └── right: b #449 : app$Dial
    ├── instances[23] > instance:
    │   ├── of: matched #95 with T = app$Tab
    │   ├── params[0]: a #433 : app$Tab
    │   ├── params[1]: b #434 : app$Tab
    │   └── body[0] > return > coerce:
    │       ├── type: @primitives$Bool
    │       ├── ctor: @primitives$Bool #103 with T = @primitives$I64
    │       └── value > op:
    │           ├── type: app$Score[@primitives$I64]
    │           ├── op: ==
    │           ├── impl: == #106
    │           ├── left: a #433 : app$Tab
    │           └── right: b #434 : app$Tab
    ├── instances[24] > instance:
    │   ├── of: unmatched #96 with T = @concepts$String
    │   ├── params[0]: a #442 : @concepts$String
    │   ├── params[1]: b #443 : @concepts$String
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Bool
    │       ├── callee: @operators$not
    │       └── args[0] > call:
    │           ├── type: @primitives$Bool
    │           ├── callee: @concepts$equal
    │           ├── args[0]: a #442 : @concepts$String
    │           └── args[1]: b #443 : @concepts$String
    ├── instances[25] > instance:
    │   ├── of: unmatched #96 with T = app$Bag[app$Verdict]
    │   ├── params[0]: a #426 : app$Bag[app$Verdict]
    │   ├── params[1]: b #427 : app$Bag[app$Verdict]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Bool
    │       ├── callee: @operators$not
    │       └── args[0] > coerce:
    │           ├── type: @primitives$Bool
    │           ├── ctor: @primitives$Bool #87
    │           └── value > op:
    │               ├── type: app$Verdict
    │               ├── op: ==
    │               ├── impl: == #109 with T = app$Verdict
    │               ├── left: a #426 : app$Bag[app$Verdict]
    │               └── right: b #427 : app$Bag[app$Verdict]
    ├── instances[26] > instance:
    │   ├── of: unmatched #96 with T = app$Coin
    │   ├── params[0]: a #446 : app$Coin
    │   ├── params[1]: b #447 : app$Coin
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
    │               ├── left: a #446 : app$Coin
    │               └── right: b #447 : app$Coin
    ├── instances[27] > instance:
    │   ├── of: reversed #97 with T = app$Coin
    │   ├── params[0]: a #440 : app$Coin
    │   ├── params[1]: b #441 : app$Coin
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
    │               ├── left: a #440 : app$Coin
    │               └── right: b #441 : app$Coin
    ├── instances[28] > instance:
    │   ├── of: alike #99 with T = app$Coin
    │   ├── params[0]: a #452 : app$Coin
    │   ├── params[1]: b #453 : app$Coin
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Bool
    │       ├── callee: matched #95 with T = app$Coin
    │       ├── args[0]: a #452 : app$Coin
    │       └── args[1]: b #453 : app$Coin
    ├── instances[29] > instance:
    │   ├── of: Score #102 with T = @primitives$I64
    │   ├── params[0]: held #436 : @primitives$Bool
    │   ├── params[1]: tag #437 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Score[@primitives$I64]
    │       ├── fields[0] > field:
    │       │   ├── name: held (slot 0)
    │       │   └── value: held #436 : @primitives$Bool
    │       └── fields[1] > field:
    │           ├── name: tag (slot 1)
    │           └── value: tag #437 : @primitives$I64
    ├── instances[30] > instance:
    │   ├── of: @primitives$Bool #103 with T = @primitives$I64
    │   ├── params[0]: v #435 : app$Score[@primitives$I64]
    │   └── body[0] > return > field:
    │       ├── type: @primitives$Bool
    │       ├── target: v #435 : app$Score[@primitives$I64]
    │       └── field: held (slot 0)
    ├── instances[31] > instance:
    │   ├── of: Bag #108 with T = app$Verdict
    │   ├── params[0]: item #430 : app$Verdict
    │   └── body[0] > return > init:
    │       ├── type: app$Bag[app$Verdict]
    │       └── fields[0] > field:
    │           ├── name: item (slot 0)
    │           └── value: item #430 : app$Verdict
    ├── instances[32] > instance:
    │   ├── of: == #109 with T = app$Verdict
    │   ├── params[0]: left #428 : app$Bag[app$Verdict]
    │   ├── params[1]: right #429 : app$Bag[app$Verdict]
    │   └── body[0] > return > field:
    │       ├── type: app$Verdict
    │       ├── target: left #428 : app$Bag[app$Verdict]
    │       └── field: item (slot 0)
    ├── instances[33] > instance:
    │   ├── of: differ #115 with T = app$Till
    │   ├── params[0]: s #421 : app$Till
    │   ├── params[1]: a #422 : app$Coin
    │   ├── params[2]: b #423 : app$Coin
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
    │               ├── left: a #422 : app$Coin
    │               └── right: b #423 : app$Coin
    ├── instances[34] > instance:
    │   ├── of: Pocket #117 with T = app$Coin
    │   ├── params[0]: probe #417 : app$Coin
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
    │           └── value: probe #417 : app$Coin
    ├── instances[35] > instance:
    │   ├── of: [] #119 with T = app$Coin
    │   ├── params[0]: this #84 : app$Pocket[app$Coin]
    │   ├── params[1]: a #85 : app$Coin
    │   ├── params[2]: b #86 : app$Coin
    │   └── value > subscript:
    │       ├── type: @primitives$I64
    │       ├── impl: @primitives$[] with T = @primitives$I64, n = 2
    │       ├── target > field:
    │       │   ├── type: @primitives$Array[@primitives$I64, 2]
    │       │   ├── target: this #84 : app$Pocket[app$Coin]
    │       │   └── field: slots (slot 0)
    │       └── args[0] > call:
    │           ├── type: @primitives$I64
    │           ├── callee: pick #118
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
    │                       ├── left: a #85 : app$Coin
    │                       └── right: b #86 : app$Coin
    ├── instances[36] > instance:
    │   ├── of: pick #134 with T = @primitives$F64
    │   ├── params[0]: first #402 : @primitives$F64
    │   ├── params[1]: second #403 : @primitives$F64
    │   ├── params[2]: takeFirst #404 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #405 : @primitives$F64
    │   │   └── value: second #403 : @primitives$F64
    │   ├── body[1] > let:
    │   │   ├── local: ran #406 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #127
    │   │       ├── args[0]: takeFirst #404 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #405 : @primitives$F64
    │   │           └── value: first #402 : @primitives$F64
    │   └── body[2] > return: chosen #405 : @primitives$F64
    ├── instances[37] > instance:
    │   ├── of: pick #134 with T = @primitives$I64
    │   ├── params[0]: first #407 : @primitives$I64
    │   ├── params[1]: second #408 : @primitives$I64
    │   ├── params[2]: takeFirst #409 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #410 : @primitives$I64
    │   │   └── value: second #408 : @primitives$I64
    │   ├── body[1] > let:
    │   │   ├── local: ran #411 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #127
    │   │       ├── args[0]: takeFirst #409 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #410 : @primitives$I64
    │   │           └── value: first #407 : @primitives$I64
    │   └── body[2] > return: chosen #410 : @primitives$I64
    ├── instances[38] > instance:
    │   ├── of: Pair #136 with T = @primitives$F64
    │   ├── params[0]: left #412 : @primitives$F64
    │   ├── params[1]: right #413 : @primitives$F64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$F64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #412 : @primitives$F64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #413 : @primitives$F64
    ├── instances[39] > instance:
    │   ├── of: Pair #136 with T = @primitives$I64
    │   ├── params[0]: left #414 : @primitives$I64
    │   ├── params[1]: right #415 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$I64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #414 : @primitives$I64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #415 : @primitives$I64
    ├── instances[40] > instance:
    │   ├── of: leftHalf #137 with T = @primitives$F64
    │   ├── params[0]: pair #400 : app$Pair[@primitives$F64]
    │   └── body[0] > return > field:
    │       ├── type: @primitives$F64
    │       ├── target: pair #400 : app$Pair[@primitives$F64]
    │       └── field: left (slot 0)
    ├── instances[41] > instance:
    │   ├── of: leftHalf #137 with T = @primitives$I64
    │   ├── params[0]: pair #401 : app$Pair[@primitives$I64]
    │   └── body[0] > return > field:
    │       ├── type: @primitives$I64
    │       ├── target: pair #401 : app$Pair[@primitives$I64]
    │       └── field: left (slot 0)
    ├── instances[42] > instance:
    │   ├── of: elementCount #138 with T = @primitives$I64, n = 3
    │   ├── params[0]: values #399 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[43] > instance:
    │   ├── of: measured #139 with n = 3
    │   ├── params[0]: values #398 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[44] > instance:
    │   ├── of: relayed #140 with n = 3
    │   ├── params[0]: values #394 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: measured #139 with n = 3
    │       ├── args[0]: values #394 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: n = 3 : @concepts$Int
    ├── instances[45] > instance:
    │   ├── of: forwarded #141 with count = 3
    │   ├── params[0]: values #393 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: relayed #140 with n = 3
    │       ├── args[0]: values #393 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: count = 3 : @concepts$Int
    ├── instances[46] > instance:
    │   ├── of: sizedLike #142 with n = 3
    │   ├── params[0]: values #395 : @primitives$Array[@primitives$I64, 3]
    │   ├── body[0] > let:
    │   │   ├── local: measure #397 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │   └── value > lambda:
    │   │       ├── type: [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │       ├── params[0]: held #396 : @primitives$Array[@primitives$I64, 3]
    │   │       └── body[0] > return > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: n = 3 : @concepts$Int
    │   └── body[1] > return > call_value:
    │       ├── type: @primitives$I64
    │       ├── callee: measure #397 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │       └── args[0]: values #395 : @primitives$Array[@primitives$I64, 3]
    ├── instances[47] > instance:
    │   ├── of: Holder #151 with T = @primitives$I64
    │   ├── params[0]: item #392 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Holder[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: item (slot 0)
    │           └── value: item #392 : @primitives$I64
    ├── instances[48] > instance:
    │   ├── of: relayed #152 with T = @primitives$I64
    │   ├── params[0]: seed #390 : ^@primitives$I64
    │   ├── body[0] > let:
    │   │   ├── local: kept #391 : @primitives$I64
    │   │   └── value: seed #390 : @primitives$I64
    │   └── body[1] > return: kept #391 : @primitives$I64
    ├── instances[49] > instance:
    │   ├── of: relayed #152 with T = shapes$Shape
    │   ├── params[0]: seed #388 : ^shapes$Shape
    │   ├── body[0] > let:
    │   │   ├── local: kept #389 : ^shapes$Shape
    │   │   └── value: seed #388 : shapes$Shape
    │   └── body[1] > return: kept #389 : shapes$Shape
    ├── instances[50] > instance:
    │   ├── of: zeroed #153 with T = app$Grain
    │   ├── params[0]: like #384 : app$Grain
    │   ├── body[0] > let:
    │   │   ├── local: made #385 : app$Grain
    │   │   └── value > construct:
    │   │       ├── type: app$Grain
    │   │       ├── ctor: Grain #165
    │   │       └── args[0]: 0 : @concepts$Int
    │   └── body[1] > return: made #385 : app$Grain
    ├── instances[51] > instance:
    │   ├── of: Pair.zeros #166 with T = app$Grain
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[app$Grain]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value > construct:
    │       │       ├── type: app$Grain
    │       │       ├── ctor: Grain #165
    │       │       └── args[0]: 0 : @concepts$Int
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value > construct:
    │               ├── type: app$Grain
    │               ├── ctor: Grain #165
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[52] > instance:
    │   ├── of: Rack #170 with T = @primitives$I64
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Rack[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: duos (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[^app$Duo[@primitives$I64]]
    │               ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │               └── args[0]: type ^app$Duo[@primitives$I64] : Type
    ├── instances[53] > instance:
    │   ├── of: Tally #171 with T = @primitives$Array[@primitives$I64, 4], n = 4
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[@primitives$Array[@primitives$I64, 4], 4]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[54] > instance:
    │   ├── of: Tally #171 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[55] > instance:
    │   ├── of: Tally #171 with T = [@primitives$I64|@primitives$F64], n = 1
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[[@primitives$I64|@primitives$F64], 1]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[56] > instance:
    │   ├── of: Tally #171 with T = app$Duo[&shapes$Shape], n = 3
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[app$Duo[&shapes$Shape], 3]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[57] > instance:
    │   ├── of: Tally #172 with T = shapes$Shape, n = 2
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[&shapes$Shape, 2]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[58] > instance:
    │   ├── of: Grid #174 with T = @primitives$I64, n = 4
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Grid[@primitives$I64, 4]
    │       └── fields[0] > field:
    │           ├── name: rows (slot 0)
    │           └── value > construct:
    │               ├── type: app$Tally[@primitives$Array[@primitives$I64, 4], 4]
    │               ├── ctor: Tally #171 with T = @primitives$Array[@primitives$I64, 4], n = 4
    │               ├── args[0]: type @primitives$Array[@primitives$I64, 4] : Type
    │               └── args[1]: n = 4 : @concepts$Int
    ├── instances[59] > instance:
    │   ├── of: emptyOf #176 with T = [@primitives$I64|@primitives$F64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │       ├── ctor: @primitives$ListRef with T = [@primitives$I64|@primitives$F64]
    │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    ├── instances[60] > instance:
    │   ├── of: emptyOf #177 with T = app$Duo[&shapes$Shape]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[^app$Duo[&shapes$Shape]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[&shapes$Shape]
    │       └── args[0]: type ^app$Duo[&shapes$Shape] : Type
    ├── instances[61] > instance:
    │   ├── of: emptyOf #177 with T = app$Duo[@primitives$I64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[^app$Duo[@primitives$I64]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │       └── args[0]: type ^app$Duo[@primitives$I64] : Type
    ├── instances[62] > instance:
    │   ├── of: zeroOf #178 with T = app$Grain
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: app$Grain
    │       ├── ctor: Grain #165
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[63] > instance:
    │   ├── of: sized #179 with T = app$Duo[@primitives$F64]
    │   ├── params[0]: this #378 : @primitives$I64
    │   └── body[0] > return: this #378 : @primitives$I64
    ├── instances[64] > instance:
    │   ├── of: sized #180 with T = shapes$Shape
    │   ├── params[0]: this #381 : @primitives$I64
    │   └── body[0] > return: this #381 : @primitives$I64
    ├── instances[65] > instance:
    │   ├── of: bump #181 with T = app$Duo[@primitives$I64]
    │   ├── params[0]: this #380 : @primitives$I64
    │   ├── body[0] > assign:
    │   │   ├── target: this #380 : @primitives$I64
    │   │   └── value > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0]: this #380 : @primitives$I64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 1 : @concepts$Int
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[66] > instance:
    │   ├── of: spin #187 with T = @primitives$I64
    │   ├── params[0]: n #373 : @primitives$I64
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: spin #187 with T = @primitives$I64
    │       ├── args[0]: type @primitives$I64 : Type
    │       └── args[1]: n #373 : @primitives$I64
    ├── instances[67] > instance:
    │   ├── of: markOf #196 with T = app$Mark
    │   ├── params[0]: value #372 : app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[68] > instance:
    │   ├── of: keptOf #197 with T = app$Mark
    │   ├── params[0]: value #371 : &app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[69] > instance:
    │   ├── of: modeNamed #198 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[70] > instance:
    │   ├── of: modeNamed #199 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[71] > instance:
    │   ├── of: modeNamed #200 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 3 : @concepts$Int
    ├── instances[72] > instance:
    │   ├── of: storedBy #203 with T = @primitives$I64
    │   ├── params[0]: value #370 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[73] > instance:
    │   ├── of: storedBy #204 with T = app$Mark
    │   ├── params[0]: value #369 : ^app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[74] > instance:
    │   ├── of: listed #206 with T = app$Mark
    │   ├── params[0]: values #368 : &@primitives$ListRef[^app$Mark]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 3 : @concepts$Int
    ├── instances[75] > instance:
    │   ├── of: listed #207 with T = app$Mark
    │   ├── params[0]: values #367 : &@primitives$ListRef[&app$Mark]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[76] > instance:
    │   ├── of: Armory #212 with T = app$Arrow
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Armory[app$Arrow]
    │       └── fields[0] > field:
    │           ├── name: racks (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[^app$Arrow]
    │               ├── ctor: @primitives$ListRef with T = app$Arrow
    │               └── args[0]: type ^app$Arrow : Type
    ├── instances[77] > instance:
    │   ├── of: Armory #213 with T = app$Arrow
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Armory[&app$Arrow]
    │       └── fields[0] > field:
    │           ├── name: racks (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[&app$Arrow]
    │               ├── ctor: @primitives$ListRef with T = app$Arrow
    │               └── args[0]: type &app$Arrow : Type
    ├── instances[78] > instance:
    │   ├── of: tallied #222 with T = @primitives$I64
    │   ├── params[0]: values #366 : &@primitives$ListRef[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = @primitives$I64
    │       └── args[0]: values #366 : &@primitives$ListRef[@primitives$I64]
    ├── instances[79] > instance:
    │   ├── of: tallied #223 with T = app$Arrow
    │   ├── params[0]: values #365 : &@primitives$ListRef[^app$Arrow]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = app$Arrow
    │       └── args[0]: values #365 : &@primitives$ListRef[^app$Arrow]
    ├── instances[80] > instance:
    │   ├── of: tallied #224 with T = app$Arrow
    │   ├── params[0]: values #364 : &@primitives$ListRef[&app$Arrow]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = app$Arrow
    │       └── args[0]: values #364 : &@primitives$ListRef[&app$Arrow]
    ├── instances[81] > instance:
    │   ├── of: volley #231 with T = app$Bow
    │   ├── params[0]: this #363 : app$Bow
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: fire #230
    │   │   └── args[0]: this #363 : app$Bow
    │   ├── body[1] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: fire #230
    │   │   └── args[0]: this #363 : app$Bow
    │   └── body[2] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[82] > instance:
    │   ├── of: merged #241 with T = app$Scoreboard
    │   ├── params[0]: x #359 : app$Scoreboard
    │   └── body[0] > return > op:
    │       ├── type: app$Scoreboard
    │       ├── op: +
    │       ├── impl: + #240
    │       ├── left: x #359 : app$Scoreboard
    │       └── right: x #359 : app$Scoreboard
    ├── instances[83] > instance:
    │   ├── of: salvo #243 with T = app$Bow
    │   ├── params[0]: this #361 : app$Bow
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: volley #231 with T = app$Bow
    │   │   └── args[0]: this #361 : app$Bow
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[84] > instance:
    │   ├── of: Medal #247 with T = @primitives$I64
    │   ├── params[0]: held #357 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Medal[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #357 : @primitives$I64
    ├── instances[85] > instance:
    │   ├── of: shine #248 with T = @primitives$I64
    │   ├── params[0]: this #356 : app$Medal[@primitives$I64]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[86] > instance:
    │   ├── of: buffed #249 with T = app$Medal[@primitives$I64]
    │   ├── params[0]: x #355 : app$Medal[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: shine #248 with T = @primitives$I64
    │       └── args[0]: x #355 : app$Medal[@primitives$I64]
    ├── instances[87] > instance:
    │   ├── of: hunt #259 with U = app$Stag
    │   ├── params[0]: this #352 : app$Longbow
    │   ├── params[1]: target #353 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: spotted #256
    │       └── args[0]: target #353 : app$Stag
    ├── instances[88] > instance:
    │   ├── of: volleyAt #260 with T = app$Javelin, U = app$Stag
    │   ├── params[0]: this #342 : app$Javelin
    │   ├── params[1]: at #343 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: hunt #264 with U = app$Stag
    │       ├── args[0]: this #342 : app$Javelin
    │       └── args[1]: at #343 : app$Stag
    ├── instances[89] > instance:
    │   ├── of: volleyAt #260 with T = app$Longbow, U = app$Stag
    │   ├── params[0]: this #348 : app$Longbow
    │   ├── params[1]: at #349 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: hunt #259 with U = app$Stag
    │       ├── args[0]: this #348 : app$Longbow
    │       └── args[1]: at #349 : app$Stag
    ├── instances[90] > instance:
    │   ├── of: hunt #264 with U = app$Stag
    │   ├── params[0]: this #346 : app$Javelin
    │   ├── params[1]: target #347 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: spotted #256
    │       └── args[0]: target #347 : app$Stag
    ├── instances[91] > instance:
    │   ├── of: measured #270 with T = app$Ruler
    │   ├── params[0]: x #339 : app$Ruler
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[92] > instance:
    │   ├── of: fromZero #275 with T = app$Counted
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: app$Counted
    │       ├── ctor: Counted #274
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[93] > instance:
    │   ├── of: lodged #281 with T = app$Inn
    │   ├── params[0]: x #337 : app$Inn
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[94] > instance:
    │   ├── of: capOf #285 with T = app$Inn
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: Inn.cap #284
    │       └── args:
    ├── instances[95] > instance:
    │   ├── of: slashed #297 with T = app$Saber
    │   ├── params[0]: b #335 : app$Saber
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[96] > instance:
    │   ├── of: buffedUp #305 with T = app$Brooch
    │   ├── params[0]: x #333 : app$Brooch
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[97] > instance:
    │   ├── of: glazed #306 with T = app$Brooch
    │   ├── params[0]: x #331 : app$Brooch
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: burnish #312
    │   │   └── args[0]: x #331 : app$Brooch
    │   ├── body[1] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: rub #313
    │   │   ├── args[0]: x #331 : app$Brooch
    │   │   └── args[1] > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 2 : @concepts$Int
    │   ├── body[2] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: buffedUp #305 with T = app$Brooch
    │   │   └── args[0]: x #331 : app$Brooch
    │   └── body[3] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[98] > instance:
    │   ├── of: varnished #309 with T = app$Brooch
    │   ├── params[0]: x #329 : app$Brooch
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: burnish #312
    │   │   └── args[0]: x #329 : app$Brooch
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[99] > instance:
    │   ├── of: combed #318 with T = app$Plank
    │   ├── params[0]: x #327 : app$Plank
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: sand #329
    │   │   ├── args[0]: x #327 : app$Plank
    │   │   └── args[1] > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 80 : @concepts$Int
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[100] > instance:
    │   ├── of: grained #319 with T = app$Plank
    │   ├── params[0]: x #325 : app$Plank
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: combed #318 with T = app$Plank
    │       └── args[0]: x #325 : app$Plank
    ├── instances[101] > instance:
    │   ├── of: stockedUp #338 with T = app$Larder
    │   ├── params[0]: x #323 : app$Larder
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    └── instances[102] > instance:
        ├── of: drive #386 with S = app$Steps
        ├── params[0]: this #374 : app$Steps
        ├── params[1]: step #375 : [@primitives$Bool|this app$Steps] mut
        ├── body[0] > do > call:
        │   ├── type: @primitives$Unit
        │   ├── callee: @controlflow$work with S = app$Steps, R = @primitives$Bool
        │   ├── args[0]: this #374 : app$Steps
        │   ├── args[1]: step #375 : [@primitives$Bool|this app$Steps] mut
        │   └── args[2] > lambda:
        │       ├── type: [@primitives$Bool|@primitives$Bool]
        │       ├── params[0]: result #376 : @primitives$Bool
        │       └── body[0] > return: result #376 : @primitives$Bool
        └── body[1] > return > construct:
            ├── type: @primitives$Unit
            ├── ctor: @primitives$Unit
            └── args:
