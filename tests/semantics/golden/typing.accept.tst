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
    │   │   │   ├── callee: times #322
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
    │   │   │   ├── callee: times #322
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
    │   │   │   ├── callee: times #322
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
    │   │   ├── signature: @primitives$Bool matched(T, T) #94
    │   │   └── body: checked per instance
    │   ├── decls[72] > verb:
    │   │   ├── signature: @primitives$Bool alike(T, T) #96
    │   │   └── body: checked per instance
    │   ├── decls[73] > verb:
    │   │   ├── signature: @primitives$Unit compared() #97
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: coins #55 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: alike #96 with T = app$Coin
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
    │   │   │   ├── local: dials #56 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: matched #94 with T = app$Dial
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
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[74] > alias:
    │   │   ├── name: Int #98
    │   │   └── target: @primitives$I64
    │   ├── decls[75] > alias:
    │   │   ├── name: Float #99
    │   │   └── target: @primitives$F64
    │   ├── decls[76] > alias:
    │   │   ├── name: Bool #100
    │   │   └── target: @primitives$Bool
    │   ├── decls[77] > alias:
    │   │   ├── name: Unit #101
    │   │   └── target: @primitives$Unit
    │   ├── decls[78] > alias:
    │   │   ├── name: String #102
    │   │   └── target: @primitives$String
    │   ├── decls[79] > alias:
    │   │   ├── name: Array #103
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[80] > verb:
    │   │   ├── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #104
    │   │   ├── params[0]: condition #57 : @primitives$Bool
    │   │   ├── params[1]: body #58 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: condition #57 : @primitives$Bool
    │   │   │   └── args[1]: body #58 : @concepts$Block[@primitives$Unit]
    │   │   └── body[1] > return: condition #57 : @primitives$Bool
    │   ├── decls[81] > verb:
    │   │   ├── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #105
    │   │   ├── params[0]: this #59 : @primitives$Bool
    │   │   ├── params[1]: condition #60 : @primitives$Bool
    │   │   ├── params[2]: body #61 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$conjoin
    │   │   │   │   ├── args[0] > call:
    │   │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   │   ├── callee: @operators$not
    │   │   │   │   │   └── args[0]: this #59 : @primitives$Bool
    │   │   │   │   └── args[1]: condition #60 : @primitives$Bool
    │   │   │   └── args[1]: body #61 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[1] > assign:
    │   │   │   ├── target: this #59 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$disjoin
    │   │   │       ├── args[0]: this #59 : @primitives$Bool
    │   │   │       └── args[1]: condition #60 : @primitives$Bool
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[82] > verb:
    │   │   ├── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #106
    │   │   ├── params[0]: this #62 : @primitives$Bool
    │   │   ├── params[1]: body #63 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$not
    │   │   │   │   └── args[0]: this #62 : @primitives$Bool
    │   │   │   └── args[1]: body #63 : @concepts$Block[@primitives$Unit]
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[83] > verb:
    │   │   ├── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #107
    │   │   ├── params[0]: this #64 : @primitives$I64
    │   │   ├── params[1]: end #65 : @primitives$I64
    │   │   ├── params[2]: body #66 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── callee: @operators$add
    │   │   │   │   ├── args[0] > call:
    │   │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   │   ├── callee: @operators$add
    │   │   │   │   │   ├── args[0]: end #65 : @primitives$I64
    │   │   │   │   │   └── args[1] > call:
    │   │   │   │   │       ├── type: @primitives$I64
    │   │   │   │   │       ├── callee: @operators$negate
    │   │   │   │   │       └── args[0]: this #64 : @primitives$I64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 1 : @concepts$Int
    │   │   │   ├── args[1] > block[0] > do > call:
    │   │   │   │   ├── type: @primitives$Unit
    │   │   │   │   ├── callee: @controlflow$branch
    │   │   │   │   ├── args[0]: true : @primitives$Bool
    │   │   │   │   └── args[1]: body #66 : @concepts$Block[@primitives$Unit]
    │   │   │   └── args[1] > block[1] > assign:
    │   │   │       ├── target: this #64 : @primitives$I64
    │   │   │       └── value > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0]: this #64 : @primitives$I64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[84] > verb:
    │   │   ├── signature: @primitives$Unit say(@primitives$String) #108
    │   │   ├── params[0]: text #67 : @primitives$String
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @runtime$print
    │   │   │   ├── args[0]: @program$console : @runtime$Console
    │   │   │   └── args[1]: text #67 : @primitives$String
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[85] > verb:
    │   │   ├── signature: T pick(T, T, @primitives$Bool) #109
    │   │   └── body: checked per instance
    │   ├── decls[86] > type:
    │   │   ├── name: Pair #110
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[87] > verb:
    │   │   ├── signature: Pair(T, T) #111
    │   │   └── body: checked per instance
    │   ├── decls[88] > verb:
    │   │   ├── signature: T leftHalf(app$Pair[T]) #112
    │   │   └── body: checked per instance
    │   ├── decls[89] > verb:
    │   │   ├── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #113
    │   │   └── body: checked per instance
    │   ├── decls[90] > verb:
    │   │   ├── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #114
    │   │   └── body: checked per instance
    │   ├── decls[91] > verb:
    │   │   ├── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #115
    │   │   └── body: checked per instance
    │   ├── decls[92] > verb:
    │   │   ├── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #116
    │   │   └── body: checked per instance
    │   ├── decls[93] > verb:
    │   │   ├── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #117
    │   │   └── body: checked per instance
    │   ├── decls[94] > verb:
    │   │   ├── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #118
    │   │   ├── params[0]: x #68 : @concepts$Int
    │   │   ├── params[1]: y #69 : @concepts$Int
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$I64]
    │   │       ├── ctor: Pair #111 with T = @primitives$I64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── ctor: @primitives$I64
    │   │       │   └── args[0]: x #68 : @concepts$Int
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: y #69 : @concepts$Int
    │   ├── decls[95] > verb:
    │   │   ├── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #119
    │   │   ├── params[0]: x #70 : @concepts$Float
    │   │   ├── params[1]: y #71 : @concepts$Float
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$F64]
    │   │       ├── ctor: Pair #111 with T = @primitives$F64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── ctor: @primitives$F64
    │   │       │   └── args[0]: x #70 : @concepts$Float
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: y #71 : @concepts$Float
    │   ├── decls[96] > verb:
    │   │   ├── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #120
    │   │   ├── params[0]: numerator #72 : @primitives$F64
    │   │   ├── params[1]: denominator #73 : @primitives$F64
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Bool
    │   │   │   ├── callee: if #104
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$equal
    │   │   │   │   ├── args[0]: denominator #73 : @primitives$F64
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
    │   │   │   ├── callee: if #104
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$lessThan
    │   │   │   │   ├── args[0]: denominator #73 : @primitives$F64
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
    │   │       ├── args[0]: numerator #72 : @primitives$F64
    │   │       └── args[1]: denominator #73 : @primitives$F64
    │   ├── decls[97] > type:
    │   │   ├── name: Crew #121
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[98] > verb:
    │   │   ├── signature: Crew(^shapes$Shape, &shapes$Shape) #122
    │   │   ├── params[0]: lead #74 : ^shapes$Shape
    │   │   ├── params[1]: backup #75 : &shapes$Shape
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Crew
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: lead (slot 0)
    │   │       │   └── value: lead #74 : shapes$Shape
    │   │       └── fields[1] > field:
    │   │           ├── name: backup (slot 1)
    │   │           └── value: backup #75 : &shapes$Shape
    │   ├── decls[99] > verb:
    │   │   ├── signature: ^shapes$Shape grown(^shapes$Shape) #123
    │   │   ├── params[0]: shape #76 : ^shapes$Shape
    │   │   ├── body[0] > let:
    │   │   │   ├── local: kept #77 : ^shapes$Shape
    │   │   │   └── value: shape #76 : shapes$Shape
    │   │   └── body[1] > return: kept #77 : shapes$Shape
    │   ├── decls[100] > verb:
    │   │   ├── signature: &shapes$Shape leadOf(&app$Crew) #124
    │   │   ├── params[0]: crew #78 : &app$Crew
    │   │   └── body[0] > return > field:
    │   │       ├── type: shapes$Shape
    │   │       ├── target: crew #78 : &app$Crew
    │   │       └── field: lead (slot 0)
    │   ├── decls[101] > type:
    │   │   ├── name: Holder #125
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[102] > verb:
    │   │   ├── signature: Holder(T) #126
    │   │   └── body: checked per instance
    │   ├── decls[103] > verb:
    │   │   ├── signature: ^T relayed(^T) #127
    │   │   └── body: checked per instance
    │   ├── decls[104] > verb:
    │   │   ├── signature: ^T zeroed(T) #128
    │   │   └── body: checked per instance
    │   ├── decls[105] > verb:
    │   │   ├── signature: @primitives$String describe(shapes$Corner) #129
    │   │   ├── params[0]: corner #79 : shapes$Corner
    │   │   └── body[0] > return > match:
    │   │       ├── type: @primitives$String
    │   │       ├── scrutinees[0]: corner #79 : shapes$Corner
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
    │   ├── decls[106] > verb:
    │   │   ├── signature: @primitives$Unit?@primitives$String main() #130
    │   │   ├── params:
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #108
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "hello" : @concepts$String
    │   │   ├── body[1] > let:
    │   │   │   ├── local: origin #80 : shapes$Vec2
    │   │   │   └── value > construct:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2.zero #344
    │   │   │       └── args:
    │   │   ├── body[2] > let:
    │   │   │   ├── local: moved #81 : shapes$Vec2
    │   │   │   └── value > op:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── op: +
    │   │   │       ├── impl: + #348
    │   │   │       ├── left: origin #80 : shapes$Vec2
    │   │   │       └── right: 3.0 : @concepts$Float
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: scale #350
    │   │   │   ├── args[0]: moved #81 : shapes$Vec2
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── ctor: @primitives$F64
    │   │   │       └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[4] > let:
    │   │   │   ├── local: flat #82 : shapes$Vec2
    │   │   │   └── value > construct_fields:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2 #345
    │   │   │       └── fields[0] > field:
    │   │   │           ├── name: x (slot 0)
    │   │   │           └── value > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 1.0 : @concepts$Float
    │   │   ├── body[5] > let:
    │   │   │   ├── local: size #83 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: length #349
    │   │   │       └── args[0]: moved #81 : shapes$Vec2
    │   │   ├── body[6] > let:
    │   │   │   ├── local: shape #84 : shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[7] > let:
    │   │   │   ├── local: covered #85 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: area #360
    │   │   │       └── args[0]: shape #84 : shapes$Shape
    │   │   ├── body[8] > let:
    │   │   │   ├── local: radius #86 : @primitives$F64
    │   │   │   └── value > case_read:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── target: shape #84 : shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── handler:
    │   │   │           ├── binder: none
    │   │   │           └── body[0] > resolve > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.0 : @concepts$Float
    │   │   ├── body[9] > let:
    │   │   │   ├── local: half #88 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: safeDivide #120
    │   │   │       ├── args[0]: covered #85 : @primitives$F64
    │   │   │       ├── args[1] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 2.0 : @concepts$Float
    │   │   │       └── handler:
    │   │   │           ├── binder: reason #87 : @primitives$String
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: say #108
    │   │   │           │   └── args[0]: reason #87 : @primitives$String
    │   │   │           └── body[1] > resolve > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.0 : @concepts$Float
    │   │   ├── body[10] > let:
    │   │   │   ├── local: picked #89 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: pick #109 with T = @primitives$I64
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
    │   │   │   ├── local: chance #90 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: pick #109 with T = @primitives$F64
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
    │   │   │   ├── local: pair #91 : app$Pair[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── ctor: Pair #111 with T = @primitives$I64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 3 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[13] > let:
    │   │   │   ├── local: total #92 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: leftHalf #112 with T = @primitives$I64
    │   │   │       └── args[0]: pair #91 : app$Pair[@primitives$I64]
    │   │   ├── body[14] > let:
    │   │   │   ├── local: floats #93 : app$Pair[@primitives$F64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── ctor: Pair #111 with T = @primitives$F64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 1.0 : @concepts$Float
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[15] > let:
    │   │   │   ├── local: both #94 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: leftHalf #112 with T = @primitives$F64
    │   │   │       └── args[0]: floats #93 : app$Pair[@primitives$F64]
    │   │   ├── body[16] > let:
    │   │   │   ├── local: grainZeros #95 : app$Pair[app$Grain]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[app$Grain]
    │   │   │       ├── ctor: Pair.zeros #141 with T = app$Grain
    │   │   │       └── args[0]: type app$Grain : Type
    │   │   ├── body[17] > let:
    │   │   │   ├── local: spare #96 : ^shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 1.0 : @concepts$Float
    │   │   ├── body[18] > assign:
    │   │   │   ├── target: spare #96 : shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── callee: grown #123
    │   │   │       └── args[0]: spare #96 : shapes$Shape
    │   │   ├── body[19] > let:
    │   │   │   ├── local: crew #97 : app$Crew
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Crew
    │   │   │       ├── ctor: Crew #122
    │   │   │       ├── args[0]: spare #96 : shapes$Shape
    │   │   │       └── args[1]: shape #84 : shapes$Shape
    │   │   ├── body[20] > let:
    │   │   │   ├── local: lead #98 : &shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: &shapes$Shape
    │   │   │       ├── callee: leadOf #124
    │   │   │       └── args[0]: crew #97 : app$Crew
    │   │   ├── body[21] > let:
    │   │   │   ├── local: shapes #99 : @primitives$ArrayRef[shapes$Shape, 2]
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
    │   │   │   ├── local: second #100 : &shapes$Shape
    │   │   │   └── value > subscript:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── impl: @primitives$[] with T = shapes$Shape, n = 2
    │   │   │       ├── target: shapes #99 : @primitives$ArrayRef[shapes$Shape, 2]
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[23] > let:
    │   │   │   ├── local: tiles #103 : @primitives$ArrayRef[@primitives$I64, 4]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[@primitives$I64, 4]
    │   │   │       ├── ctor: @primitives$ArrayRef.fill with T = @primitives$I64, n = 4, I = @primitives$I64
    │   │   │       ├── args[0]: 4 : @concepts$Int
    │   │   │       ├── args[1] > lambda:
    │   │   │       │   ├── type: [@primitives$I64|@primitives$I64]
    │   │   │       │   ├── params[0]: n #101 : @primitives$I64
    │   │   │       │   └── body[0] > return > call:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── callee: @operators$multiply
    │   │   │       │       ├── args[0]: n #101 : @primitives$I64
    │   │   │       │       └── args[1]: n #101 : @primitives$I64
    │   │   │       └── args[2] > lambda:
    │   │   │           ├── type: [@primitives$I64|@primitives$I64]
    │   │   │           ├── params[0]: position #102 : @primitives$I64
    │   │   │           └── body[0] > return: position #102 : @primitives$I64
    │   │   ├── body[24] > let:
    │   │   │   ├── local: corners #104 : @primitives$ArrayRef[@primitives$I64, 2]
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
    │   │   │   ├── local: leads #105 : @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.refs with T = shapes$Shape, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[&shapes$Shape, 2]
    │   │   │           ├── items[0]: lead #98 : &shapes$Shape
    │   │   │           └── items[1]: second #100 : &shapes$Shape
    │   │   ├── body[26] > let:
    │   │   │   ├── local: pointed #106 : @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.refs with T = shapes$Shape, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[&shapes$Shape, 2]
    │   │   │           ├── items[0]: shape #84 : shapes$Shape
    │   │   │           └── items[1]: lead #98 : &shapes$Shape
    │   │   ├── body[27] > let:
    │   │   │   ├── local: numbers #107 : @primitives$Array[@primitives$I64, 3]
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
    │   │   │   ├── local: first #108 : @primitives$I64
    │   │   │   └── value > subscript:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── impl: @primitives$[] with T = @primitives$I64, n = 3
    │   │   │       ├── target: numbers #107 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[29] > let:
    │   │   │   ├── local: length #109 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: elementCount #113 with T = @primitives$I64, n = 3
    │   │   │       └── args[0]: numbers #107 : @primitives$Array[@primitives$I64, 3]
    │   │   ├── body[30] > let:
    │   │   │   ├── local: sized #110 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: measured #114 with n = 3
    │   │   │       ├── args[0]: numbers #107 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[31] > let:
    │   │   │   ├── local: like #111 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sizedLike #117 with n = 3
    │   │   │       ├── args[0]: numbers #107 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[32] > let:
    │   │   │   ├── local: passed #112 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: forwarded #116 with count = 3
    │   │   │       ├── args[0]: numbers #107 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[33] > let:
    │   │   │   ├── local: ints #113 : app$Pair[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── callee: pairOf #118
    │   │   │       ├── args[0]: 2 : @concepts$Int
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[34] > let:
    │   │   │   ├── local: decimals #114 : app$Pair[@primitives$F64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── callee: pairOf #119
    │   │   │       ├── args[0]: 2.5 : @concepts$Float
    │   │   │       └── args[1]: 3.5 : @concepts$Float
    │   │   ├── body[35] > let:
    │   │   │   ├── local: label #115 : @primitives$String
    │   │   │   └── value > map_read:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── target: .topLeft : shapes$Corner
    │   │   │       └── map: label #354
    │   │   ├── body[36] > let:
    │   │   │   ├── local: named #116 : @primitives$String
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String #362
    │   │   │       └── args[0]: moved #81 : shapes$Vec2
    │   │   ├── body[37] > let:
    │   │   │   ├── local: stopped #117 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: if #104
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$Bool
    │   │   │       │   ├── callee: @operators$not
    │   │   │       │   └── args[0]: true : @primitives$Bool
    │   │   │       └── args[1] > block[0] > abort: named #116 : @primitives$String
    │   │   ├── body[38] > let:
    │   │   │   ├── local: side #118 : @primitives$String
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── callee: describe #129
    │   │   │       └── args[0]: .bottomRight : shapes$Corner
    │   │   ├── body[39] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #108
    │   │   │   └── args[0]: side #118 : @primitives$String
    │   │   ├── body[40] > let:
    │   │   │   ├── local: i #119 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 1 : @concepts$Int
    │   │   ├── body[41] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: to #107
    │   │   │   ├── args[0]: i #119 : @primitives$I64
    │   │   │   ├── args[1] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 3 : @concepts$Int
    │   │   │   └── args[2] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #108
    │   │   │       └── args[0] > call:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── callee: describe #129
    │   │   │           └── args[0]: .topLeft : shapes$Corner
    │   │   ├── body[42] > let:
    │   │   │   ├── local: double #121 : [@primitives$F64|@primitives$F64]
    │   │   │   └── value > lambda:
    │   │   │       ├── type: [@primitives$F64|@primitives$F64]
    │   │   │       ├── params[0]: value #120 : @primitives$F64
    │   │   │       └── body[0] > return > call:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── callee: @operators$multiply
    │   │   │           ├── args[0]: value #120 : @primitives$F64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[43] > let:
    │   │   │   ├── local: doubled #122 : @primitives$F64
    │   │   │   └── value > call_value:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: double #121 : [@primitives$F64|@primitives$F64]
    │   │   │       └── args[0]: half #88 : @primitives$F64
    │   │   ├── body[44] > let:
    │   │   │   ├── local: chain #123 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: if #104
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$Bool
    │   │   │       │   ├── callee: @operators$lessThan
    │   │   │       │   ├── args[0]: total #92 : @primitives$I64
    │   │   │       │   └── args[1] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 5 : @concepts$Int
    │   │   │       └── args[1] > block[0] > do > call:
    │   │   │           ├── type: @primitives$Unit
    │   │   │           ├── callee: say #108
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$String
    │   │   │               ├── ctor: @primitives$String
    │   │   │               └── args[0]: "small" : @concepts$String
    │   │   ├── body[45] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: elif #105
    │   │   │   ├── args[0]: chain #123 : @primitives$Bool
    │   │   │   ├── args[1] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$equal
    │   │   │   │   ├── args[0]: total #92 : @primitives$I64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 7 : @concepts$Int
    │   │   │   └── args[2] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #108
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── ctor: @primitives$String
    │   │   │           └── args[0]: "seven" : @concepts$String
    │   │   ├── body[46] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: else #106
    │   │   │   ├── args[0]: chain #123 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #108
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── ctor: @primitives$String
    │   │   │           └── args[0]: "large" : @concepts$String
    │   │   ├── body[47] > let:
    │   │   │   ├── local: drawn #124 : ^shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 5.0 : @concepts$Float
    │   │   ├── body[48] > let:
    │   │   │   ├── local: team #125 : ^app$Crew
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Crew
    │   │   │       ├── ctor: Crew #122
    │   │   │       ├── args[0]: drawn #124 : shapes$Shape
    │   │   │       └── args[1]: shape #84 : shapes$Shape
    │   │   ├── body[49] > let:
    │   │   │   ├── local: kept #126 : app$Crew
    │   │   │   └── value: team #125 : app$Crew
    │   │   ├── body[50] > let:
    │   │   │   ├── local: boxed #127 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #126 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[51] > let:
    │   │   │   ├── local: spelled #128 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #126 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[52] > let:
    │   │   │   ├── local: shelf #129 : app$Holder[@primitives$I64]
    │   │   │   └── value: boxed #127 : app$Holder[@primitives$I64]
    │   │   ├── body[53] > let:
    │   │   │   ├── local: relayedInt #130 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: relayed #127 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[54] > let:
    │   │   │   ├── local: relayedShape #131 : shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── callee: relayed #127 with T = shapes$Shape
    │   │   │       └── args[0] > case:
    │   │   │           ├── type: shapes$Shape
    │   │   │           ├── case: circle
    │   │   │           └── payload > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 6.0 : @concepts$Float
    │   │   ├── body[55] > let:
    │   │   │   ├── local: nothing #132 : app$Grain
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Grain
    │   │   │       ├── callee: zeroed #128 with T = app$Grain
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Grain
    │   │   │           ├── ctor: Grain #140
    │   │   │           └── args[0]: 7 : @concepts$Int
    │   │   ├── body[56] > let:
    │   │   │   ├── local: who #133 : @primitives$String
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "world" : @concepts$String
    │   │   ├── body[57] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #108
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String.escaped
    │   │   │       └── args[0] > text:
    │   │   │           ├── type: @concepts$String
    │   │   │           ├── pieces[0]: "hello "
    │   │   │           ├── pieces[1]: who #133 : @primitives$String
    │   │   │           └── pieces[2]: "\\n"
    │   │   └── body[58] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[107] > verb:
    │   │   ├── signature: T twice(T) #133
    │   │   └── body: checked per instance
    │   ├── decls[108] > verb:
    │   │   ├── signature: @primitives$I64 lowByte(@primitives$I64) #134
    │   │   ├── params[0]: value #134 : @primitives$I64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: @math$bitAnd
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── callee: @math$shiftRightLogical
    │   │       │   ├── args[0]: value #134 : @primitives$I64
    │   │       │   └── args[1] > construct:
    │   │       │       ├── type: @primitives$I64
    │   │       │       ├── ctor: @primitives$I64
    │   │       │       └── args[0]: 8 : @concepts$Int
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 255 : @concepts$Int
    │   ├── decls[109] > verb:
    │   │   ├── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #135
    │   │   ├── params[0]: a #135 : @primitives$F64
    │   │   ├── params[1]: b #136 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @math$sqrt
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @math$fma
    │   │           ├── args[0]: a #135 : @primitives$F64
    │   │           ├── args[1]: a #135 : @primitives$F64
    │   │           └── args[2] > call:
    │   │               ├── type: @primitives$F64
    │   │               ├── callee: @operators$multiply
    │   │               ├── args[0]: b #136 : @primitives$F64
    │   │               └── args[1]: b #136 : @primitives$F64
    │   ├── decls[110] > verb:
    │   │   ├── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #136
    │   │   ├── params[0]: y #137 : @primitives$F64
    │   │   ├── params[1]: x #138 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @math$atan2
    │   │       ├── args[0]: y #137 : @primitives$F64
    │   │       └── args[1]: x #138 : @primitives$F64
    │   ├── decls[111] > type:
    │   │   ├── name: Grain #139
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[112] > verb:
    │   │   ├── signature: Grain(@concepts$Int) #140
    │   │   ├── params[0]: value #139 : @concepts$Int
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Grain
    │   │       └── fields[0] > field:
    │   │           ├── name: count (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: value #139 : @concepts$Int
    │   ├── decls[113] > verb:
    │   │   ├── signature: Pair.zeros(T Zeroable) #141
    │   │   └── body: checked per instance
    │   ├── decls[114] > type:
    │   │   ├── name: Duo #142
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[115] > type:
    │   │   ├── name: Rack #143
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[116] > type:
    │   │   ├── name: Tally #144
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[117] > verb:
    │   │   ├── signature: Rack(T Type) #145
    │   │   └── body: checked per instance
    │   ├── decls[118] > verb:
    │   │   ├── signature: Tally(T Either, n @concepts$Int) #146
    │   │   └── body: checked per instance
    │   ├── decls[119] > verb:
    │   │   ├── signature: Tally(&T #Type, n @concepts$Int) #147
    │   │   └── body: checked per instance
    │   ├── decls[120] > type:
    │   │   ├── name: Grid #148
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[121] > verb:
    │   │   ├── signature: Grid(T Type, n @concepts$Int) #149
    │   │   └── body: checked per instance
    │   ├── decls[122] > verb:
    │   │   ├── signature: @primitives$Unit racks() #150
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: ints #140 : app$Rack[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Rack[@primitives$I64]
    │   │   │       ├── ctor: Rack #145 with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: duos #141 : @primitives$ListRef[^app$Duo[@primitives$F64]]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Duo[@primitives$F64]]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$F64]
    │   │   │       └── args[0]: type ^app$Duo[@primitives$F64] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: pointed #142 : app$Tally[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[&shapes$Shape, 2]
    │   │   │       ├── ctor: Tally #147 with T = shapes$Shape, n = 2
    │   │   │       ├── args[0]: type &shapes$Shape : Type
    │   │   │       └── args[1]: 2 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: paired #143 : app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │       ├── ctor: Tally #146 with T = app$Duo[&shapes$Shape], n = 3
    │   │   │       ├── args[0]: type app$Duo[&shapes$Shape] : Type
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: grid #144 : app$Grid[@primitives$I64, 4]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grid[@primitives$I64, 4]
    │   │   │       ├── ctor: Grid #149 with T = @primitives$I64, n = 4
    │   │   │       ├── args[0]: type @primitives$I64 : Type
    │   │   │       └── args[1]: 4 : @concepts$Int
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #145 : app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │       ├── ctor: Tally #146 with T = [@primitives$I64|@primitives$F64], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: failing #146 : app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │       ├── ctor: Tally #146 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[123] > verb:
    │   │   ├── signature: ^@primitives$ListRef[T] emptyOf(T Type) #151
    │   │   └── body: checked per instance
    │   ├── decls[124] > verb:
    │   │   ├── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #152
    │   │   └── body: checked per instance
    │   ├── decls[125] > verb:
    │   │   ├── signature: T zeroOf(T Zeroable) #153
    │   │   └── body: checked per instance
    │   ├── decls[126] > verb:
    │   │   ├── signature: @primitives$I64 sized(this @primitives$I64, T Either) #154
    │   │   └── body: checked per instance
    │   ├── decls[127] > verb:
    │   │   ├── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #155
    │   │   └── body: checked per instance
    │   ├── decls[128] > verb:
    │   │   ├── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #156
    │   │   └── body: checked per instance
    │   ├── decls[129] > verb:
    │   │   ├── signature: T unusedZero(T Zeroable) #157
    │   │   └── body: checked per instance
    │   ├── decls[130] > verb:
    │   │   ├── signature: @primitives$Unit takers() #158
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: duos #147 : ^@primitives$ListRef[^app$Duo[@primitives$I64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[^app$Duo[@primitives$I64]]
    │   │   │       ├── callee: emptyOf #152 with T = app$Duo[@primitives$I64]
    │   │   │       └── args[0]: type ^app$Duo[@primitives$I64] : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: pointed #148 : ^@primitives$ListRef[^app$Duo[&shapes$Shape]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[^app$Duo[&shapes$Shape]]
    │   │   │       ├── callee: emptyOf #152 with T = app$Duo[&shapes$Shape]
    │   │   │       └── args[0]: type ^app$Duo[&shapes$Shape] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: shapes #149 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #155 with T = shapes$Shape
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 2 : @concepts$Int
    │   │   │       └── args[1]: type &shapes$Shape : Type
    │   │   ├── body[3] > let:
    │   │   │   ├── local: bumped #150 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 0 : @concepts$Int
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: bump #156 with T = app$Duo[@primitives$I64]
    │   │   │   ├── args[0]: bumped #150 : @primitives$I64
    │   │   │   └── args[1]: type app$Duo[@primitives$I64] : Type
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #151 : ^@primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │       ├── callee: emptyOf #151 with T = [@primitives$I64|@primitives$F64]
    │   │   │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   ├── body[6] > let:
    │   │   │   ├── local: zero #152 : app$Grain
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Grain
    │   │   │       ├── callee: zeroOf #153 with T = app$Grain
    │   │   │       └── args[0]: type app$Grain : Type
    │   │   ├── body[7] > let:
    │   │   │   ├── local: read #153 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #154 with T = app$Duo[@primitives$F64]
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 3 : @concepts$Int
    │   │   │       └── args[1]: type app$Duo[@primitives$F64] : Type
    │   │   └── body[8] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[131] > type:
    │   │   ├── name: Steps #159
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[132] > verb:
    │   │   ├── signature: Steps() #160
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Steps
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[133] > verb:
    │   │   ├── signature: @primitives$Unit drives() #161
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: s #154 : app$Steps
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Steps
    │   │   │       ├── ctor: Steps #160
    │   │   │       └── args:
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: drive #361 with S = app$Steps
    │   │   │   ├── args[0]: s #154 : app$Steps
    │   │   │   └── args[1] > lambda:
    │   │   │       ├── type: [@primitives$Bool|this app$Steps] mut
    │   │   │       ├── params[0]: this #155 : app$Steps
    │   │   │       ├── body[0] > assign:
    │   │   │       │   ├── target > field:
    │   │   │       │   │   ├── type: @primitives$I64
    │   │   │       │   │   ├── target: this #155 : app$Steps
    │   │   │       │   │   └── field: n (slot 0)
    │   │   │       │   └── value > call:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── callee: @operators$add
    │   │   │       │       ├── args[0] > field:
    │   │   │       │       │   ├── type: @primitives$I64
    │   │   │       │       │   ├── target: this #155 : app$Steps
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
    │   │   │           │   ├── target: this #155 : app$Steps
    │   │   │           │   └── field: n (slot 0)
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$register with S = app$Steps, R = @primitives$Bool
    │   │   │   ├── args[0]: s #154 : app$Steps
    │   │   │   ├── args[1] > construct:
    │   │   │   │   ├── type: @primitives$EventSource
    │   │   │   │   ├── ctor: @primitives$EventSource.every
    │   │   │   │   └── args[0] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 1000 : @concepts$Int
    │   │   │   ├── args[2] > lambda:
    │   │   │   │   ├── type: [@primitives$Bool|this app$Steps] mut
    │   │   │   │   ├── params[0]: this #156 : app$Steps
    │   │   │   │   └── body[0] > return: false : @primitives$Bool
    │   │   │   └── args[3] > lambda:
    │   │   │       ├── type: [@primitives$Bool|@primitives$Bool]
    │   │   │       ├── params[0]: result #157 : @primitives$Bool
    │   │   │       └── body[0] > return: result #157 : @primitives$Bool
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[134] > verb:
    │   │   ├── signature: @primitives$I64 spin(T Type, @primitives$I64) #162
    │   │   └── body: checked per instance
    │   ├── decls[135] > verb:
    │   │   ├── signature: @primitives$I64 spun() #163
    │   │   ├── params:
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: spin #162 with T = @primitives$I64
    │   │       ├── args[0]: type @primitives$I64 : Type
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 3 : @concepts$Int
    │   ├── decls[136] > type:
    │   │   ├── name: Saddlebag #164
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: items : @primitives$List[T]
    │   ├── decls[137] > subscript:
    │   │   ├── signature: (this app$Saddlebag[T])[@primitives$I64] #165
    │   │   └── body: checked per instance
    │   ├── decls[138] > verb:
    │   │   ├── signature: @primitives$Unit tuckIn(this app$Saddlebag[T], T) mut #166
    │   │   └── body: checked per instance
    │   ├── decls[139] > verb:
    │   │   ├── signature: T saddled(this app$Saddlebag[T]) #167
    │   │   └── body: checked per instance
    │   ├── decls[140] > verb:
    │   │   ├── signature: @primitives$Unit retuck(this app$Saddlebag[T]) mut #168
    │   │   └── body: checked per instance
    │   ├── decls[141] > type:
    │   │   ├── name: Mark #169
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[142] > verb:
    │   │   ├── signature: Mark(@primitives$I64) #170
    │   │   ├── params[0]: n #158 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Mark
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value: n #158 : @primitives$I64
    │   ├── decls[143] > verb:
    │   │   ├── signature: @primitives$I64 markOf(T) #171
    │   │   └── body: checked per instance
    │   ├── decls[144] > verb:
    │   │   ├── signature: @primitives$I64 keptOf(&T) #172
    │   │   └── body: checked per instance
    │   ├── decls[145] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(T Either) #173
    │   │   └── body: checked per instance
    │   ├── decls[146] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(^T #Type) #174
    │   │   └── body: checked per instance
    │   ├── decls[147] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(&T #Type) #175
    │   │   └── body: checked per instance
    │   ├── decls[148] > verb:
    │   │   ├── signature: @primitives$I64 sided(T, U) #176
    │   │   └── body: checked per instance
    │   ├── decls[149] > verb:
    │   │   ├── signature: @primitives$I64 sided(U, T) #177
    │   │   └── body: checked per instance
    │   ├── decls[150] > verb:
    │   │   ├── signature: @primitives$I64 storedBy(T) #178
    │   │   └── body: checked per instance
    │   ├── decls[151] > verb:
    │   │   ├── signature: @primitives$I64 storedBy(^T) #179
    │   │   └── body: checked per instance
    │   ├── decls[152] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #180
    │   │   └── body: checked per instance
    │   ├── decls[153] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #181
    │   │   └── body: checked per instance
    │   ├── decls[154] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #182
    │   │   └── body: checked per instance
    │   ├── decls[155] > verb:
    │   │   ├── signature: @primitives$Unit modes() #183
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: mark #159 : app$Mark
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Mark
    │   │   │       ├── ctor: Mark #170
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: held #160 : &app$Mark
    │   │   │   └── value: mark #159 : app$Mark
    │   │   ├── body[2] > let:
    │   │   │   ├── local: byOwner #161 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: markOf #171 with T = app$Mark
    │   │   │       └── args[0]: mark #159 : app$Mark
    │   │   ├── body[3] > let:
    │   │   │   ├── local: byRef #162 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: markOf #171 with T = app$Mark
    │   │   │       └── args[0]: held #160 : &app$Mark
    │   │   ├── body[4] > let:
    │   │   │   ├── local: kept #163 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: keptOf #172 with T = app$Mark
    │   │   │       └── args[0]: held #160 : &app$Mark
    │   │   ├── body[5] > let:
    │   │   │   ├── local: plain #164 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #173 with T = app$Mark
    │   │   │       └── args[0]: type app$Mark : Type
    │   │   ├── body[6] > let:
    │   │   │   ├── local: roaming #165 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #174 with T = app$Mark
    │   │   │       └── args[0]: type ^app$Mark : Type
    │   │   ├── body[7] > let:
    │   │   │   ├── local: lent #166 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #175 with T = app$Mark
    │   │   │       └── args[0]: type &app$Mark : Type
    │   │   ├── body[8] > let:
    │   │   │   ├── local: value #167 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: storedBy #178 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[9] > let:
    │   │   │   ├── local: owner #168 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: storedBy #179 with T = app$Mark
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Mark
    │   │   │           ├── ctor: Mark #170
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[10] > let:
    │   │   │   ├── local: marks #169 : @primitives$ListRef[^app$Mark]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Mark]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Mark
    │   │   │       └── args[0]: type ^app$Mark : Type
    │   │   ├── body[11] > let:
    │   │   │   ├── local: refs #170 : @primitives$ListRef[&app$Mark]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[&app$Mark]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Mark
    │   │   │       └── args[0]: type &app$Mark : Type
    │   │   ├── body[12] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Mark
    │   │   │   ├── args[0]: refs #170 : @primitives$ListRef[&app$Mark]
    │   │   │   └── args[1]: mark #159 : app$Mark
    │   │   ├── body[13] > let:
    │   │   │   ├── local: owners #171 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: listed #181 with T = app$Mark
    │   │   │       └── args[0]: marks #169 : @primitives$ListRef[^app$Mark]
    │   │   ├── body[14] > let:
    │   │   │   ├── local: pointers #172 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: listed #182 with T = app$Mark
    │   │   │       └── args[0]: refs #170 : @primitives$ListRef[&app$Mark]
    │   │   ├── body[15] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$run with T = app$Mark
    │   │   │   ├── args[0]: mark #159 : app$Mark
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: seen #173 : app$Mark
    │   │   │       └── body[0] > let:
    │   │   │           ├── local: n #174 : @primitives$I64
    │   │   │           └── value > field:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── target: seen #173 : app$Mark
    │   │   │               └── field: n (slot 0)
    │   │   ├── body[16] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$run with T = app$Mark
    │   │   │   ├── args[0]: held #160 : &app$Mark
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: again #175 : &app$Mark
    │   │   │       └── body[0] > let:
    │   │   │           ├── local: stays #176 : &app$Mark
    │   │   │           └── value: again #175 : &app$Mark
    │   │   └── body[17] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[156] > type:
    │   │   ├── name: Arrow #184
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[157] > verb:
    │   │   ├── signature: Arrow(@primitives$I64) #185
    │   │   ├── params[0]: tip #177 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Arrow
    │   │       └── fields[0] > field:
    │   │           ├── name: tip (slot 0)
    │   │           └── value: tip #177 : @primitives$I64
    │   ├── decls[158] > type:
    │   │   ├── name: Armory #186
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[159] > verb:
    │   │   ├── signature: Armory(^T #Type) #187
    │   │   └── body: checked per instance
    │   ├── decls[160] > verb:
    │   │   ├── signature: Armory(&T #Type) #188
    │   │   └── body: checked per instance
    │   ├── decls[161] > alias:
    │   │   ├── name: Stocked #189
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[162] > alias:
    │   │   ├── name: Lent #190
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[163] > type:
    │   │   ├── name: Vault #191
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[164] > type:
    │   │   ├── name: Quiver #192
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[165] > verb:
    │   │   ├── signature: Quiver() #193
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
    │   │                   │   ├── ctor: Arrow #185
    │   │                   │   └── args[0] > construct:
    │   │                   │       ├── type: @primitives$I64
    │   │                   │       ├── ctor: @primitives$I64
    │   │                   │       └── args[0]: 1 : @concepts$Int
    │   │                   └── items[1] > construct:
    │   │                       ├── type: app$Arrow
    │   │                       ├── ctor: Arrow #185
    │   │                       └── args[0] > construct:
    │   │                           ├── type: @primitives$I64
    │   │                           ├── ctor: @primitives$I64
    │   │                           └── args[0]: 2 : @concepts$Int
    │   ├── decls[166] > type:
    │   │   ├── name: Sheath #194
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[167] > type:
    │   │   ├── name: Pin #195
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[168] > alias:
    │   │   ├── name: Lending #196
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[169] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #197
    │   │   └── body: checked per instance
    │   ├── decls[170] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #198
    │   │   └── body: checked per instance
    │   ├── decls[171] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #199
    │   │   └── body: checked per instance
    │   ├── decls[172] > verb:
    │   │   ├── signature: @primitives$Unit ownerLists() #200
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: kept #178 : app$Armory[app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Armory[app$Arrow]
    │   │   │       ├── ctor: Armory #187 with T = app$Arrow
    │   │   │       └── args[0]: type ^app$Arrow : Type
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0] > field:
    │   │   │   │   ├── type: @primitives$ListRef[^app$Arrow]
    │   │   │   │   ├── target: kept #178 : app$Armory[app$Arrow]
    │   │   │   │   └── field: racks (slot 0)
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #185
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: first #179 : app$Arrow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #185
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 6 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: lent #180 : app$Armory[&app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Armory[&app$Arrow]
    │   │   │       ├── ctor: Armory #188 with T = app$Arrow
    │   │   │       └── args[0]: type &app$Arrow : Type
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0] > field:
    │   │   │   │   ├── type: @primitives$ListRef[&app$Arrow]
    │   │   │   │   ├── target: lent #180 : app$Armory[&app$Arrow]
    │   │   │   │   └── field: racks (slot 0)
    │   │   │   └── args[1]: first #179 : app$Arrow
    │   │   ├── body[5] > let:
    │   │   │   ├── local: values #181 : @primitives$ListRef[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[@primitives$I64]
    │   │   │       ├── ctor: @primitives$ListRef with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = @primitives$I64
    │   │   │   ├── args[0]: values #181 : @primitives$ListRef[@primitives$I64]
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 4 : @concepts$Int
    │   │   ├── body[7] > let:
    │   │   │   ├── local: owned #182 : @primitives$ListRef[^app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Arrow]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Arrow
    │   │   │       └── args[0]: type ^app$Arrow : Type
    │   │   ├── body[8] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0]: owned #182 : @primitives$ListRef[^app$Arrow]
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #185
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[9] > let:
    │   │   │   ├── local: taken #183 : ^app$Arrow
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── callee: @primitives$remove with T = app$Arrow
    │   │   │       ├── args[0]: owned #182 : @primitives$ListRef[^app$Arrow]
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[10] > let:
    │   │   │   ├── local: total #184 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: @operators$add
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── callee: tallied #197 with T = @primitives$I64
    │   │   │       │   └── args[0]: values #181 : @primitives$ListRef[@primitives$I64]
    │   │   │       └── args[1] > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0] > call:
    │   │   │           │   ├── type: @primitives$I64
    │   │   │           │   ├── callee: tallied #198 with T = app$Arrow
    │   │   │           │   └── args[0] > field:
    │   │   │           │       ├── type: @primitives$ListRef[^app$Arrow]
    │   │   │           │       ├── target: kept #178 : app$Armory[app$Arrow]
    │   │   │           │       └── field: racks (slot 0)
    │   │   │           └── args[1] > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: tallied #199 with T = app$Arrow
    │   │   │               └── args[0] > field:
    │   │   │                   ├── type: @primitives$ListRef[&app$Arrow]
    │   │   │                   ├── target: lent #180 : app$Armory[&app$Arrow]
    │   │   │                   └── field: racks (slot 0)
    │   │   ├── body[11] > let:
    │   │   │   ├── local: quiver #185 : app$Quiver
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Quiver
    │   │   │       ├── ctor: Quiver #193
    │   │   │       └── args:
    │   │   └── body[12] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[173] > type:
    │   │   ├── name: Bow #203
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[174] > verb:
    │   │   ├── signature: Bow() #204
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Bow
    │   │       └── fields[0] > field:
    │   │           ├── name: _arrows (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 3 : @concepts$Int
    │   ├── decls[175] > verb:
    │   │   ├── signature: @primitives$Unit fire(this app$Bow) mut #205
    │   │   ├── params[0]: this #186 : app$Bow
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── target: this #186 : app$Bow
    │   │   │   │   └── field: _arrows (slot 0)
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 2 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[176] > verb:
    │   │   ├── signature: @primitives$Unit volley(this T) mut #206
    │   │   └── body: checked per instance
    │   ├── decls[177] > type:
    │   │   ├── name: Gunrack #207
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[178] > alias:
    │   │   ├── name: Arrayed #208
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[179] > alias:
    │   │   ├── name: Pointed #209
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[180] > type:
    │   │   ├── name: Scoreboard #213
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[181] > verb:
    │   │   ├── signature: Scoreboard() #214
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Scoreboard
    │   │       └── fields[0] > field:
    │   │           ├── name: count (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[182] > verb:
    │   │   ├── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #215
    │   │   ├── params[0]: left #187 : app$Scoreboard
    │   │   ├── params[1]: right #188 : app$Scoreboard
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Scoreboard
    │   │       ├── ctor: Scoreboard #214
    │   │       └── args:
    │   ├── decls[183] > verb:
    │   │   ├── signature: T merged(T) #216
    │   │   └── body: checked per instance
    │   ├── decls[184] > verb:
    │   │   ├── signature: @primitives$Unit salvo(this T) mut #218
    │   │   └── body: checked per instance
    │   ├── decls[185] > type:
    │   │   ├── name: Medal #221
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[186] > verb:
    │   │   ├── signature: Medal(T) #222
    │   │   └── body: checked per instance
    │   ├── decls[187] > verb:
    │   │   ├── signature: @primitives$Unit shine(this app$Medal[T]) #223
    │   │   └── body: checked per instance
    │   ├── decls[188] > verb:
    │   │   ├── signature: @primitives$Unit buffed(T) #224
    │   │   └── body: checked per instance
    │   ├── decls[189] > type:
    │   │   ├── name: Stag #229
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[190] > verb:
    │   │   ├── signature: Stag() #230
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Stag
    │   │       └── fields[0] > field:
    │   │           ├── name: _tines (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 8 : @concepts$Int
    │   ├── decls[191] > verb:
    │   │   ├── signature: @primitives$Unit spotted(this app$Stag) #231
    │   │   ├── params[0]: this #189 : app$Stag
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[192] > type:
    │   │   ├── name: Longbow #232
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[193] > verb:
    │   │   ├── signature: Longbow() #233
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Longbow
    │   │       └── fields[0] > field:
    │   │           ├── name: _draw (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[194] > verb:
    │   │   ├── signature: @primitives$Unit hunt(this app$Longbow, U) #234
    │   │   └── body: checked per instance
    │   ├── decls[195] > verb:
    │   │   ├── signature: @primitives$Unit volleyAt(this T, U) #235
    │   │   └── body: checked per instance
    │   ├── decls[196] > type:
    │   │   ├── name: Javelin #237
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[197] > verb:
    │   │   ├── signature: Javelin() #238
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Javelin
    │   │       └── fields[0] > field:
    │   │           ├── name: _tips (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[198] > verb:
    │   │   ├── signature: @primitives$Unit hunt(this app$Javelin, U) #239
    │   │   └── body: checked per instance
    │   ├── decls[199] > type:
    │   │   ├── name: Ruler #242
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[200] > verb:
    │   │   ├── signature: Ruler() #243
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Ruler
    │   │       └── fields[0] > field:
    │   │           ├── name: _marks (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[201] > verb:
    │   │   ├── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #244
    │   │   └── body: checked per instance
    │   ├── decls[202] > verb:
    │   │   ├── signature: @primitives$Unit measured(T) #245
    │   │   └── body: checked per instance
    │   ├── decls[203] > type:
    │   │   ├── name: Counted #248
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[204] > verb:
    │   │   ├── signature: Counted(@concepts$Int) #249
    │   │   ├── params[0]: value #190 : @concepts$Int
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Counted
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: value #190 : @concepts$Int
    │   ├── decls[205] > verb:
    │   │   ├── signature: T fromZero(T FromLiteral) #250
    │   │   └── body: checked per instance
    │   ├── decls[206] > type:
    │   │   ├── name: Inn #253
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[207] > verb:
    │   │   ├── signature: Inn() #254
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Inn
    │   │       └── fields[0] > field:
    │   │           ├── name: rooms (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 3 : @concepts$Int
    │   ├── decls[208] > verb:
    │   │   ├── signature: @primitives$Unit host(this app$Inn, U Type) #255
    │   │   └── body: checked per instance
    │   ├── decls[209] > verb:
    │   │   ├── signature: @primitives$Unit lodged(T) #256
    │   │   └── body: checked per instance
    │   ├── decls[210] > verb:
    │   │   ├── signature: Inn.cap() #259
    │   │   ├── params:
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 9 : @concepts$Int
    │   ├── decls[211] > verb:
    │   │   ├── signature: @primitives$I64 capOf(T Capped) #260
    │   │   └── body: checked per instance
    │   ├── decls[212] > type:
    │   │   ├── name: Saber #269
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[213] > verb:
    │   │   ├── signature: Saber() #270
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Saber
    │   │       └── fields[0] > field:
    │   │           ├── name: edge (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[214] > verb:
    │   │   ├── signature: @primitives$Unit cut(this app$Saber, U) #271
    │   │   └── body: checked per instance
    │   ├── decls[215] > verb:
    │   │   ├── signature: @primitives$Unit slashed(T) #272
    │   │   └── body: checked per instance
    │   ├── decls[216] > verb:
    │   │   ├── signature: @primitives$Unit buffedUp(T) #280
    │   │   └── body: checked per instance
    │   ├── decls[217] > verb:
    │   │   ├── signature: @primitives$Unit glazed(T) #281
    │   │   └── body: checked per instance
    │   ├── decls[218] > verb:
    │   │   ├── signature: @primitives$Unit varnished(T) #284
    │   │   └── body: checked per instance
    │   ├── decls[219] > type:
    │   │   ├── name: Brooch #285
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[220] > verb:
    │   │   ├── signature: Brooch() #286
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Brooch
    │   │       └── fields[0] > field:
    │   │           ├── name: shine (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[221] > verb:
    │   │   ├── signature: @primitives$Unit burnish(this app$Brooch) #287
    │   │   ├── params[0]: this #191 : app$Brooch
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[222] > verb:
    │   │   ├── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #288
    │   │   ├── params[0]: this #192 : app$Brooch
    │   │   ├── params[1]: n #193 : @primitives$I64
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[223] > verb:
    │   │   ├── signature: @primitives$Unit combed(T) #293
    │   │   └── body: checked per instance
    │   ├── decls[224] > verb:
    │   │   ├── signature: @primitives$Unit grained(T) #294
    │   │   └── body: checked per instance
    │   ├── decls[225] > verb:
    │   │   ├── signature: @primitives$I64 tracking(T) #300
    │   │   └── body: checked per instance
    │   ├── decls[226] > verb:
    │   │   ├── signature: @primitives$I64 volleying(T) #301
    │   │   └── body: checked per instance
    │   ├── decls[227] > type:
    │   │   ├── name: Plank #302
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[228] > verb:
    │   │   ├── signature: Plank() #303
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Plank
    │   │       └── fields[0] > field:
    │   │           ├── name: length (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[229] > verb:
    │   │   ├── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #304
    │   │   ├── params[0]: this #194 : app$Plank
    │   │   ├── params[1]: grit #195 : @primitives$I64
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[230] > verb:
    │   │   ├── signature: Inn.vacancy() #305
    │   │   ├── params:
    │   │   └── body[0] > abort > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 0 : @concepts$Int
    │   ├── decls[231] > type:
    │   │   ├── name: Larder #310
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[232] > verb:
    │   │   ├── signature: Larder() #311
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Larder
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[233] > verb:
    │   │   ├── signature: @primitives$Unit restockFrom(this app$Larder, U Shelving, U.Item) #312
    │   │   └── body: checked per instance
    │   ├── decls[234] > verb:
    │   │   ├── signature: @primitives$Unit stockedUp(T) #313
    │   │   └── body: checked per instance
    │   ├── decls[235] > verb:
    │   │   ├── signature: @primitives$Unit armed() #314
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: bow #196 : app$Bow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Bow
    │   │   │       ├── ctor: Bow #204
    │   │   │       └── args:
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volley #206 with T = app$Bow
    │   │   │   └── args[0]: bow #196 : app$Bow
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: salvo #218 with T = app$Bow
    │   │   │   └── args[0]: bow #196 : app$Bow
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: app$Scoreboard
    │   │   │   ├── callee: merged #216 with T = app$Scoreboard
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Scoreboard
    │   │   │       ├── ctor: Scoreboard #214
    │   │   │       └── args:
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: buffed #224 with T = app$Medal[@primitives$I64]
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Medal[@primitives$I64]
    │   │   │       ├── ctor: Medal #222 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[5] > let:
    │   │   │   ├── local: longbow #197 : app$Longbow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Longbow
    │   │   │       ├── ctor: Longbow #233
    │   │   │       └── args:
    │   │   ├── body[6] > let:
    │   │   │   ├── local: stag #198 : app$Stag
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Stag
    │   │   │       ├── ctor: Stag #230
    │   │   │       └── args:
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volleyAt #235 with T = app$Longbow, U = app$Stag
    │   │   │   ├── args[0]: longbow #197 : app$Longbow
    │   │   │   └── args[1]: stag #198 : app$Stag
    │   │   ├── body[8] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volleyAt #235 with T = app$Javelin, U = app$Stag
    │   │   │   ├── args[0] > construct:
    │   │   │   │   ├── type: app$Javelin
    │   │   │   │   ├── ctor: Javelin #238
    │   │   │   │   └── args:
    │   │   │   └── args[1]: stag #198 : app$Stag
    │   │   ├── body[9] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: measured #245 with T = app$Ruler
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Ruler
    │   │   │       ├── ctor: Ruler #243
    │   │   │       └── args:
    │   │   ├── body[10] > let:
    │   │   │   ├── local: zeroCount #199 : app$Counted
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Counted
    │   │   │       ├── callee: fromZero #250 with T = app$Counted
    │   │   │       └── args[0]: type app$Counted : Type
    │   │   ├── body[11] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: lodged #256 with T = app$Inn
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Inn
    │   │   │       ├── ctor: Inn #254
    │   │   │       └── args:
    │   │   ├── body[12] > let:
    │   │   │   ├── local: innCap #200 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: capOf #260 with T = app$Inn
    │   │   │       └── args[0]: type app$Inn : Type
    │   │   ├── body[13] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: slashed #272 with T = app$Saber
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Saber
    │   │   │       ├── ctor: Saber #270
    │   │   │       └── args:
    │   │   ├── body[14] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: glazed #281 with T = app$Brooch
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Brooch
    │   │   │       ├── ctor: Brooch #286
    │   │   │       └── args:
    │   │   ├── body[15] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: varnished #284 with T = app$Brooch
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Brooch
    │   │   │       ├── ctor: Brooch #286
    │   │   │       └── args:
    │   │   ├── body[16] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: grained #294 with T = app$Plank
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Plank
    │   │   │       ├── ctor: Plank #303
    │   │   │       └── args:
    │   │   ├── body[17] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: stockedUp #313 with T = app$Larder
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Larder
    │   │   │       ├── ctor: Larder #311
    │   │   │       └── args:
    │   │   ├── body[18] > let:
    │   │   │   ├── local: rooms #202 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: Inn.vacancy #305
    │   │   │       ├── args:
    │   │   │       └── handler:
    │   │   │           ├── binder: full #201 : @primitives$I64
    │   │   │           └── body[0] > resolve: full #201 : @primitives$I64
    │   │   └── body[19] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[236] > verb:
    │   │   ├── signature: @primitives$F64 weighed(T) #315
    │   │   └── body: checked per instance
    │   ├── decls[237] > type:
    │   │   ├── name: Level #316
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[238] > verb:
    │   │   ├── signature: Level(@primitives$I64) #317
    │   │   ├── params[0]: value #203 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Level
    │   │       └── fields[0] > field:
    │   │           ├── name: value (slot 0)
    │   │           └── value: value #203 : @primitives$I64
    │   ├── decls[239] > type:
    │   │   ├── name: Knob #318
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[240] > verb:
    │   │   ├── signature: Knob(app$Level) #319
    │   │   ├── params[0]: level #204 : app$Level
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Knob
    │   │       └── fields[0] > field:
    │   │           ├── name: level (slot 0)
    │   │           └── value: level #204 : app$Level
    │   ├── decls[241] > verb:
    │   │   ├── signature: @primitives$I64 sense(&app$Knob) #320
    │   │   ├── params[0]: knob #205 : &app$Knob
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target: knob #205 : &app$Knob
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[242] > verb:
    │   │   ├── signature: @primitives$Unit turn(this app$Level) mut #321
    │   │   ├── params[0]: this #206 : app$Level
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── target: this #206 : app$Level
    │   │   │   │   └── field: value (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: @operators$add
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── target: this #206 : app$Level
    │   │   │       │   └── field: value (slot 0)
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[243] > verb:
    │   │   ├── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #322
    │   │   ├── params[0]: count #207 : @primitives$I64
    │   │   ├── params[1]: body #208 : @concepts$Block[@primitives$I64]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0]: count #207 : @primitives$I64
    │   │   │   └── args[1]: body #208 : @concepts$Block[@primitives$I64]
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[244] > verb:
    │   │   ├── signature: @primitives$Unit branched(@primitives$Bool) #323
    │   │   ├── params[0]: flag #209 : @primitives$Bool
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #210 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #319
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #211 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #319
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #212 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #319
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #213 : &app$Knob
    │   │   │   └── value: knob #210 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #214 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #320
    │   │   │           └── args[0]: view #213 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #215 : &app$Knob
    │   │   │   └── value: spare #211 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: flag #209 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > assign:
    │   │   │       ├── target: other #215 : &app$Knob
    │   │   │       └── value: third #212 : app$Knob
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #321
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #215 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[8] > assign:
    │   │   │   ├── target: other #215 : &app$Knob
    │   │   │   └── value: view #213 : &app$Knob
    │   │   ├── body[9] > assign:
    │   │   │   ├── target: other #215 : &app$Knob
    │   │   │   └── value: spare #211 : app$Knob
    │   │   ├── body[10] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #321
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #215 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[11] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[245] > verb:
    │   │   ├── signature: @primitives$Unit looped() #324
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #216 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #319
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #217 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #319
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #218 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #319
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #219 : &app$Knob
    │   │   │   └── value: knob #216 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #220 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #320
    │   │   │           └── args[0]: view #219 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #221 : &app$Knob
    │   │   │   └── value: spare #217 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #322
    │   │   │   ├── args[0] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 2 : @concepts$Int
    │   │   │   ├── args[1] > block[0] > do > call:
    │   │   │   │   ├── type: @primitives$Unit
    │   │   │   │   ├── callee: turn #321
    │   │   │   │   └── args[0] > field:
    │   │   │   │       ├── type: app$Level
    │   │   │   │       ├── target: other #221 : &app$Knob
    │   │   │   │       └── field: level (slot 0)
    │   │   │   └── args[1] > block[1] > assign:
    │   │   │       ├── target: other #221 : &app$Knob
    │   │   │       └── value: third #218 : app$Knob
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[246] > type:
    │   │   ├── name: Grip #325
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[247] > verb:
    │   │   ├── signature: Grip(&app$Knob) #326
    │   │   ├── params[0]: knob #222 : &app$Knob
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Grip
    │   │       └── fields[0] > field:
    │   │           ├── name: knob (slot 0)
    │   │           └── value: knob #222 : &app$Knob
    │   ├── decls[248] > verb:
    │   │   ├── signature: @primitives$Unit squeeze(this app$Grip) mut #327
    │   │   ├── params[0]: this #223 : app$Grip
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #321
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: this #223 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[249] > verb:
    │   │   ├── signature: @primitives$Unit gripped() #328
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #224 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #319
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #225 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #319
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #226 : &app$Knob
    │   │   │   └── value: knob #224 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: grip #227 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #326
    │   │   │       └── args[0]: spare #225 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #228 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #320
    │   │   │           └── args[0]: view #226 : &app$Knob
    │   │   ├── body[5] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #321
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: grip #227 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: squeeze #327
    │   │   │   └── args[0]: grip #227 : app$Grip
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[250] > verb:
    │   │   ├── signature: @primitives$I64 feel(app$Grip) #329
    │   │   ├── params[0]: grip #229 : app$Grip
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target > field:
    │   │       │   │   ├── type: &app$Knob
    │   │       │   │   ├── target: grip #229 : app$Grip
    │   │       │   │   └── field: knob (slot 0)
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[251] > verb:
    │   │   ├── signature: @primitives$Unit felt() #330
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #230 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #319
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #231 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #319
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: grip #232 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #326
    │   │   │       └── args[0]: spare #231 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #233 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: feel #329
    │   │   │           └── args[0]: grip #232 : app$Grip
    │   │   ├── body[4] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: app$Level
    │   │   │   │   ├── target: knob #230 : app$Knob
    │   │   │   │   └── field: level (slot 0)
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Level
    │   │   │       ├── ctor: Level #317
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[252] > type:
    │   │   ├── name: Dock #331
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[253] > verb:
    │   │   ├── signature: @primitives$I64 docked(&app$Dock) #332
    │   │   ├── params[0]: dock #234 : &app$Dock
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 1 : @concepts$Int
    │   ├── decls[254] > verb:
    │   │   ├── signature: @primitives$Unit bound() #333
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: dock #235 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: other #236 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #237 : &app$Dock
    │   │   │   └── value: dock #235 : app$Dock
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #238 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: docked #332
    │   │   │           └── args[0]: view #237 : &app$Dock
    │   │   ├── body[4] > let:
    │   │   │   ├── local: n #241 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: other #236 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #239 : app$Level <- full
    │   │   │       │   ├── body[0] > do > call:
    │   │   │       │   │   ├── type: @primitives$Unit
    │   │   │       │   │   ├── callee: turn #321
    │   │   │       │   │   └── args[0]: l #239 : app$Level
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #240 : @primitives$I64 <- empty
    │   │   │           └── body[0] > return: u #240 : @primitives$I64
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[255] > verb:
    │   │   ├── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #334
    │   │   ├── params[0]: this #242 : app$Knob
    │   │   ├── params[1]: other #243 : &app$Knob
    │   │   ├── body[0] > let:
    │   │   │   ├── local: seen #244 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #320
    │   │   │           └── args[0]: other #243 : &app$Knob
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #321
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: this #242 : app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[256] > verb:
    │   │   ├── signature: @primitives$Unit shared() #335
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #245 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #319
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #246 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #319
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: share #334
    │   │   │   ├── args[0]: knob #245 : app$Knob
    │   │   │   └── args[1]: spare #246 : app$Knob
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[257] > verb:
    │   │   ├── signature: @primitives$Unit arms() #336
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #247 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #319
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #248 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #319
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #317
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #249 : &app$Knob
    │   │   │   └── value: knob #247 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #250 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #320
    │   │   │           └── args[0]: view #249 : &app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: other #251 : &app$Knob
    │   │   │   └── value: spare #248 : app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: dock #252 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: empty
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 0 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: n #255 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: dock #252 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #253 : app$Level <- full
    │   │   │       │   ├── body[0] > assign:
    │   │   │       │   │   ├── target: other #251 : &app$Knob
    │   │   │       │   │   └── value: view #249 : &app$Knob
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #254 : @primitives$I64 <- empty
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: turn #321
    │   │   │           │   └── args[0] > field:
    │   │   │           │       ├── type: app$Level
    │   │   │           │       ├── target: other #251 : &app$Knob
    │   │   │           │       └── field: level (slot 0)
    │   │   │           └── body[1] > return: u #254 : @primitives$I64
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[258] > verb:
    │   │   ├── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #337
    │   │   ├── params[0]: n #256 : @primitives$I64
    │   │   └── body[0] > return: n #256 : @primitives$I64
    │   └── decls[259] > verb:
    │       ├── signature: @primitives$Unit settledFirst() #338
    │       ├── params:
    │       ├── body[0] > let:
    │       │   ├── local: knob #257 : app$Knob
    │       │   └── value > construct:
    │       │       ├── type: app$Knob
    │       │       ├── ctor: Knob #319
    │       │       └── args[0] > construct:
    │       │           ├── type: app$Level
    │       │           ├── ctor: Level #317
    │       │           └── args[0] > construct:
    │       │               ├── type: @primitives$I64
    │       │               ├── ctor: @primitives$I64
    │       │               └── args[0]: 1 : @concepts$Int
    │       ├── body[1] > let:
    │       │   ├── local: view #258 : &app$Knob
    │       │   └── value: knob #257 : app$Knob
    │       ├── body[2] > let:
    │       │   ├── local: halved #260 : @primitives$I64
    │       │   └── value > spawn:
    │       │       ├── type: @primitives$I64
    │       │       └── call > call:
    │       │           ├── type: @primitives$I64
    │       │           ├── callee: halving #337
    │       │           ├── args[0] > construct:
    │       │           │   ├── type: @primitives$I64
    │       │           │   ├── ctor: @primitives$I64
    │       │           │   └── args[0]: 4 : @concepts$Int
    │       │           └── handler:
    │       │               ├── binder: e #259 : @primitives$String
    │       │               ├── body[0] > assign:
    │       │               │   ├── target > field:
    │       │               │   │   ├── type: app$Level
    │       │               │   │   ├── target: knob #257 : app$Knob
    │       │               │   │   └── field: level (slot 0)
    │       │               │   └── value > construct:
    │       │               │       ├── type: app$Level
    │       │               │       ├── ctor: Level #317
    │       │               │       └── args[0] > construct:
    │       │               │           ├── type: @primitives$I64
    │       │               │           ├── ctor: @primitives$I64
    │       │               │           └── args[0]: 0 : @concepts$Int
    │       │               └── body[1] > resolve > construct:
    │       │                   ├── type: @primitives$I64
    │       │                   ├── ctor: @primitives$I64
    │       │                   └── args[0]: 0 : @concepts$Int
    │       ├── body[3] > let:
    │       │   ├── local: n #261 : @primitives$I64
    │       │   └── value: halved #260 : @primitives$I64
    │       ├── body[4] > let:
    │       │   ├── local: seen #262 : @primitives$I64
    │       │   └── value > spawn:
    │       │       ├── type: @primitives$I64
    │       │       └── call > call:
    │       │           ├── type: @primitives$I64
    │       │           ├── callee: sense #320
    │       │           └── args[0]: view #258 : &app$Knob
    │       └── body[5] > return > construct:
    │           ├── type: @primitives$Unit
    │           ├── ctor: @primitives$Unit
    │           └── args:
    ├── packages[1] > package:
    │   ├── name: shapes
    │   ├── decls[0] > alias:
    │   │   ├── name: Float #339
    │   │   └── target: @primitives$F64
    │   ├── decls[1] > alias:
    │   │   ├── name: Unit #340
    │   │   └── target: @primitives$Unit
    │   ├── decls[2] > alias:
    │   │   ├── name: String #341
    │   │   └── target: @primitives$String
    │   ├── decls[3] > type:
    │   │   ├── name: Vec2 #342
    │   │   ├── kind: value
    │   │   ├── struct[0]: x : @primitives$F64
    │   │   └── struct[1]: y : @primitives$F64
    │   ├── decls[4] > verb:
    │   │   ├── signature: Vec2(@primitives$F64, @primitives$F64) #343
    │   │   ├── params[0]: x #263 : @primitives$F64
    │   │   ├── params[1]: y #264 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #263 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #264 : @primitives$F64
    │   ├── decls[5] > verb:
    │   │   ├── signature: Vec2.zero() #344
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
    │   │   ├── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #345
    │   │   ├── params[0]: x #267 : @primitives$F64
    │   │   ├── params[1]: y #268 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #267 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #268 : @primitives$F64
    │   ├── decls[7] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #346
    │   │   ├── params[0]: left #269 : shapes$Vec2
    │   │   ├── params[1]: right #270 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #343
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$add
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: left #269 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: right #270 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #269 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #270 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[8] > verb:
    │   │   ├── signature: shapes$Vec2 ~(shapes$Vec2) #347
    │   │   ├── params[0]: value #271 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #343
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$negate
    │   │       │   └── args[0] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: value #271 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$negate
    │   │           └── args[0] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: value #271 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[9] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #348
    │   │   ├── params[0]: left #272 : shapes$Vec2
    │   │   ├── params[1]: right #273 : @concepts$Float
    │   │   └── body[0] > return > op:
    │   │       ├── type: shapes$Vec2
    │   │       ├── op: +
    │   │       ├── impl: + #346
    │   │       ├── left: left #272 : shapes$Vec2
    │   │       └── right > construct:
    │   │           ├── type: shapes$Vec2
    │   │           ├── ctor: Vec2 #351
    │   │           └── args[0]: right #273 : @concepts$Float
    │   ├── decls[10] > verb:
    │   │   ├── signature: @primitives$F64 length(this shapes$Vec2) #349
    │   │   ├── params[0]: this #274 : shapes$Vec2
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$multiply
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: this #274 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: this #274 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$multiply
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: this #274 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: this #274 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[11] > verb:
    │   │   ├── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #350
    │   │   ├── params[0]: this #275 : shapes$Vec2
    │   │   ├── params[1]: by #276 : @primitives$F64
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #275 : shapes$Vec2
    │   │   │   │   └── field: x (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #275 : shapes$Vec2
    │   │   │       │   └── field: x (slot 0)
    │   │   │       └── args[1]: by #276 : @primitives$F64
    │   │   ├── body[1] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #275 : shapes$Vec2
    │   │   │   │   └── field: y (slot 1)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #275 : shapes$Vec2
    │   │   │       │   └── field: y (slot 1)
    │   │   │       └── args[1]: by #276 : @primitives$F64
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[12] > verb:
    │   │   ├── signature: implicit Vec2(@concepts$Float) #351
    │   │   ├── params[0]: value #277 : @concepts$Float
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value > construct:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── ctor: @primitives$F64
    │   │       │       └── args[0]: value #277 : @concepts$Float
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: value #277 : @concepts$Float
    │   ├── decls[13] > type:
    │   │   ├── name: Shape #352
    │   │   ├── kind: reference
    │   │   ├── variant[0]: circle : @primitives$F64
    │   │   ├── variant[1]: square : @primitives$F64
    │   │   └── variant[2]: point : shapes$Vec2
    │   ├── decls[14] > type:
    │   │   ├── name: Corner #353
    │   │   ├── kind: value
    │   │   ├── enum[0]: topLeft
    │   │   ├── enum[1]: topRight
    │   │   ├── enum[2]: bottomLeft
    │   │   └── enum[3]: bottomRight
    │   ├── decls[15] > enum_map:
    │   │   ├── map: shapes$Corner.label #354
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
    │   │   ├── name: Meters #355
    │   │   ├── kind: value
    │   │   └── struct[0]: _value : @primitives$F64
    │   ├── decls[17] > verb:
    │   │   ├── signature: Meters(@primitives$F64) #356
    │   │   ├── params[0]: value #278 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Meters
    │   │       └── fields[0] > field:
    │   │           ├── name: _value (slot 0)
    │   │           └── value: value #278 : @primitives$F64
    │   ├── decls[18] > verb:
    │   │   ├── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #357
    │   │   ├── params[0]: left #279 : shapes$Meters
    │   │   ├── params[1]: right #280 : shapes$Meters
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Meters
    │   │       ├── ctor: Meters #356
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #279 : shapes$Meters
    │   │           │   └── field: _value (slot 0)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #280 : shapes$Meters
    │   │               └── field: _value (slot 0)
    │   ├── decls[19] > verb:
    │   │   ├── signature: @primitives$F64 inFeet(shapes$Meters) #358
    │   │   ├── params[0]: distance #281 : shapes$Meters
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$multiply
    │   │       ├── args[0] > field:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── target: distance #281 : shapes$Meters
    │   │       │   └── field: _value (slot 0)
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 3.28 : @concepts$Float
    │   ├── decls[20] > verb:
    │   │   ├── signature: @primitives$F64 _half(@primitives$F64) #359
    │   │   ├── params[0]: value #282 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$divide
    │   │       ├── args[0]: value #282 : @primitives$F64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 2.0 : @concepts$Float
    │   ├── decls[21] > verb:
    │   │   ├── signature: @primitives$F64 area(&shapes$Shape) #360
    │   │   ├── params[0]: shape #283 : &shapes$Shape
    │   │   └── body[0] > return > match:
    │   │       ├── type: @primitives$F64
    │   │       ├── scrutinees[0]: shape #283 : &shapes$Shape
    │   │       ├── arms[0] > arm:
    │   │       │   ├── patterns[0]: r #284 : @primitives$F64 <- circle
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: @operators$multiply
    │   │       │       ├── args[0]: r #284 : @primitives$F64
    │   │       │       └── args[1]: r #284 : @primitives$F64
    │   │       ├── arms[1] > arm:
    │   │       │   ├── patterns[0]: s #285 : @primitives$F64 <- square
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: _half #359
    │   │       │       └── args[0] > call:
    │   │       │           ├── type: @primitives$F64
    │   │       │           ├── callee: @operators$add
    │   │       │           ├── args[0]: s #285 : @primitives$F64
    │   │       │           └── args[1]: s #285 : @primitives$F64
    │   │       └── arms[2] > arm:
    │   │           ├── patterns[0]: point
    │   │           └── body[0] > return > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: 0.0 : @concepts$Float
    │   ├── decls[22] > verb:
    │   │   ├── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #361
    │   │   └── body: checked per instance
    │   ├── decls[23] > verb:
    │   │   ├── signature: implicit @primitives$String(shapes$Vec2) #362
    │   │   ├── params[0]: v #286 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$String
    │   │       ├── ctor: @primitives$String
    │   │       └── args[0]: "vec2" : @concepts$String
    │   └── decls[24] > verb:
    │       ├── signature: @primitives$F64 heft(shapes$Vec2) #365
    │       ├── params[0]: of #287 : shapes$Vec2
    │       └── body[0] > return > field:
    │           ├── type: @primitives$F64
    │           ├── target: of #287 : shapes$Vec2
    │           └── field: x (slot 0)
    ├── instances[0] > instance:
    │   ├── of: pitchOf #16 with T = app$Lute
    │   ├── params[0]: x #392 : app$Lute
    │   └── body[0] > return: Lute.pitch #14 : @primitives$I64
    ├── instances[1] > instance:
    │   ├── of: volleyed #33 with T = app$Yeoman
    │   ├── params[0]: a #387 : app$Yeoman
    │   ├── body[0] > let:
    │   │   ├── local: b #388 : app$Fletched
    │   │   └── value > call:
    │   │       ├── type: app$Fletched
    │   │       ├── callee: nocked #32
    │   │       └── args[0]: a #387 : app$Yeoman
    │   ├── body[1] > let:
    │   │   ├── local: n #389 : @primitives$I64
    │   │   └── value > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: sharpness #26
    │   │       └── args[0]: b #388 : app$Fletched
    │   └── body[2] > return: n #389 : @primitives$I64
    ├── instances[2] > instance:
    │   ├── of: Butt #35 with T = app$Yeoman
    │   ├── params[0]: a #391 : app$Yeoman
    │   └── body[0] > return > init:
    │       ├── type: app$Butt[app$Yeoman]
    │       ├── fields[0] > field:
    │       │   ├── name: bolt (slot 0)
    │       │   └── value > call:
    │       │       ├── type: app$Fletched
    │       │       ├── callee: nocked #32
    │       │       └── args[0]: a #391 : app$Yeoman
    │       └── fields[1] > field:
    │           ├── name: count (slot 1)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 1 : @concepts$Int
    ├── instances[3] > instance:
    │   ├── of: quivered #36 with T = app$Yeoman
    │   ├── params[0]: b #390 : app$Butt[app$Yeoman]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: sharpness #26
    │       └── args[0] > field:
    │           ├── type: app$Fletched
    │           ├── target: b #390 : app$Butt[app$Yeoman]
    │           └── field: bolt (slot 0)
    ├── instances[4] > instance:
    │   ├── of: each #58 with T = app$Lamp
    │   ├── params[0]: values #384 : &@primitives$ListRef[^app$Lamp]
    │   ├── params[1]: body #385 : @concepts$Block[app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = app$Lamp
    │   │   │   └── args[0]: values #384 : &@primitives$ListRef[^app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #386 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = app$Lamp
    │   │           │   ├── target: values #384 : &@primitives$ListRef[^app$Lamp]
    │   │           │   └── args[0]: position #386 : @primitives$I64
    │   │           └── args[1]: body #385 : @concepts$Block[app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[5] > instance:
    │   ├── of: each #59 with T = app$Lamp
    │   ├── params[0]: values #381 : &@primitives$ListRef[&app$Lamp]
    │   ├── params[1]: body #382 : @concepts$Block[&app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = app$Lamp
    │   │   │   └── args[0]: values #381 : &@primitives$ListRef[&app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #383 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: &app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = app$Lamp
    │   │           │   ├── target: values #381 : &@primitives$ListRef[&app$Lamp]
    │   │           │   └── args[0]: position #383 : @primitives$I64
    │   │           └── args[1]: body #382 : @concepts$Block[&app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[6] > instance:
    │   ├── of: Crate #71 with T = @primitives$I64
    │   ├── params[0]: held #373 : ^@primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Crate[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #373 : @primitives$I64
    ├── instances[7] > instance:
    │   ├── of: Crate #71 with T = app$Gauge
    │   ├── params[0]: held #380 : ^app$Gauge
    │   └── body[0] > return > init:
    │       ├── type: app$Crate[app$Gauge]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #380 : app$Gauge
    ├── instances[8] > instance:
    │   ├── of: Slot #73 with T = @primitives$I64
    │   ├── params[0]: held #377 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Slot[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #377 : @primitives$I64
    ├── instances[9] > instance:
    │   ├── of: Pointer #75 with T = app$Gauge
    │   ├── params[0]: at #375 : &app$Gauge
    │   └── body[0] > return > init:
    │       ├── type: app$Pointer[app$Gauge]
    │       └── fields[0] > field:
    │           ├── name: at (slot 0)
    │           └── value: at #375 : &app$Gauge
    ├── instances[10] > instance:
    │   ├── of: packed #76 with T = @primitives$I64
    │   ├── params[0]: held #378 : ^@primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[@primitives$I64]
    │       ├── ctor: Crate #71 with T = @primitives$I64
    │       └── args[0]: held #378 : @primitives$I64
    ├── instances[11] > instance:
    │   ├── of: packed #76 with T = app$Gauge
    │   ├── params[0]: held #379 : ^app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[app$Gauge]
    │       ├── ctor: Crate #71 with T = app$Gauge
    │       └── args[0]: held #379 : app$Gauge
    ├── instances[12] > instance:
    │   ├── of: slotted #77 with T = @primitives$I64
    │   ├── params[0]: held #376 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Slot[@primitives$I64]
    │       ├── ctor: Slot #73 with T = @primitives$I64
    │       └── args[0]: held #376 : @primitives$I64
    ├── instances[13] > instance:
    │   ├── of: touched #78 with T = app$Gauge
    │   ├── params[0]: at #374 : &app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[14] > instance:
    │   ├── of: widened #79 with T = @primitives$I64
    │   ├── params[0]: held #372 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[@primitives$I64]
    │       ├── ctor: Crate #71 with T = @primitives$I64
    │       └── args[0]: held #372 : @primitives$I64
    ├── instances[15] > instance:
    │   ├── of: forwarded #80 with T = app$Gauge
    │   ├── params[0]: at #371 : &app$Gauge
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: touched #78 with T = app$Gauge
    │       └── args[0]: at #371 : &app$Gauge
    ├── instances[16] > instance:
    │   ├── of: anywhere #81 with T = app$Gauge
    │   ├── params[0]: at #369 : &app$Gauge
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: counted #82 with T = app$Gauge
    │       └── args[0]: at #369 : &app$Gauge
    ├── instances[17] > instance:
    │   ├── of: counted #82 with T = app$Gauge
    │   ├── params[0]: x #370 : app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[18] > instance:
    │   ├── of: weighed #83 with S = @primitives$I64
    │   ├── params[0]: this #367 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[19] > instance:
    │   ├── of: weighed #83 with S = app$Gauge
    │   ├── params[0]: this #368 : app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[20] > instance:
    │   ├── of: matched #94 with T = app$Coin
    │   ├── params[0]: a #365 : app$Coin
    │   ├── params[1]: b #366 : app$Coin
    │   └── body[0] > return > coerce:
    │       ├── type: @primitives$Bool
    │       ├── ctor: @primitives$Bool #87
    │       └── value > op:
    │           ├── type: app$Verdict
    │           ├── op: ==
    │           ├── impl: == #90
    │           ├── left: a #365 : app$Coin
    │           └── right: b #366 : app$Coin
    ├── instances[21] > instance:
    │   ├── of: matched #94 with T = app$Dial
    │   ├── params[0]: a #359 : app$Dial
    │   ├── params[1]: b #360 : app$Dial
    │   └── body[0] > return > op:
    │       ├── type: @primitives$Bool
    │       ├── op: ==
    │       ├── impl: == #93
    │       ├── left: a #359 : app$Dial
    │       └── right: b #360 : app$Dial
    ├── instances[22] > instance:
    │   ├── of: alike #96 with T = app$Coin
    │   ├── params[0]: a #363 : app$Coin
    │   ├── params[1]: b #364 : app$Coin
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Bool
    │       ├── callee: matched #94 with T = app$Coin
    │       ├── args[0]: a #363 : app$Coin
    │       └── args[1]: b #364 : app$Coin
    ├── instances[23] > instance:
    │   ├── of: pick #109 with T = @primitives$F64
    │   ├── params[0]: first #343 : @primitives$F64
    │   ├── params[1]: second #344 : @primitives$F64
    │   ├── params[2]: takeFirst #345 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #346 : @primitives$F64
    │   │   └── value: second #344 : @primitives$F64
    │   ├── body[1] > let:
    │   │   ├── local: ran #347 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #104
    │   │       ├── args[0]: takeFirst #345 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #346 : @primitives$F64
    │   │           └── value: first #343 : @primitives$F64
    │   └── body[2] > return: chosen #346 : @primitives$F64
    ├── instances[24] > instance:
    │   ├── of: pick #109 with T = @primitives$I64
    │   ├── params[0]: first #348 : @primitives$I64
    │   ├── params[1]: second #349 : @primitives$I64
    │   ├── params[2]: takeFirst #350 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #351 : @primitives$I64
    │   │   └── value: second #349 : @primitives$I64
    │   ├── body[1] > let:
    │   │   ├── local: ran #352 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #104
    │   │       ├── args[0]: takeFirst #350 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #351 : @primitives$I64
    │   │           └── value: first #348 : @primitives$I64
    │   └── body[2] > return: chosen #351 : @primitives$I64
    ├── instances[25] > instance:
    │   ├── of: Pair #111 with T = @primitives$F64
    │   ├── params[0]: left #353 : @primitives$F64
    │   ├── params[1]: right #354 : @primitives$F64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$F64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #353 : @primitives$F64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #354 : @primitives$F64
    ├── instances[26] > instance:
    │   ├── of: Pair #111 with T = @primitives$I64
    │   ├── params[0]: left #355 : @primitives$I64
    │   ├── params[1]: right #356 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$I64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #355 : @primitives$I64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #356 : @primitives$I64
    ├── instances[27] > instance:
    │   ├── of: leftHalf #112 with T = @primitives$F64
    │   ├── params[0]: pair #341 : app$Pair[@primitives$F64]
    │   └── body[0] > return > field:
    │       ├── type: @primitives$F64
    │       ├── target: pair #341 : app$Pair[@primitives$F64]
    │       └── field: left (slot 0)
    ├── instances[28] > instance:
    │   ├── of: leftHalf #112 with T = @primitives$I64
    │   ├── params[0]: pair #342 : app$Pair[@primitives$I64]
    │   └── body[0] > return > field:
    │       ├── type: @primitives$I64
    │       ├── target: pair #342 : app$Pair[@primitives$I64]
    │       └── field: left (slot 0)
    ├── instances[29] > instance:
    │   ├── of: elementCount #113 with T = @primitives$I64, n = 3
    │   ├── params[0]: values #340 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[30] > instance:
    │   ├── of: measured #114 with n = 3
    │   ├── params[0]: values #339 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[31] > instance:
    │   ├── of: relayed #115 with n = 3
    │   ├── params[0]: values #335 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: measured #114 with n = 3
    │       ├── args[0]: values #335 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: n = 3 : @concepts$Int
    ├── instances[32] > instance:
    │   ├── of: forwarded #116 with count = 3
    │   ├── params[0]: values #334 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: relayed #115 with n = 3
    │       ├── args[0]: values #334 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: count = 3 : @concepts$Int
    ├── instances[33] > instance:
    │   ├── of: sizedLike #117 with n = 3
    │   ├── params[0]: values #336 : @primitives$Array[@primitives$I64, 3]
    │   ├── body[0] > let:
    │   │   ├── local: measure #338 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │   └── value > lambda:
    │   │       ├── type: [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │       ├── params[0]: held #337 : @primitives$Array[@primitives$I64, 3]
    │   │       └── body[0] > return > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: n = 3 : @concepts$Int
    │   └── body[1] > return > call_value:
    │       ├── type: @primitives$I64
    │       ├── callee: measure #338 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │       └── args[0]: values #336 : @primitives$Array[@primitives$I64, 3]
    ├── instances[34] > instance:
    │   ├── of: Holder #126 with T = @primitives$I64
    │   ├── params[0]: item #333 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Holder[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: item (slot 0)
    │           └── value: item #333 : @primitives$I64
    ├── instances[35] > instance:
    │   ├── of: relayed #127 with T = @primitives$I64
    │   ├── params[0]: seed #331 : ^@primitives$I64
    │   ├── body[0] > let:
    │   │   ├── local: kept #332 : @primitives$I64
    │   │   └── value: seed #331 : @primitives$I64
    │   └── body[1] > return: kept #332 : @primitives$I64
    ├── instances[36] > instance:
    │   ├── of: relayed #127 with T = shapes$Shape
    │   ├── params[0]: seed #329 : ^shapes$Shape
    │   ├── body[0] > let:
    │   │   ├── local: kept #330 : ^shapes$Shape
    │   │   └── value: seed #329 : shapes$Shape
    │   └── body[1] > return: kept #330 : shapes$Shape
    ├── instances[37] > instance:
    │   ├── of: zeroed #128 with T = app$Grain
    │   ├── params[0]: like #327 : app$Grain
    │   ├── body[0] > let:
    │   │   ├── local: made #328 : app$Grain
    │   │   └── value > construct:
    │   │       ├── type: app$Grain
    │   │       ├── ctor: Grain #140
    │   │       └── args[0]: 0 : @concepts$Int
    │   └── body[1] > return: made #328 : app$Grain
    ├── instances[38] > instance:
    │   ├── of: Pair.zeros #141 with T = app$Grain
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[app$Grain]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value > construct:
    │       │       ├── type: app$Grain
    │       │       ├── ctor: Grain #140
    │       │       └── args[0]: 0 : @concepts$Int
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value > construct:
    │               ├── type: app$Grain
    │               ├── ctor: Grain #140
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[39] > instance:
    │   ├── of: Rack #145 with T = @primitives$I64
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Rack[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: duos (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[^app$Duo[@primitives$I64]]
    │               ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │               └── args[0]: type ^app$Duo[@primitives$I64] : Type
    ├── instances[40] > instance:
    │   ├── of: Tally #146 with T = @primitives$Array[@primitives$I64, 4], n = 4
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[@primitives$Array[@primitives$I64, 4], 4]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[41] > instance:
    │   ├── of: Tally #146 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[42] > instance:
    │   ├── of: Tally #146 with T = [@primitives$I64|@primitives$F64], n = 1
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[[@primitives$I64|@primitives$F64], 1]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[43] > instance:
    │   ├── of: Tally #146 with T = app$Duo[&shapes$Shape], n = 3
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[app$Duo[&shapes$Shape], 3]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[44] > instance:
    │   ├── of: Tally #147 with T = shapes$Shape, n = 2
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[&shapes$Shape, 2]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[45] > instance:
    │   ├── of: Grid #149 with T = @primitives$I64, n = 4
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Grid[@primitives$I64, 4]
    │       └── fields[0] > field:
    │           ├── name: rows (slot 0)
    │           └── value > construct:
    │               ├── type: app$Tally[@primitives$Array[@primitives$I64, 4], 4]
    │               ├── ctor: Tally #146 with T = @primitives$Array[@primitives$I64, 4], n = 4
    │               ├── args[0]: type @primitives$Array[@primitives$I64, 4] : Type
    │               └── args[1]: n = 4 : @concepts$Int
    ├── instances[46] > instance:
    │   ├── of: emptyOf #151 with T = [@primitives$I64|@primitives$F64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │       ├── ctor: @primitives$ListRef with T = [@primitives$I64|@primitives$F64]
    │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    ├── instances[47] > instance:
    │   ├── of: emptyOf #152 with T = app$Duo[&shapes$Shape]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[^app$Duo[&shapes$Shape]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[&shapes$Shape]
    │       └── args[0]: type ^app$Duo[&shapes$Shape] : Type
    ├── instances[48] > instance:
    │   ├── of: emptyOf #152 with T = app$Duo[@primitives$I64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[^app$Duo[@primitives$I64]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │       └── args[0]: type ^app$Duo[@primitives$I64] : Type
    ├── instances[49] > instance:
    │   ├── of: zeroOf #153 with T = app$Grain
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: app$Grain
    │       ├── ctor: Grain #140
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[50] > instance:
    │   ├── of: sized #154 with T = app$Duo[@primitives$F64]
    │   ├── params[0]: this #324 : @primitives$I64
    │   └── body[0] > return: this #324 : @primitives$I64
    ├── instances[51] > instance:
    │   ├── of: sized #155 with T = shapes$Shape
    │   ├── params[0]: this #326 : @primitives$I64
    │   └── body[0] > return: this #326 : @primitives$I64
    ├── instances[52] > instance:
    │   ├── of: bump #156 with T = app$Duo[@primitives$I64]
    │   ├── params[0]: this #325 : @primitives$I64
    │   ├── body[0] > assign:
    │   │   ├── target: this #325 : @primitives$I64
    │   │   └── value > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0]: this #325 : @primitives$I64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 1 : @concepts$Int
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[53] > instance:
    │   ├── of: spin #162 with T = @primitives$I64
    │   ├── params[0]: n #320 : @primitives$I64
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: spin #162 with T = @primitives$I64
    │       ├── args[0]: type @primitives$I64 : Type
    │       └── args[1]: n #320 : @primitives$I64
    ├── instances[54] > instance:
    │   ├── of: markOf #171 with T = app$Mark
    │   ├── params[0]: value #319 : app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[55] > instance:
    │   ├── of: keptOf #172 with T = app$Mark
    │   ├── params[0]: value #318 : &app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[56] > instance:
    │   ├── of: modeNamed #173 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[57] > instance:
    │   ├── of: modeNamed #174 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[58] > instance:
    │   ├── of: modeNamed #175 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 3 : @concepts$Int
    ├── instances[59] > instance:
    │   ├── of: storedBy #178 with T = @primitives$I64
    │   ├── params[0]: value #317 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[60] > instance:
    │   ├── of: storedBy #179 with T = app$Mark
    │   ├── params[0]: value #316 : ^app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[61] > instance:
    │   ├── of: listed #181 with T = app$Mark
    │   ├── params[0]: values #315 : &@primitives$ListRef[^app$Mark]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 3 : @concepts$Int
    ├── instances[62] > instance:
    │   ├── of: listed #182 with T = app$Mark
    │   ├── params[0]: values #314 : &@primitives$ListRef[&app$Mark]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[63] > instance:
    │   ├── of: Armory #187 with T = app$Arrow
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Armory[app$Arrow]
    │       └── fields[0] > field:
    │           ├── name: racks (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[^app$Arrow]
    │               ├── ctor: @primitives$ListRef with T = app$Arrow
    │               └── args[0]: type ^app$Arrow : Type
    ├── instances[64] > instance:
    │   ├── of: Armory #188 with T = app$Arrow
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Armory[&app$Arrow]
    │       └── fields[0] > field:
    │           ├── name: racks (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[&app$Arrow]
    │               ├── ctor: @primitives$ListRef with T = app$Arrow
    │               └── args[0]: type &app$Arrow : Type
    ├── instances[65] > instance:
    │   ├── of: tallied #197 with T = @primitives$I64
    │   ├── params[0]: values #313 : &@primitives$ListRef[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = @primitives$I64
    │       └── args[0]: values #313 : &@primitives$ListRef[@primitives$I64]
    ├── instances[66] > instance:
    │   ├── of: tallied #198 with T = app$Arrow
    │   ├── params[0]: values #312 : &@primitives$ListRef[^app$Arrow]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = app$Arrow
    │       └── args[0]: values #312 : &@primitives$ListRef[^app$Arrow]
    ├── instances[67] > instance:
    │   ├── of: tallied #199 with T = app$Arrow
    │   ├── params[0]: values #311 : &@primitives$ListRef[&app$Arrow]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = app$Arrow
    │       └── args[0]: values #311 : &@primitives$ListRef[&app$Arrow]
    ├── instances[68] > instance:
    │   ├── of: volley #206 with T = app$Bow
    │   ├── params[0]: this #310 : app$Bow
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: fire #205
    │   │   └── args[0]: this #310 : app$Bow
    │   ├── body[1] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: fire #205
    │   │   └── args[0]: this #310 : app$Bow
    │   └── body[2] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[69] > instance:
    │   ├── of: merged #216 with T = app$Scoreboard
    │   ├── params[0]: x #308 : app$Scoreboard
    │   └── body[0] > return > op:
    │       ├── type: app$Scoreboard
    │       ├── op: +
    │       ├── impl: + #215
    │       ├── left: x #308 : app$Scoreboard
    │       └── right: x #308 : app$Scoreboard
    ├── instances[70] > instance:
    │   ├── of: salvo #218 with T = app$Bow
    │   ├── params[0]: this #309 : app$Bow
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: volley #206 with T = app$Bow
    │   │   └── args[0]: this #309 : app$Bow
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[71] > instance:
    │   ├── of: Medal #222 with T = @primitives$I64
    │   ├── params[0]: held #307 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Medal[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #307 : @primitives$I64
    ├── instances[72] > instance:
    │   ├── of: shine #223 with T = @primitives$I64
    │   ├── params[0]: this #306 : app$Medal[@primitives$I64]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[73] > instance:
    │   ├── of: buffed #224 with T = app$Medal[@primitives$I64]
    │   ├── params[0]: x #305 : app$Medal[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: shine #223 with T = @primitives$I64
    │       └── args[0]: x #305 : app$Medal[@primitives$I64]
    ├── instances[74] > instance:
    │   ├── of: hunt #234 with U = app$Stag
    │   ├── params[0]: this #303 : app$Longbow
    │   ├── params[1]: target #304 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: spotted #231
    │       └── args[0]: target #304 : app$Stag
    ├── instances[75] > instance:
    │   ├── of: volleyAt #235 with T = app$Javelin, U = app$Stag
    │   ├── params[0]: this #297 : app$Javelin
    │   ├── params[1]: at #298 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: hunt #239 with U = app$Stag
    │       ├── args[0]: this #297 : app$Javelin
    │       └── args[1]: at #298 : app$Stag
    ├── instances[76] > instance:
    │   ├── of: volleyAt #235 with T = app$Longbow, U = app$Stag
    │   ├── params[0]: this #301 : app$Longbow
    │   ├── params[1]: at #302 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: hunt #234 with U = app$Stag
    │       ├── args[0]: this #301 : app$Longbow
    │       └── args[1]: at #302 : app$Stag
    ├── instances[77] > instance:
    │   ├── of: hunt #239 with U = app$Stag
    │   ├── params[0]: this #299 : app$Javelin
    │   ├── params[1]: target #300 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: spotted #231
    │       └── args[0]: target #300 : app$Stag
    ├── instances[78] > instance:
    │   ├── of: measured #245 with T = app$Ruler
    │   ├── params[0]: x #296 : app$Ruler
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[79] > instance:
    │   ├── of: fromZero #250 with T = app$Counted
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: app$Counted
    │       ├── ctor: Counted #249
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[80] > instance:
    │   ├── of: lodged #256 with T = app$Inn
    │   ├── params[0]: x #295 : app$Inn
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[81] > instance:
    │   ├── of: capOf #260 with T = app$Inn
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: Inn.cap #259
    │       └── args:
    ├── instances[82] > instance:
    │   ├── of: slashed #272 with T = app$Saber
    │   ├── params[0]: b #294 : app$Saber
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[83] > instance:
    │   ├── of: buffedUp #280 with T = app$Brooch
    │   ├── params[0]: x #293 : app$Brooch
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[84] > instance:
    │   ├── of: glazed #281 with T = app$Brooch
    │   ├── params[0]: x #292 : app$Brooch
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: burnish #287
    │   │   └── args[0]: x #292 : app$Brooch
    │   ├── body[1] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: rub #288
    │   │   ├── args[0]: x #292 : app$Brooch
    │   │   └── args[1] > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 2 : @concepts$Int
    │   ├── body[2] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: buffedUp #280 with T = app$Brooch
    │   │   └── args[0]: x #292 : app$Brooch
    │   └── body[3] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[85] > instance:
    │   ├── of: varnished #284 with T = app$Brooch
    │   ├── params[0]: x #291 : app$Brooch
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: burnish #287
    │   │   └── args[0]: x #291 : app$Brooch
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[86] > instance:
    │   ├── of: combed #293 with T = app$Plank
    │   ├── params[0]: x #290 : app$Plank
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: sand #304
    │   │   ├── args[0]: x #290 : app$Plank
    │   │   └── args[1] > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 80 : @concepts$Int
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[87] > instance:
    │   ├── of: grained #294 with T = app$Plank
    │   ├── params[0]: x #289 : app$Plank
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: combed #293 with T = app$Plank
    │       └── args[0]: x #289 : app$Plank
    ├── instances[88] > instance:
    │   ├── of: stockedUp #313 with T = app$Larder
    │   ├── params[0]: x #288 : app$Larder
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    └── instances[89] > instance:
        ├── of: drive #361 with S = app$Steps
        ├── params[0]: this #321 : app$Steps
        ├── params[1]: step #322 : [@primitives$Bool|this app$Steps] mut
        ├── body[0] > do > call:
        │   ├── type: @primitives$Unit
        │   ├── callee: @controlflow$work with S = app$Steps, R = @primitives$Bool
        │   ├── args[0]: this #321 : app$Steps
        │   ├── args[1]: step #322 : [@primitives$Bool|this app$Steps] mut
        │   └── args[2] > lambda:
        │       ├── type: [@primitives$Bool|@primitives$Bool]
        │       ├── params[0]: result #323 : @primitives$Bool
        │       └── body[0] > return: result #323 : @primitives$Bool
        └── body[1] > return > construct:
            ├── type: @primitives$Unit
            ├── ctor: @primitives$Unit
            └── args:
