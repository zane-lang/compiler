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
    │   │   │   ├── callee: times #307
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
    │   │   │   ├── callee: times #307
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
    │   │   │   ├── callee: times #307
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
    │   ├── decls[44] > type:
    │   │   ├── name: Gauge #67
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[45] > verb:
    │   │   ├── signature: Gauge(@primitives$I64) #68
    │   │   ├── params[0]: level #35 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Gauge
    │   │       └── fields[0] > field:
    │   │           ├── name: level (slot 0)
    │   │           └── value: level #35 : @primitives$I64
    │   ├── decls[46] > type:
    │   │   ├── name: Crate #69
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[47] > verb:
    │   │   ├── signature: Crate(^T) #70
    │   │   └── body: checked per instance
    │   ├── decls[48] > type:
    │   │   ├── name: Slot #71
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[49] > verb:
    │   │   ├── signature: Slot(T) #72
    │   │   └── body: checked per instance
    │   ├── decls[50] > type:
    │   │   ├── name: Pointer #73
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[51] > verb:
    │   │   ├── signature: Pointer(&T) #74
    │   │   └── body: checked per instance
    │   ├── decls[52] > verb:
    │   │   ├── signature: ^app$Crate[T] packed(^T) #75
    │   │   └── body: checked per instance
    │   ├── decls[53] > verb:
    │   │   ├── signature: app$Slot[T] slotted(T) #76
    │   │   └── body: checked per instance
    │   ├── decls[54] > verb:
    │   │   ├── signature: @primitives$I64 touched(&T) #77
    │   │   └── body: checked per instance
    │   ├── decls[55] > verb:
    │   │   ├── signature: ^app$Crate[T] widened(T) #78
    │   │   └── body: checked per instance
    │   ├── decls[56] > verb:
    │   │   ├── signature: @primitives$I64 forwarded(&T) #79
    │   │   └── body: checked per instance
    │   ├── decls[57] > verb:
    │   │   ├── signature: @primitives$I64 anywhere(&T) #80
    │   │   └── body: checked per instance
    │   ├── decls[58] > verb:
    │   │   ├── signature: @primitives$I64 counted(T) #81
    │   │   └── body: checked per instance
    │   ├── decls[59] > verb:
    │   │   ├── signature: @primitives$I64 weighed(this S) #82
    │   │   └── body: checked per instance
    │   ├── decls[60] > verb:
    │   │   ├── signature: @primitives$Unit kinds() #83
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: gauge #36 : app$Gauge
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Gauge
    │   │   │       ├── ctor: Gauge #68
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: a #37 : ^app$Crate[app$Gauge]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Crate[app$Gauge]
    │   │   │       ├── callee: packed #75 with T = app$Gauge
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Gauge
    │   │   │           ├── ctor: Gauge #68
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: b #38 : ^app$Crate[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Crate[@primitives$I64]
    │   │   │       ├── callee: packed #75 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: c #39 : app$Slot[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Slot[@primitives$I64]
    │   │   │       ├── callee: slotted #76 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: d #40 : app$Pointer[app$Gauge]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pointer[app$Gauge]
    │   │   │       ├── ctor: Pointer #74 with T = app$Gauge
    │   │   │       └── args[0]: gauge #36 : app$Gauge
    │   │   ├── body[5] > let:
    │   │   │   ├── local: e #41 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: touched #77 with T = app$Gauge
    │   │   │       └── args[0]: gauge #36 : app$Gauge
    │   │   ├── body[6] > let:
    │   │   │   ├── local: f #42 : ^app$Crate[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Crate[@primitives$I64]
    │   │   │       ├── callee: widened #78 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[7] > let:
    │   │   │   ├── local: g #43 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: forwarded #79 with T = app$Gauge
    │   │   │       └── args[0]: gauge #36 : app$Gauge
    │   │   ├── body[8] > let:
    │   │   │   ├── local: h #44 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: anywhere #80 with T = app$Gauge
    │   │   │       └── args[0]: gauge #36 : app$Gauge
    │   │   ├── body[9] > let:
    │   │   │   ├── local: i #45 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: weighed #82 with S = app$Gauge
    │   │   │       └── args[0]: gauge #36 : app$Gauge
    │   │   ├── body[10] > let:
    │   │   │   ├── local: j #46 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: weighed #82 with S = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   └── body[11] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[61] > alias:
    │   │   ├── name: Int #84
    │   │   └── target: @primitives$I64
    │   ├── decls[62] > alias:
    │   │   ├── name: Float #85
    │   │   └── target: @primitives$F64
    │   ├── decls[63] > alias:
    │   │   ├── name: Bool #86
    │   │   └── target: @primitives$Bool
    │   ├── decls[64] > alias:
    │   │   ├── name: Unit #87
    │   │   └── target: @primitives$Unit
    │   ├── decls[65] > alias:
    │   │   ├── name: String #88
    │   │   └── target: @primitives$String
    │   ├── decls[66] > alias:
    │   │   ├── name: Array #89
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[67] > verb:
    │   │   ├── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #90
    │   │   ├── params[0]: condition #47 : @primitives$Bool
    │   │   ├── params[1]: body #48 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: condition #47 : @primitives$Bool
    │   │   │   └── args[1]: body #48 : @concepts$Block[@primitives$Unit]
    │   │   └── body[1] > return: condition #47 : @primitives$Bool
    │   ├── decls[68] > verb:
    │   │   ├── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #91
    │   │   ├── params[0]: this #49 : @primitives$Bool
    │   │   ├── params[1]: condition #50 : @primitives$Bool
    │   │   ├── params[2]: body #51 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$conjoin
    │   │   │   │   ├── args[0] > call:
    │   │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   │   ├── callee: @operators$not
    │   │   │   │   │   └── args[0]: this #49 : @primitives$Bool
    │   │   │   │   └── args[1]: condition #50 : @primitives$Bool
    │   │   │   └── args[1]: body #51 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[1] > assign:
    │   │   │   ├── target: this #49 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$disjoin
    │   │   │       ├── args[0]: this #49 : @primitives$Bool
    │   │   │       └── args[1]: condition #50 : @primitives$Bool
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[69] > verb:
    │   │   ├── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #92
    │   │   ├── params[0]: this #52 : @primitives$Bool
    │   │   ├── params[1]: body #53 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$not
    │   │   │   │   └── args[0]: this #52 : @primitives$Bool
    │   │   │   └── args[1]: body #53 : @concepts$Block[@primitives$Unit]
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[70] > verb:
    │   │   ├── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #93
    │   │   ├── params[0]: this #54 : @primitives$I64
    │   │   ├── params[1]: end #55 : @primitives$I64
    │   │   ├── params[2]: body #56 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── callee: @operators$add
    │   │   │   │   ├── args[0] > call:
    │   │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   │   ├── callee: @operators$add
    │   │   │   │   │   ├── args[0]: end #55 : @primitives$I64
    │   │   │   │   │   └── args[1] > call:
    │   │   │   │   │       ├── type: @primitives$I64
    │   │   │   │   │       ├── callee: @operators$negate
    │   │   │   │   │       └── args[0]: this #54 : @primitives$I64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 1 : @concepts$Int
    │   │   │   ├── args[1] > block[0] > do > call:
    │   │   │   │   ├── type: @primitives$Unit
    │   │   │   │   ├── callee: @controlflow$branch
    │   │   │   │   ├── args[0]: true : @primitives$Bool
    │   │   │   │   └── args[1]: body #56 : @concepts$Block[@primitives$Unit]
    │   │   │   └── args[1] > block[1] > assign:
    │   │   │       ├── target: this #54 : @primitives$I64
    │   │   │       └── value > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0]: this #54 : @primitives$I64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[71] > verb:
    │   │   ├── signature: @primitives$Unit say(@primitives$String) #94
    │   │   ├── params[0]: text #57 : @primitives$String
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @runtime$print
    │   │   │   ├── args[0]: @program$console : @runtime$Console
    │   │   │   └── args[1]: text #57 : @primitives$String
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[72] > verb:
    │   │   ├── signature: T pick(T, T, @primitives$Bool) #95
    │   │   └── body: checked per instance
    │   ├── decls[73] > type:
    │   │   ├── name: Pair #96
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[74] > verb:
    │   │   ├── signature: Pair(T, T) #97
    │   │   └── body: checked per instance
    │   ├── decls[75] > verb:
    │   │   ├── signature: T leftHalf(app$Pair[T]) #98
    │   │   └── body: checked per instance
    │   ├── decls[76] > verb:
    │   │   ├── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #99
    │   │   └── body: checked per instance
    │   ├── decls[77] > verb:
    │   │   ├── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #100
    │   │   └── body: checked per instance
    │   ├── decls[78] > verb:
    │   │   ├── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #101
    │   │   └── body: checked per instance
    │   ├── decls[79] > verb:
    │   │   ├── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #102
    │   │   └── body: checked per instance
    │   ├── decls[80] > verb:
    │   │   ├── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #103
    │   │   └── body: checked per instance
    │   ├── decls[81] > verb:
    │   │   ├── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #104
    │   │   ├── params[0]: x #58 : @concepts$Int
    │   │   ├── params[1]: y #59 : @concepts$Int
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$I64]
    │   │       ├── ctor: Pair #97 with T = @primitives$I64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── ctor: @primitives$I64
    │   │       │   └── args[0]: x #58 : @concepts$Int
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: y #59 : @concepts$Int
    │   ├── decls[82] > verb:
    │   │   ├── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #105
    │   │   ├── params[0]: x #60 : @concepts$Float
    │   │   ├── params[1]: y #61 : @concepts$Float
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$F64]
    │   │       ├── ctor: Pair #97 with T = @primitives$F64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── ctor: @primitives$F64
    │   │       │   └── args[0]: x #60 : @concepts$Float
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: y #61 : @concepts$Float
    │   ├── decls[83] > verb:
    │   │   ├── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #106
    │   │   ├── params[0]: numerator #62 : @primitives$F64
    │   │   ├── params[1]: denominator #63 : @primitives$F64
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Bool
    │   │   │   ├── callee: if #90
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$equal
    │   │   │   │   ├── args[0]: denominator #63 : @primitives$F64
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
    │   │   │   ├── callee: if #90
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$lessThan
    │   │   │   │   ├── args[0]: denominator #63 : @primitives$F64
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
    │   │       ├── args[0]: numerator #62 : @primitives$F64
    │   │       └── args[1]: denominator #63 : @primitives$F64
    │   ├── decls[84] > type:
    │   │   ├── name: Crew #107
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[85] > verb:
    │   │   ├── signature: Crew(^shapes$Shape, &shapes$Shape) #108
    │   │   ├── params[0]: lead #64 : ^shapes$Shape
    │   │   ├── params[1]: backup #65 : &shapes$Shape
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Crew
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: lead (slot 0)
    │   │       │   └── value: lead #64 : shapes$Shape
    │   │       └── fields[1] > field:
    │   │           ├── name: backup (slot 1)
    │   │           └── value: backup #65 : &shapes$Shape
    │   ├── decls[86] > verb:
    │   │   ├── signature: ^shapes$Shape grown(^shapes$Shape) #109
    │   │   ├── params[0]: shape #66 : ^shapes$Shape
    │   │   ├── body[0] > let:
    │   │   │   ├── local: kept #67 : ^shapes$Shape
    │   │   │   └── value: shape #66 : shapes$Shape
    │   │   └── body[1] > return: kept #67 : shapes$Shape
    │   ├── decls[87] > verb:
    │   │   ├── signature: &shapes$Shape leadOf(&app$Crew) #110
    │   │   ├── params[0]: crew #68 : &app$Crew
    │   │   └── body[0] > return > field:
    │   │       ├── type: shapes$Shape
    │   │       ├── target: crew #68 : &app$Crew
    │   │       └── field: lead (slot 0)
    │   ├── decls[88] > type:
    │   │   ├── name: Holder #111
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[89] > verb:
    │   │   ├── signature: Holder(T) #112
    │   │   └── body: checked per instance
    │   ├── decls[90] > verb:
    │   │   ├── signature: ^T relayed(^T) #113
    │   │   └── body: checked per instance
    │   ├── decls[91] > verb:
    │   │   ├── signature: ^T zeroed(T) #114
    │   │   └── body: checked per instance
    │   ├── decls[92] > verb:
    │   │   ├── signature: @primitives$String describe(shapes$Corner) #115
    │   │   ├── params[0]: corner #69 : shapes$Corner
    │   │   └── body[0] > return > match:
    │   │       ├── type: @primitives$String
    │   │       ├── scrutinees[0]: corner #69 : shapes$Corner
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
    │   ├── decls[93] > verb:
    │   │   ├── signature: @primitives$Unit?@primitives$String main() #116
    │   │   ├── params:
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #94
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "hello" : @concepts$String
    │   │   ├── body[1] > let:
    │   │   │   ├── local: origin #70 : shapes$Vec2
    │   │   │   └── value > construct:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2.zero #329
    │   │   │       └── args:
    │   │   ├── body[2] > let:
    │   │   │   ├── local: moved #71 : shapes$Vec2
    │   │   │   └── value > op:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── op: +
    │   │   │       ├── impl: + #333
    │   │   │       ├── left: origin #70 : shapes$Vec2
    │   │   │       └── right: 3.0 : @concepts$Float
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: scale #335
    │   │   │   ├── args[0]: moved #71 : shapes$Vec2
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── ctor: @primitives$F64
    │   │   │       └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[4] > let:
    │   │   │   ├── local: flat #72 : shapes$Vec2
    │   │   │   └── value > construct_fields:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2 #330
    │   │   │       └── fields[0] > field:
    │   │   │           ├── name: x (slot 0)
    │   │   │           └── value > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 1.0 : @concepts$Float
    │   │   ├── body[5] > let:
    │   │   │   ├── local: size #73 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: length #334
    │   │   │       └── args[0]: moved #71 : shapes$Vec2
    │   │   ├── body[6] > let:
    │   │   │   ├── local: shape #74 : shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[7] > let:
    │   │   │   ├── local: covered #75 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: area #345
    │   │   │       └── args[0]: shape #74 : shapes$Shape
    │   │   ├── body[8] > let:
    │   │   │   ├── local: radius #76 : @primitives$F64
    │   │   │   └── value > case_read:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── target: shape #74 : shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── handler:
    │   │   │           ├── binder: none
    │   │   │           └── body[0] > resolve > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.0 : @concepts$Float
    │   │   ├── body[9] > let:
    │   │   │   ├── local: half #78 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: safeDivide #106
    │   │   │       ├── args[0]: covered #75 : @primitives$F64
    │   │   │       ├── args[1] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 2.0 : @concepts$Float
    │   │   │       └── handler:
    │   │   │           ├── binder: reason #77 : @primitives$String
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: say #94
    │   │   │           │   └── args[0]: reason #77 : @primitives$String
    │   │   │           └── body[1] > resolve > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.0 : @concepts$Float
    │   │   ├── body[10] > let:
    │   │   │   ├── local: picked #79 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: pick #95 with T = @primitives$I64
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
    │   │   │   ├── local: chance #80 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: pick #95 with T = @primitives$F64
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
    │   │   │   ├── local: pair #81 : app$Pair[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── ctor: Pair #97 with T = @primitives$I64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 3 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[13] > let:
    │   │   │   ├── local: total #82 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: leftHalf #98 with T = @primitives$I64
    │   │   │       └── args[0]: pair #81 : app$Pair[@primitives$I64]
    │   │   ├── body[14] > let:
    │   │   │   ├── local: floats #83 : app$Pair[@primitives$F64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── ctor: Pair #97 with T = @primitives$F64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 1.0 : @concepts$Float
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[15] > let:
    │   │   │   ├── local: both #84 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: leftHalf #98 with T = @primitives$F64
    │   │   │       └── args[0]: floats #83 : app$Pair[@primitives$F64]
    │   │   ├── body[16] > let:
    │   │   │   ├── local: grainZeros #85 : app$Pair[app$Grain]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[app$Grain]
    │   │   │       ├── ctor: Pair.zeros #127 with T = app$Grain
    │   │   │       └── args[0]: type app$Grain : Type
    │   │   ├── body[17] > let:
    │   │   │   ├── local: spare #86 : ^shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 1.0 : @concepts$Float
    │   │   ├── body[18] > assign:
    │   │   │   ├── target: spare #86 : shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── callee: grown #109
    │   │   │       └── args[0]: spare #86 : shapes$Shape
    │   │   ├── body[19] > let:
    │   │   │   ├── local: crew #87 : app$Crew
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Crew
    │   │   │       ├── ctor: Crew #108
    │   │   │       ├── args[0]: spare #86 : shapes$Shape
    │   │   │       └── args[1]: shape #74 : shapes$Shape
    │   │   ├── body[20] > let:
    │   │   │   ├── local: lead #88 : &shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: &shapes$Shape
    │   │   │       ├── callee: leadOf #110
    │   │   │       └── args[0]: crew #87 : app$Crew
    │   │   ├── body[21] > let:
    │   │   │   ├── local: shapes #89 : @primitives$ArrayRef[shapes$Shape, 2]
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
    │   │   │   ├── local: second #90 : &shapes$Shape
    │   │   │   └── value > subscript:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── impl: @primitives$[] with T = shapes$Shape, n = 2
    │   │   │       ├── target: shapes #89 : @primitives$ArrayRef[shapes$Shape, 2]
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[23] > let:
    │   │   │   ├── local: tiles #93 : @primitives$ArrayRef[@primitives$I64, 4]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[@primitives$I64, 4]
    │   │   │       ├── ctor: @primitives$ArrayRef.fill with T = @primitives$I64, n = 4, I = @primitives$I64
    │   │   │       ├── args[0]: 4 : @concepts$Int
    │   │   │       ├── args[1] > lambda:
    │   │   │       │   ├── type: [@primitives$I64|@primitives$I64]
    │   │   │       │   ├── params[0]: n #91 : @primitives$I64
    │   │   │       │   └── body[0] > return > call:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── callee: @operators$multiply
    │   │   │       │       ├── args[0]: n #91 : @primitives$I64
    │   │   │       │       └── args[1]: n #91 : @primitives$I64
    │   │   │       └── args[2] > lambda:
    │   │   │           ├── type: [@primitives$I64|@primitives$I64]
    │   │   │           ├── params[0]: position #92 : @primitives$I64
    │   │   │           └── body[0] > return: position #92 : @primitives$I64
    │   │   ├── body[24] > let:
    │   │   │   ├── local: corners #94 : @primitives$ArrayRef[@primitives$I64, 2]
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
    │   │   │   ├── local: leads #95 : @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.refs with T = shapes$Shape, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[&shapes$Shape, 2]
    │   │   │           ├── items[0]: lead #88 : &shapes$Shape
    │   │   │           └── items[1]: second #90 : &shapes$Shape
    │   │   ├── body[26] > let:
    │   │   │   ├── local: pointed #96 : @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.refs with T = shapes$Shape, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[&shapes$Shape, 2]
    │   │   │           ├── items[0]: shape #74 : shapes$Shape
    │   │   │           └── items[1]: lead #88 : &shapes$Shape
    │   │   ├── body[27] > let:
    │   │   │   ├── local: numbers #97 : @primitives$Array[@primitives$I64, 3]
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
    │   │   │   ├── local: first #98 : @primitives$I64
    │   │   │   └── value > subscript:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── impl: @primitives$[] with T = @primitives$I64, n = 3
    │   │   │       ├── target: numbers #97 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[29] > let:
    │   │   │   ├── local: length #99 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: elementCount #99 with T = @primitives$I64, n = 3
    │   │   │       └── args[0]: numbers #97 : @primitives$Array[@primitives$I64, 3]
    │   │   ├── body[30] > let:
    │   │   │   ├── local: sized #100 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: measured #100 with n = 3
    │   │   │       ├── args[0]: numbers #97 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[31] > let:
    │   │   │   ├── local: like #101 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sizedLike #103 with n = 3
    │   │   │       ├── args[0]: numbers #97 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[32] > let:
    │   │   │   ├── local: passed #102 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: forwarded #102 with count = 3
    │   │   │       ├── args[0]: numbers #97 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[33] > let:
    │   │   │   ├── local: ints #103 : app$Pair[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── callee: pairOf #104
    │   │   │       ├── args[0]: 2 : @concepts$Int
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[34] > let:
    │   │   │   ├── local: decimals #104 : app$Pair[@primitives$F64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── callee: pairOf #105
    │   │   │       ├── args[0]: 2.5 : @concepts$Float
    │   │   │       └── args[1]: 3.5 : @concepts$Float
    │   │   ├── body[35] > let:
    │   │   │   ├── local: label #105 : @primitives$String
    │   │   │   └── value > map_read:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── target: .topLeft : shapes$Corner
    │   │   │       └── map: label #339
    │   │   ├── body[36] > let:
    │   │   │   ├── local: named #106 : @primitives$String
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String #347
    │   │   │       └── args[0]: moved #71 : shapes$Vec2
    │   │   ├── body[37] > let:
    │   │   │   ├── local: stopped #107 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: if #90
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$Bool
    │   │   │       │   ├── callee: @operators$not
    │   │   │       │   └── args[0]: true : @primitives$Bool
    │   │   │       └── args[1] > block[0] > abort: named #106 : @primitives$String
    │   │   ├── body[38] > let:
    │   │   │   ├── local: side #108 : @primitives$String
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── callee: describe #115
    │   │   │       └── args[0]: .bottomRight : shapes$Corner
    │   │   ├── body[39] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #94
    │   │   │   └── args[0]: side #108 : @primitives$String
    │   │   ├── body[40] > let:
    │   │   │   ├── local: i #109 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 1 : @concepts$Int
    │   │   ├── body[41] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: to #93
    │   │   │   ├── args[0]: i #109 : @primitives$I64
    │   │   │   ├── args[1] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 3 : @concepts$Int
    │   │   │   └── args[2] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #94
    │   │   │       └── args[0] > call:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── callee: describe #115
    │   │   │           └── args[0]: .topLeft : shapes$Corner
    │   │   ├── body[42] > let:
    │   │   │   ├── local: double #111 : [@primitives$F64|@primitives$F64]
    │   │   │   └── value > lambda:
    │   │   │       ├── type: [@primitives$F64|@primitives$F64]
    │   │   │       ├── params[0]: value #110 : @primitives$F64
    │   │   │       └── body[0] > return > call:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── callee: @operators$multiply
    │   │   │           ├── args[0]: value #110 : @primitives$F64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[43] > let:
    │   │   │   ├── local: doubled #112 : @primitives$F64
    │   │   │   └── value > call_value:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: double #111 : [@primitives$F64|@primitives$F64]
    │   │   │       └── args[0]: half #78 : @primitives$F64
    │   │   ├── body[44] > let:
    │   │   │   ├── local: chain #113 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: if #90
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$Bool
    │   │   │       │   ├── callee: @operators$lessThan
    │   │   │       │   ├── args[0]: total #82 : @primitives$I64
    │   │   │       │   └── args[1] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 5 : @concepts$Int
    │   │   │       └── args[1] > block[0] > do > call:
    │   │   │           ├── type: @primitives$Unit
    │   │   │           ├── callee: say #94
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$String
    │   │   │               ├── ctor: @primitives$String
    │   │   │               └── args[0]: "small" : @concepts$String
    │   │   ├── body[45] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: elif #91
    │   │   │   ├── args[0]: chain #113 : @primitives$Bool
    │   │   │   ├── args[1] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$equal
    │   │   │   │   ├── args[0]: total #82 : @primitives$I64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 7 : @concepts$Int
    │   │   │   └── args[2] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #94
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── ctor: @primitives$String
    │   │   │           └── args[0]: "seven" : @concepts$String
    │   │   ├── body[46] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: else #92
    │   │   │   ├── args[0]: chain #113 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #94
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── ctor: @primitives$String
    │   │   │           └── args[0]: "large" : @concepts$String
    │   │   ├── body[47] > let:
    │   │   │   ├── local: drawn #114 : ^shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 5.0 : @concepts$Float
    │   │   ├── body[48] > let:
    │   │   │   ├── local: team #115 : ^app$Crew
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Crew
    │   │   │       ├── ctor: Crew #108
    │   │   │       ├── args[0]: drawn #114 : shapes$Shape
    │   │   │       └── args[1]: shape #74 : shapes$Shape
    │   │   ├── body[49] > let:
    │   │   │   ├── local: kept #116 : app$Crew
    │   │   │   └── value: team #115 : app$Crew
    │   │   ├── body[50] > let:
    │   │   │   ├── local: boxed #117 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #112 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[51] > let:
    │   │   │   ├── local: spelled #118 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #112 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[52] > let:
    │   │   │   ├── local: shelf #119 : app$Holder[@primitives$I64]
    │   │   │   └── value: boxed #117 : app$Holder[@primitives$I64]
    │   │   ├── body[53] > let:
    │   │   │   ├── local: relayedInt #120 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: relayed #113 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[54] > let:
    │   │   │   ├── local: relayedShape #121 : shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── callee: relayed #113 with T = shapes$Shape
    │   │   │       └── args[0] > case:
    │   │   │           ├── type: shapes$Shape
    │   │   │           ├── case: circle
    │   │   │           └── payload > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 6.0 : @concepts$Float
    │   │   ├── body[55] > let:
    │   │   │   ├── local: nothing #122 : app$Grain
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Grain
    │   │   │       ├── callee: zeroed #114 with T = app$Grain
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Grain
    │   │   │           ├── ctor: Grain #126
    │   │   │           └── args[0]: 7 : @concepts$Int
    │   │   ├── body[56] > let:
    │   │   │   ├── local: who #123 : @primitives$String
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "world" : @concepts$String
    │   │   ├── body[57] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #94
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String.escaped
    │   │   │       └── args[0] > text:
    │   │   │           ├── type: @concepts$String
    │   │   │           ├── pieces[0]: "hello "
    │   │   │           ├── pieces[1]: who #123 : @primitives$String
    │   │   │           └── pieces[2]: "\\n"
    │   │   └── body[58] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[94] > verb:
    │   │   ├── signature: T twice(T) #119
    │   │   └── body: checked per instance
    │   ├── decls[95] > verb:
    │   │   ├── signature: @primitives$I64 lowByte(@primitives$I64) #120
    │   │   ├── params[0]: value #124 : @primitives$I64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: @math$bitAnd
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── callee: @math$shiftRightLogical
    │   │       │   ├── args[0]: value #124 : @primitives$I64
    │   │       │   └── args[1] > construct:
    │   │       │       ├── type: @primitives$I64
    │   │       │       ├── ctor: @primitives$I64
    │   │       │       └── args[0]: 8 : @concepts$Int
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 255 : @concepts$Int
    │   ├── decls[96] > verb:
    │   │   ├── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #121
    │   │   ├── params[0]: a #125 : @primitives$F64
    │   │   ├── params[1]: b #126 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @math$sqrt
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @math$fma
    │   │           ├── args[0]: a #125 : @primitives$F64
    │   │           ├── args[1]: a #125 : @primitives$F64
    │   │           └── args[2] > call:
    │   │               ├── type: @primitives$F64
    │   │               ├── callee: @operators$multiply
    │   │               ├── args[0]: b #126 : @primitives$F64
    │   │               └── args[1]: b #126 : @primitives$F64
    │   ├── decls[97] > verb:
    │   │   ├── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #122
    │   │   ├── params[0]: y #127 : @primitives$F64
    │   │   ├── params[1]: x #128 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @math$atan2
    │   │       ├── args[0]: y #127 : @primitives$F64
    │   │       └── args[1]: x #128 : @primitives$F64
    │   ├── decls[98] > type:
    │   │   ├── name: Grain #125
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[99] > verb:
    │   │   ├── signature: Grain(@concepts$Int) #126
    │   │   ├── params[0]: value #129 : @concepts$Int
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Grain
    │   │       └── fields[0] > field:
    │   │           ├── name: count (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: value #129 : @concepts$Int
    │   ├── decls[100] > verb:
    │   │   ├── signature: Pair.zeros(T Zeroable) #127
    │   │   └── body: checked per instance
    │   ├── decls[101] > type:
    │   │   ├── name: Duo #128
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[102] > type:
    │   │   ├── name: Rack #129
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[103] > type:
    │   │   ├── name: Tally #130
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[104] > verb:
    │   │   ├── signature: Rack(T Type) #131
    │   │   └── body: checked per instance
    │   ├── decls[105] > verb:
    │   │   ├── signature: Tally(T Either, n @concepts$Int) #132
    │   │   └── body: checked per instance
    │   ├── decls[106] > verb:
    │   │   ├── signature: Tally(&T #Type, n @concepts$Int) #133
    │   │   └── body: checked per instance
    │   ├── decls[107] > type:
    │   │   ├── name: Grid #134
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[108] > verb:
    │   │   ├── signature: Grid(T Type, n @concepts$Int) #135
    │   │   └── body: checked per instance
    │   ├── decls[109] > verb:
    │   │   ├── signature: @primitives$Unit racks() #136
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: ints #130 : app$Rack[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Rack[@primitives$I64]
    │   │   │       ├── ctor: Rack #131 with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: duos #131 : @primitives$ListRef[^app$Duo[@primitives$F64]]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Duo[@primitives$F64]]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$F64]
    │   │   │       └── args[0]: type ^app$Duo[@primitives$F64] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: pointed #132 : app$Tally[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[&shapes$Shape, 2]
    │   │   │       ├── ctor: Tally #133 with T = shapes$Shape, n = 2
    │   │   │       ├── args[0]: type &shapes$Shape : Type
    │   │   │       └── args[1]: 2 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: paired #133 : app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │       ├── ctor: Tally #132 with T = app$Duo[&shapes$Shape], n = 3
    │   │   │       ├── args[0]: type app$Duo[&shapes$Shape] : Type
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: grid #134 : app$Grid[@primitives$I64, 4]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grid[@primitives$I64, 4]
    │   │   │       ├── ctor: Grid #135 with T = @primitives$I64, n = 4
    │   │   │       ├── args[0]: type @primitives$I64 : Type
    │   │   │       └── args[1]: 4 : @concepts$Int
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #135 : app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │       ├── ctor: Tally #132 with T = [@primitives$I64|@primitives$F64], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: failing #136 : app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │       ├── ctor: Tally #132 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[110] > verb:
    │   │   ├── signature: ^@primitives$ListRef[T] emptyOf(T Type) #137
    │   │   └── body: checked per instance
    │   ├── decls[111] > verb:
    │   │   ├── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #138
    │   │   └── body: checked per instance
    │   ├── decls[112] > verb:
    │   │   ├── signature: T zeroOf(T Zeroable) #139
    │   │   └── body: checked per instance
    │   ├── decls[113] > verb:
    │   │   ├── signature: @primitives$I64 sized(this @primitives$I64, T Either) #140
    │   │   └── body: checked per instance
    │   ├── decls[114] > verb:
    │   │   ├── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #141
    │   │   └── body: checked per instance
    │   ├── decls[115] > verb:
    │   │   ├── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #142
    │   │   └── body: checked per instance
    │   ├── decls[116] > verb:
    │   │   ├── signature: T unusedZero(T Zeroable) #143
    │   │   └── body: checked per instance
    │   ├── decls[117] > verb:
    │   │   ├── signature: @primitives$Unit takers() #144
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: duos #137 : ^@primitives$ListRef[^app$Duo[@primitives$I64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[^app$Duo[@primitives$I64]]
    │   │   │       ├── callee: emptyOf #138 with T = app$Duo[@primitives$I64]
    │   │   │       └── args[0]: type ^app$Duo[@primitives$I64] : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: pointed #138 : ^@primitives$ListRef[^app$Duo[&shapes$Shape]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[^app$Duo[&shapes$Shape]]
    │   │   │       ├── callee: emptyOf #138 with T = app$Duo[&shapes$Shape]
    │   │   │       └── args[0]: type ^app$Duo[&shapes$Shape] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: shapes #139 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #141 with T = shapes$Shape
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 2 : @concepts$Int
    │   │   │       └── args[1]: type &shapes$Shape : Type
    │   │   ├── body[3] > let:
    │   │   │   ├── local: bumped #140 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 0 : @concepts$Int
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: bump #142 with T = app$Duo[@primitives$I64]
    │   │   │   ├── args[0]: bumped #140 : @primitives$I64
    │   │   │   └── args[1]: type app$Duo[@primitives$I64] : Type
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #141 : ^@primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │       ├── callee: emptyOf #137 with T = [@primitives$I64|@primitives$F64]
    │   │   │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   ├── body[6] > let:
    │   │   │   ├── local: zero #142 : app$Grain
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Grain
    │   │   │       ├── callee: zeroOf #139 with T = app$Grain
    │   │   │       └── args[0]: type app$Grain : Type
    │   │   ├── body[7] > let:
    │   │   │   ├── local: read #143 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #140 with T = app$Duo[@primitives$F64]
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 3 : @concepts$Int
    │   │   │       └── args[1]: type app$Duo[@primitives$F64] : Type
    │   │   └── body[8] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[118] > type:
    │   │   ├── name: Steps #145
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[119] > verb:
    │   │   ├── signature: Steps() #146
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Steps
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[120] > verb:
    │   │   ├── signature: @primitives$Unit drives() #147
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: s #144 : app$Steps
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Steps
    │   │   │       ├── ctor: Steps #146
    │   │   │       └── args:
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: drive #346 with S = app$Steps
    │   │   │   ├── args[0]: s #144 : app$Steps
    │   │   │   └── args[1] > lambda:
    │   │   │       ├── type: [@primitives$Bool|this app$Steps] mut
    │   │   │       ├── params[0]: this #145 : app$Steps
    │   │   │       ├── body[0] > assign:
    │   │   │       │   ├── target > field:
    │   │   │       │   │   ├── type: @primitives$I64
    │   │   │       │   │   ├── target: this #145 : app$Steps
    │   │   │       │   │   └── field: n (slot 0)
    │   │   │       │   └── value > call:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── callee: @operators$add
    │   │   │       │       ├── args[0] > field:
    │   │   │       │       │   ├── type: @primitives$I64
    │   │   │       │       │   ├── target: this #145 : app$Steps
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
    │   │   │           │   ├── target: this #145 : app$Steps
    │   │   │           │   └── field: n (slot 0)
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$register with S = app$Steps, R = @primitives$Bool
    │   │   │   ├── args[0]: s #144 : app$Steps
    │   │   │   ├── args[1] > construct:
    │   │   │   │   ├── type: @primitives$EventSource
    │   │   │   │   ├── ctor: @primitives$EventSource.every
    │   │   │   │   └── args[0] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 1000 : @concepts$Int
    │   │   │   ├── args[2] > lambda:
    │   │   │   │   ├── type: [@primitives$Bool|this app$Steps] mut
    │   │   │   │   ├── params[0]: this #146 : app$Steps
    │   │   │   │   └── body[0] > return: false : @primitives$Bool
    │   │   │   └── args[3] > lambda:
    │   │   │       ├── type: [@primitives$Bool|@primitives$Bool]
    │   │   │       ├── params[0]: result #147 : @primitives$Bool
    │   │   │       └── body[0] > return: result #147 : @primitives$Bool
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[121] > verb:
    │   │   ├── signature: @primitives$I64 spin(T Type, @primitives$I64) #148
    │   │   └── body: checked per instance
    │   ├── decls[122] > verb:
    │   │   ├── signature: @primitives$I64 spun() #149
    │   │   ├── params:
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: spin #148 with T = @primitives$I64
    │   │       ├── args[0]: type @primitives$I64 : Type
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 3 : @concepts$Int
    │   ├── decls[123] > type:
    │   │   ├── name: Saddlebag #150
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: items : @primitives$List[T]
    │   ├── decls[124] > subscript:
    │   │   ├── signature: (this app$Saddlebag[T])[@primitives$I64] #151
    │   │   └── body: checked per instance
    │   ├── decls[125] > verb:
    │   │   ├── signature: @primitives$Unit tuckIn(this app$Saddlebag[T], T) mut #152
    │   │   └── body: checked per instance
    │   ├── decls[126] > verb:
    │   │   ├── signature: T saddled(this app$Saddlebag[T]) #153
    │   │   └── body: checked per instance
    │   ├── decls[127] > verb:
    │   │   ├── signature: @primitives$Unit retuck(this app$Saddlebag[T]) mut #154
    │   │   └── body: checked per instance
    │   ├── decls[128] > type:
    │   │   ├── name: Mark #155
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[129] > verb:
    │   │   ├── signature: Mark(@primitives$I64) #156
    │   │   ├── params[0]: n #148 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Mark
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value: n #148 : @primitives$I64
    │   ├── decls[130] > verb:
    │   │   ├── signature: @primitives$I64 markOf(T) #157
    │   │   └── body: checked per instance
    │   ├── decls[131] > verb:
    │   │   ├── signature: @primitives$I64 keptOf(&T) #158
    │   │   └── body: checked per instance
    │   ├── decls[132] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(T Either) #159
    │   │   └── body: checked per instance
    │   ├── decls[133] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(^T #Type) #160
    │   │   └── body: checked per instance
    │   ├── decls[134] > verb:
    │   │   ├── signature: @primitives$I64 modeNamed(&T #Type) #161
    │   │   └── body: checked per instance
    │   ├── decls[135] > verb:
    │   │   ├── signature: @primitives$I64 sided(T, U) #162
    │   │   └── body: checked per instance
    │   ├── decls[136] > verb:
    │   │   ├── signature: @primitives$I64 sided(U, T) #163
    │   │   └── body: checked per instance
    │   ├── decls[137] > verb:
    │   │   ├── signature: @primitives$I64 storedBy(T) #164
    │   │   └── body: checked per instance
    │   ├── decls[138] > verb:
    │   │   ├── signature: @primitives$I64 storedBy(^T) #165
    │   │   └── body: checked per instance
    │   ├── decls[139] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #166
    │   │   └── body: checked per instance
    │   ├── decls[140] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #167
    │   │   └── body: checked per instance
    │   ├── decls[141] > verb:
    │   │   ├── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #168
    │   │   └── body: checked per instance
    │   ├── decls[142] > verb:
    │   │   ├── signature: @primitives$Unit modes() #169
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: mark #149 : app$Mark
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Mark
    │   │   │       ├── ctor: Mark #156
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: held #150 : &app$Mark
    │   │   │   └── value: mark #149 : app$Mark
    │   │   ├── body[2] > let:
    │   │   │   ├── local: byOwner #151 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: markOf #157 with T = app$Mark
    │   │   │       └── args[0]: mark #149 : app$Mark
    │   │   ├── body[3] > let:
    │   │   │   ├── local: byRef #152 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: markOf #157 with T = app$Mark
    │   │   │       └── args[0]: held #150 : &app$Mark
    │   │   ├── body[4] > let:
    │   │   │   ├── local: kept #153 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: keptOf #158 with T = app$Mark
    │   │   │       └── args[0]: held #150 : &app$Mark
    │   │   ├── body[5] > let:
    │   │   │   ├── local: plain #154 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #159 with T = app$Mark
    │   │   │       └── args[0]: type app$Mark : Type
    │   │   ├── body[6] > let:
    │   │   │   ├── local: roaming #155 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #160 with T = app$Mark
    │   │   │       └── args[0]: type ^app$Mark : Type
    │   │   ├── body[7] > let:
    │   │   │   ├── local: lent #156 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: modeNamed #161 with T = app$Mark
    │   │   │       └── args[0]: type &app$Mark : Type
    │   │   ├── body[8] > let:
    │   │   │   ├── local: value #157 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: storedBy #164 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[9] > let:
    │   │   │   ├── local: owner #158 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: storedBy #165 with T = app$Mark
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Mark
    │   │   │           ├── ctor: Mark #156
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[10] > let:
    │   │   │   ├── local: marks #159 : @primitives$ListRef[^app$Mark]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Mark]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Mark
    │   │   │       └── args[0]: type ^app$Mark : Type
    │   │   ├── body[11] > let:
    │   │   │   ├── local: refs #160 : @primitives$ListRef[&app$Mark]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[&app$Mark]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Mark
    │   │   │       └── args[0]: type &app$Mark : Type
    │   │   ├── body[12] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Mark
    │   │   │   ├── args[0]: refs #160 : @primitives$ListRef[&app$Mark]
    │   │   │   └── args[1]: mark #149 : app$Mark
    │   │   ├── body[13] > let:
    │   │   │   ├── local: owners #161 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: listed #167 with T = app$Mark
    │   │   │       └── args[0]: marks #159 : @primitives$ListRef[^app$Mark]
    │   │   ├── body[14] > let:
    │   │   │   ├── local: pointers #162 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: listed #168 with T = app$Mark
    │   │   │       └── args[0]: refs #160 : @primitives$ListRef[&app$Mark]
    │   │   ├── body[15] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$run with T = app$Mark
    │   │   │   ├── args[0]: mark #149 : app$Mark
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: seen #163 : app$Mark
    │   │   │       └── body[0] > let:
    │   │   │           ├── local: n #164 : @primitives$I64
    │   │   │           └── value > field:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── target: seen #163 : app$Mark
    │   │   │               └── field: n (slot 0)
    │   │   ├── body[16] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$run with T = app$Mark
    │   │   │   ├── args[0]: held #150 : &app$Mark
    │   │   │   └── args[1] > block:
    │   │   │       ├── binder: again #165 : &app$Mark
    │   │   │       └── body[0] > let:
    │   │   │           ├── local: stays #166 : &app$Mark
    │   │   │           └── value: again #165 : &app$Mark
    │   │   └── body[17] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[143] > type:
    │   │   ├── name: Arrow #170
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[144] > verb:
    │   │   ├── signature: Arrow(@primitives$I64) #171
    │   │   ├── params[0]: tip #167 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Arrow
    │   │       └── fields[0] > field:
    │   │           ├── name: tip (slot 0)
    │   │           └── value: tip #167 : @primitives$I64
    │   ├── decls[145] > type:
    │   │   ├── name: Armory #172
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[146] > verb:
    │   │   ├── signature: Armory(^T #Type) #173
    │   │   └── body: checked per instance
    │   ├── decls[147] > verb:
    │   │   ├── signature: Armory(&T #Type) #174
    │   │   └── body: checked per instance
    │   ├── decls[148] > alias:
    │   │   ├── name: Stocked #175
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[149] > alias:
    │   │   ├── name: Lent #176
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[150] > type:
    │   │   ├── name: Vault #177
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[151] > type:
    │   │   ├── name: Quiver #178
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[152] > verb:
    │   │   ├── signature: Quiver() #179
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
    │   │                   │   ├── ctor: Arrow #171
    │   │                   │   └── args[0] > construct:
    │   │                   │       ├── type: @primitives$I64
    │   │                   │       ├── ctor: @primitives$I64
    │   │                   │       └── args[0]: 1 : @concepts$Int
    │   │                   └── items[1] > construct:
    │   │                       ├── type: app$Arrow
    │   │                       ├── ctor: Arrow #171
    │   │                       └── args[0] > construct:
    │   │                           ├── type: @primitives$I64
    │   │                           ├── ctor: @primitives$I64
    │   │                           └── args[0]: 2 : @concepts$Int
    │   ├── decls[153] > type:
    │   │   ├── name: Sheath #180
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[154] > type:
    │   │   ├── name: Pin #181
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[155] > alias:
    │   │   ├── name: Lending #182
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[156] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #183
    │   │   └── body: checked per instance
    │   ├── decls[157] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #184
    │   │   └── body: checked per instance
    │   ├── decls[158] > verb:
    │   │   ├── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #185
    │   │   └── body: checked per instance
    │   ├── decls[159] > verb:
    │   │   ├── signature: @primitives$Unit ownerLists() #186
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: kept #168 : app$Armory[app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Armory[app$Arrow]
    │   │   │       ├── ctor: Armory #173 with T = app$Arrow
    │   │   │       └── args[0]: type ^app$Arrow : Type
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0] > field:
    │   │   │   │   ├── type: @primitives$ListRef[^app$Arrow]
    │   │   │   │   ├── target: kept #168 : app$Armory[app$Arrow]
    │   │   │   │   └── field: racks (slot 0)
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #171
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 3 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: first #169 : app$Arrow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #171
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 6 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: lent #170 : app$Armory[&app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Armory[&app$Arrow]
    │   │   │       ├── ctor: Armory #174 with T = app$Arrow
    │   │   │       └── args[0]: type &app$Arrow : Type
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0] > field:
    │   │   │   │   ├── type: @primitives$ListRef[&app$Arrow]
    │   │   │   │   ├── target: lent #170 : app$Armory[&app$Arrow]
    │   │   │   │   └── field: racks (slot 0)
    │   │   │   └── args[1]: first #169 : app$Arrow
    │   │   ├── body[5] > let:
    │   │   │   ├── local: values #171 : @primitives$ListRef[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[@primitives$I64]
    │   │   │       ├── ctor: @primitives$ListRef with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = @primitives$I64
    │   │   │   ├── args[0]: values #171 : @primitives$ListRef[@primitives$I64]
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 4 : @concepts$Int
    │   │   ├── body[7] > let:
    │   │   │   ├── local: owned #172 : @primitives$ListRef[^app$Arrow]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[^app$Arrow]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Arrow
    │   │   │       └── args[0]: type ^app$Arrow : Type
    │   │   ├── body[8] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @primitives$push with T = app$Arrow
    │   │   │   ├── args[0]: owned #172 : @primitives$ListRef[^app$Arrow]
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── ctor: Arrow #171
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[9] > let:
    │   │   │   ├── local: taken #173 : ^app$Arrow
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Arrow
    │   │   │       ├── callee: @primitives$remove with T = app$Arrow
    │   │   │       ├── args[0]: owned #172 : @primitives$ListRef[^app$Arrow]
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[10] > let:
    │   │   │   ├── local: total #174 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: @operators$add
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── callee: tallied #183 with T = @primitives$I64
    │   │   │       │   └── args[0]: values #171 : @primitives$ListRef[@primitives$I64]
    │   │   │       └── args[1] > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0] > call:
    │   │   │           │   ├── type: @primitives$I64
    │   │   │           │   ├── callee: tallied #184 with T = app$Arrow
    │   │   │           │   └── args[0] > field:
    │   │   │           │       ├── type: @primitives$ListRef[^app$Arrow]
    │   │   │           │       ├── target: kept #168 : app$Armory[app$Arrow]
    │   │   │           │       └── field: racks (slot 0)
    │   │   │           └── args[1] > call:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── callee: tallied #185 with T = app$Arrow
    │   │   │               └── args[0] > field:
    │   │   │                   ├── type: @primitives$ListRef[&app$Arrow]
    │   │   │                   ├── target: lent #170 : app$Armory[&app$Arrow]
    │   │   │                   └── field: racks (slot 0)
    │   │   ├── body[11] > let:
    │   │   │   ├── local: quiver #175 : app$Quiver
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Quiver
    │   │   │       ├── ctor: Quiver #179
    │   │   │       └── args:
    │   │   └── body[12] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[160] > type:
    │   │   ├── name: Bow #189
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[161] > verb:
    │   │   ├── signature: Bow() #190
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Bow
    │   │       └── fields[0] > field:
    │   │           ├── name: _arrows (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 3 : @concepts$Int
    │   ├── decls[162] > verb:
    │   │   ├── signature: @primitives$Unit fire(this app$Bow) mut #191
    │   │   ├── params[0]: this #176 : app$Bow
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── target: this #176 : app$Bow
    │   │   │   │   └── field: _arrows (slot 0)
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 2 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[163] > verb:
    │   │   ├── signature: @primitives$Unit volley(this T) mut #192
    │   │   └── body: checked per instance
    │   ├── decls[164] > type:
    │   │   ├── name: Gunrack #193
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[165] > alias:
    │   │   ├── name: Arrayed #194
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[166] > alias:
    │   │   ├── name: Pointed #195
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[167] > type:
    │   │   ├── name: Scoreboard #199
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[168] > verb:
    │   │   ├── signature: Scoreboard() #200
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Scoreboard
    │   │       └── fields[0] > field:
    │   │           ├── name: count (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[169] > verb:
    │   │   ├── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #201
    │   │   ├── params[0]: left #177 : app$Scoreboard
    │   │   ├── params[1]: right #178 : app$Scoreboard
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Scoreboard
    │   │       ├── ctor: Scoreboard #200
    │   │       └── args:
    │   ├── decls[170] > verb:
    │   │   ├── signature: T merged(T) #202
    │   │   └── body: checked per instance
    │   ├── decls[171] > verb:
    │   │   ├── signature: @primitives$Unit salvo(this T) mut #204
    │   │   └── body: checked per instance
    │   ├── decls[172] > type:
    │   │   ├── name: Medal #207
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[173] > verb:
    │   │   ├── signature: Medal(T) #208
    │   │   └── body: checked per instance
    │   ├── decls[174] > verb:
    │   │   ├── signature: @primitives$Unit shine(this app$Medal[T]) #209
    │   │   └── body: checked per instance
    │   ├── decls[175] > verb:
    │   │   ├── signature: @primitives$Unit buffed(T) #210
    │   │   └── body: checked per instance
    │   ├── decls[176] > type:
    │   │   ├── name: Stag #215
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[177] > verb:
    │   │   ├── signature: Stag() #216
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Stag
    │   │       └── fields[0] > field:
    │   │           ├── name: _tines (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 8 : @concepts$Int
    │   ├── decls[178] > verb:
    │   │   ├── signature: @primitives$Unit spotted(this app$Stag) #217
    │   │   ├── params[0]: this #179 : app$Stag
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[179] > type:
    │   │   ├── name: Longbow #218
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[180] > verb:
    │   │   ├── signature: Longbow() #219
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Longbow
    │   │       └── fields[0] > field:
    │   │           ├── name: _draw (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[181] > verb:
    │   │   ├── signature: @primitives$Unit hunt(this app$Longbow, U) #220
    │   │   └── body: checked per instance
    │   ├── decls[182] > verb:
    │   │   ├── signature: @primitives$Unit volleyAt(this T, U) #221
    │   │   └── body: checked per instance
    │   ├── decls[183] > type:
    │   │   ├── name: Javelin #223
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[184] > verb:
    │   │   ├── signature: Javelin() #224
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Javelin
    │   │       └── fields[0] > field:
    │   │           ├── name: _tips (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[185] > verb:
    │   │   ├── signature: @primitives$Unit hunt(this app$Javelin, U) #225
    │   │   └── body: checked per instance
    │   ├── decls[186] > type:
    │   │   ├── name: Ruler #228
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[187] > verb:
    │   │   ├── signature: Ruler() #229
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Ruler
    │   │       └── fields[0] > field:
    │   │           ├── name: _marks (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[188] > verb:
    │   │   ├── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #230
    │   │   └── body: checked per instance
    │   ├── decls[189] > verb:
    │   │   ├── signature: @primitives$Unit measured(T) #231
    │   │   └── body: checked per instance
    │   ├── decls[190] > type:
    │   │   ├── name: Counted #234
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[191] > verb:
    │   │   ├── signature: Counted(@concepts$Int) #235
    │   │   ├── params[0]: value #180 : @concepts$Int
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Counted
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: value #180 : @concepts$Int
    │   ├── decls[192] > verb:
    │   │   ├── signature: T fromZero(T FromLiteral) #236
    │   │   └── body: checked per instance
    │   ├── decls[193] > type:
    │   │   ├── name: Inn #239
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[194] > verb:
    │   │   ├── signature: Inn() #240
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Inn
    │   │       └── fields[0] > field:
    │   │           ├── name: rooms (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 3 : @concepts$Int
    │   ├── decls[195] > verb:
    │   │   ├── signature: @primitives$Unit host(this app$Inn, U Type) #241
    │   │   └── body: checked per instance
    │   ├── decls[196] > verb:
    │   │   ├── signature: @primitives$Unit lodged(T) #242
    │   │   └── body: checked per instance
    │   ├── decls[197] > verb:
    │   │   ├── signature: Inn.cap() #245
    │   │   ├── params:
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 9 : @concepts$Int
    │   ├── decls[198] > verb:
    │   │   ├── signature: @primitives$I64 capOf(T Capped) #246
    │   │   └── body: checked per instance
    │   ├── decls[199] > type:
    │   │   ├── name: Saber #255
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[200] > verb:
    │   │   ├── signature: Saber() #256
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Saber
    │   │       └── fields[0] > field:
    │   │           ├── name: edge (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[201] > verb:
    │   │   ├── signature: @primitives$Unit cut(this app$Saber, U) #257
    │   │   └── body: checked per instance
    │   ├── decls[202] > verb:
    │   │   ├── signature: @primitives$Unit slashed(T) #258
    │   │   └── body: checked per instance
    │   ├── decls[203] > verb:
    │   │   ├── signature: @primitives$Unit buffedUp(T) #266
    │   │   └── body: checked per instance
    │   ├── decls[204] > verb:
    │   │   ├── signature: @primitives$Unit glazed(T) #267
    │   │   └── body: checked per instance
    │   ├── decls[205] > verb:
    │   │   ├── signature: @primitives$Unit varnished(T) #270
    │   │   └── body: checked per instance
    │   ├── decls[206] > type:
    │   │   ├── name: Brooch #271
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[207] > verb:
    │   │   ├── signature: Brooch() #272
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Brooch
    │   │       └── fields[0] > field:
    │   │           ├── name: shine (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[208] > verb:
    │   │   ├── signature: @primitives$Unit burnish(this app$Brooch) #273
    │   │   ├── params[0]: this #181 : app$Brooch
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[209] > verb:
    │   │   ├── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #274
    │   │   ├── params[0]: this #182 : app$Brooch
    │   │   ├── params[1]: n #183 : @primitives$I64
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[210] > verb:
    │   │   ├── signature: @primitives$Unit combed(T) #279
    │   │   └── body: checked per instance
    │   ├── decls[211] > verb:
    │   │   ├── signature: @primitives$Unit grained(T) #280
    │   │   └── body: checked per instance
    │   ├── decls[212] > verb:
    │   │   ├── signature: @primitives$I64 tracking(T) #286
    │   │   └── body: checked per instance
    │   ├── decls[213] > verb:
    │   │   ├── signature: @primitives$I64 volleying(T) #287
    │   │   └── body: checked per instance
    │   ├── decls[214] > type:
    │   │   ├── name: Plank #288
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[215] > verb:
    │   │   ├── signature: Plank() #289
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Plank
    │   │       └── fields[0] > field:
    │   │           ├── name: length (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 1 : @concepts$Int
    │   ├── decls[216] > verb:
    │   │   ├── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #290
    │   │   ├── params[0]: this #184 : app$Plank
    │   │   ├── params[1]: grit #185 : @primitives$I64
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[217] > verb:
    │   │   ├── signature: Inn.vacancy() #291
    │   │   ├── params:
    │   │   └── body[0] > abort > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 0 : @concepts$Int
    │   ├── decls[218] > type:
    │   │   ├── name: Larder #296
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[219] > verb:
    │   │   ├── signature: Larder() #297
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Larder
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[220] > verb:
    │   │   ├── signature: @primitives$Unit restockFrom(this app$Larder, U Shelving, U.Item) #298
    │   │   └── body: checked per instance
    │   ├── decls[221] > verb:
    │   │   ├── signature: @primitives$Unit stockedUp(T) #299
    │   │   └── body: checked per instance
    │   ├── decls[222] > verb:
    │   │   ├── signature: @primitives$Unit armed() #300
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: bow #186 : app$Bow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Bow
    │   │   │       ├── ctor: Bow #190
    │   │   │       └── args:
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volley #192 with T = app$Bow
    │   │   │   └── args[0]: bow #186 : app$Bow
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: salvo #204 with T = app$Bow
    │   │   │   └── args[0]: bow #186 : app$Bow
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: app$Scoreboard
    │   │   │   ├── callee: merged #202 with T = app$Scoreboard
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Scoreboard
    │   │   │       ├── ctor: Scoreboard #200
    │   │   │       └── args:
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: buffed #210 with T = app$Medal[@primitives$I64]
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Medal[@primitives$I64]
    │   │   │       ├── ctor: Medal #208 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[5] > let:
    │   │   │   ├── local: longbow #187 : app$Longbow
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Longbow
    │   │   │       ├── ctor: Longbow #219
    │   │   │       └── args:
    │   │   ├── body[6] > let:
    │   │   │   ├── local: stag #188 : app$Stag
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Stag
    │   │   │       ├── ctor: Stag #216
    │   │   │       └── args:
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volleyAt #221 with T = app$Longbow, U = app$Stag
    │   │   │   ├── args[0]: longbow #187 : app$Longbow
    │   │   │   └── args[1]: stag #188 : app$Stag
    │   │   ├── body[8] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: volleyAt #221 with T = app$Javelin, U = app$Stag
    │   │   │   ├── args[0] > construct:
    │   │   │   │   ├── type: app$Javelin
    │   │   │   │   ├── ctor: Javelin #224
    │   │   │   │   └── args:
    │   │   │   └── args[1]: stag #188 : app$Stag
    │   │   ├── body[9] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: measured #231 with T = app$Ruler
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Ruler
    │   │   │       ├── ctor: Ruler #229
    │   │   │       └── args:
    │   │   ├── body[10] > let:
    │   │   │   ├── local: zeroCount #189 : app$Counted
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Counted
    │   │   │       ├── callee: fromZero #236 with T = app$Counted
    │   │   │       └── args[0]: type app$Counted : Type
    │   │   ├── body[11] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: lodged #242 with T = app$Inn
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Inn
    │   │   │       ├── ctor: Inn #240
    │   │   │       └── args:
    │   │   ├── body[12] > let:
    │   │   │   ├── local: innCap #190 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: capOf #246 with T = app$Inn
    │   │   │       └── args[0]: type app$Inn : Type
    │   │   ├── body[13] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: slashed #258 with T = app$Saber
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Saber
    │   │   │       ├── ctor: Saber #256
    │   │   │       └── args:
    │   │   ├── body[14] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: glazed #267 with T = app$Brooch
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Brooch
    │   │   │       ├── ctor: Brooch #272
    │   │   │       └── args:
    │   │   ├── body[15] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: varnished #270 with T = app$Brooch
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Brooch
    │   │   │       ├── ctor: Brooch #272
    │   │   │       └── args:
    │   │   ├── body[16] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: grained #280 with T = app$Plank
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Plank
    │   │   │       ├── ctor: Plank #289
    │   │   │       └── args:
    │   │   ├── body[17] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: stockedUp #299 with T = app$Larder
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: app$Larder
    │   │   │       ├── ctor: Larder #297
    │   │   │       └── args:
    │   │   ├── body[18] > let:
    │   │   │   ├── local: rooms #192 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: Inn.vacancy #291
    │   │   │       ├── args:
    │   │   │       └── handler:
    │   │   │           ├── binder: full #191 : @primitives$I64
    │   │   │           └── body[0] > resolve: full #191 : @primitives$I64
    │   │   └── body[19] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[223] > type:
    │   │   ├── name: Level #301
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[224] > verb:
    │   │   ├── signature: Level(@primitives$I64) #302
    │   │   ├── params[0]: value #193 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Level
    │   │       └── fields[0] > field:
    │   │           ├── name: value (slot 0)
    │   │           └── value: value #193 : @primitives$I64
    │   ├── decls[225] > type:
    │   │   ├── name: Knob #303
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[226] > verb:
    │   │   ├── signature: Knob(app$Level) #304
    │   │   ├── params[0]: level #194 : app$Level
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Knob
    │   │       └── fields[0] > field:
    │   │           ├── name: level (slot 0)
    │   │           └── value: level #194 : app$Level
    │   ├── decls[227] > verb:
    │   │   ├── signature: @primitives$I64 sense(&app$Knob) #305
    │   │   ├── params[0]: knob #195 : &app$Knob
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target: knob #195 : &app$Knob
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[228] > verb:
    │   │   ├── signature: @primitives$Unit turn(this app$Level) mut #306
    │   │   ├── params[0]: this #196 : app$Level
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── target: this #196 : app$Level
    │   │   │   │   └── field: value (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: @operators$add
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── target: this #196 : app$Level
    │   │   │       │   └── field: value (slot 0)
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[229] > verb:
    │   │   ├── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #307
    │   │   ├── params[0]: count #197 : @primitives$I64
    │   │   ├── params[1]: body #198 : @concepts$Block[@primitives$I64]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0]: count #197 : @primitives$I64
    │   │   │   └── args[1]: body #198 : @concepts$Block[@primitives$I64]
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[230] > verb:
    │   │   ├── signature: @primitives$Unit branched(@primitives$Bool) #308
    │   │   ├── params[0]: flag #199 : @primitives$Bool
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #200 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #304
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #201 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #304
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #202 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #304
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #203 : &app$Knob
    │   │   │   └── value: knob #200 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #204 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #305
    │   │   │           └── args[0]: view #203 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #205 : &app$Knob
    │   │   │   └── value: spare #201 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: flag #199 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > assign:
    │   │   │       ├── target: other #205 : &app$Knob
    │   │   │       └── value: third #202 : app$Knob
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #306
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #205 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[8] > assign:
    │   │   │   ├── target: other #205 : &app$Knob
    │   │   │   └── value: view #203 : &app$Knob
    │   │   ├── body[9] > assign:
    │   │   │   ├── target: other #205 : &app$Knob
    │   │   │   └── value: spare #201 : app$Knob
    │   │   ├── body[10] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #306
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #205 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[11] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[231] > verb:
    │   │   ├── signature: @primitives$Unit looped() #309
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #206 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #304
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #207 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #304
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #208 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #304
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #209 : &app$Knob
    │   │   │   └── value: knob #206 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #210 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #305
    │   │   │           └── args[0]: view #209 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #211 : &app$Knob
    │   │   │   └── value: spare #207 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #307
    │   │   │   ├── args[0] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 2 : @concepts$Int
    │   │   │   ├── args[1] > block[0] > do > call:
    │   │   │   │   ├── type: @primitives$Unit
    │   │   │   │   ├── callee: turn #306
    │   │   │   │   └── args[0] > field:
    │   │   │   │       ├── type: app$Level
    │   │   │   │       ├── target: other #211 : &app$Knob
    │   │   │   │       └── field: level (slot 0)
    │   │   │   └── args[1] > block[1] > assign:
    │   │   │       ├── target: other #211 : &app$Knob
    │   │   │       └── value: third #208 : app$Knob
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[232] > type:
    │   │   ├── name: Grip #310
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[233] > verb:
    │   │   ├── signature: Grip(&app$Knob) #311
    │   │   ├── params[0]: knob #212 : &app$Knob
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Grip
    │   │       └── fields[0] > field:
    │   │           ├── name: knob (slot 0)
    │   │           └── value: knob #212 : &app$Knob
    │   ├── decls[234] > verb:
    │   │   ├── signature: @primitives$Unit squeeze(this app$Grip) mut #312
    │   │   ├── params[0]: this #213 : app$Grip
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #306
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: this #213 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[235] > verb:
    │   │   ├── signature: @primitives$Unit gripped() #313
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #214 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #304
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #215 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #304
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #216 : &app$Knob
    │   │   │   └── value: knob #214 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: grip #217 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #311
    │   │   │       └── args[0]: spare #215 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #218 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #305
    │   │   │           └── args[0]: view #216 : &app$Knob
    │   │   ├── body[5] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #306
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: grip #217 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: squeeze #312
    │   │   │   └── args[0]: grip #217 : app$Grip
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[236] > verb:
    │   │   ├── signature: @primitives$I64 feel(app$Grip) #314
    │   │   ├── params[0]: grip #219 : app$Grip
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target > field:
    │   │       │   │   ├── type: &app$Knob
    │   │       │   │   ├── target: grip #219 : app$Grip
    │   │       │   │   └── field: knob (slot 0)
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[237] > verb:
    │   │   ├── signature: @primitives$Unit felt() #315
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #220 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #304
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #221 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #304
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: grip #222 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #311
    │   │   │       └── args[0]: spare #221 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #223 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: feel #314
    │   │   │           └── args[0]: grip #222 : app$Grip
    │   │   ├── body[4] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: app$Level
    │   │   │   │   ├── target: knob #220 : app$Knob
    │   │   │   │   └── field: level (slot 0)
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Level
    │   │   │       ├── ctor: Level #302
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[238] > type:
    │   │   ├── name: Dock #316
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[239] > verb:
    │   │   ├── signature: @primitives$I64 docked(&app$Dock) #317
    │   │   ├── params[0]: dock #224 : &app$Dock
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 1 : @concepts$Int
    │   ├── decls[240] > verb:
    │   │   ├── signature: @primitives$Unit bound() #318
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: dock #225 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: other #226 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #227 : &app$Dock
    │   │   │   └── value: dock #225 : app$Dock
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #228 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: docked #317
    │   │   │           └── args[0]: view #227 : &app$Dock
    │   │   ├── body[4] > let:
    │   │   │   ├── local: n #231 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: other #226 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #229 : app$Level <- full
    │   │   │       │   ├── body[0] > do > call:
    │   │   │       │   │   ├── type: @primitives$Unit
    │   │   │       │   │   ├── callee: turn #306
    │   │   │       │   │   └── args[0]: l #229 : app$Level
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #230 : @primitives$I64 <- empty
    │   │   │           └── body[0] > return: u #230 : @primitives$I64
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[241] > verb:
    │   │   ├── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #319
    │   │   ├── params[0]: this #232 : app$Knob
    │   │   ├── params[1]: other #233 : &app$Knob
    │   │   ├── body[0] > let:
    │   │   │   ├── local: seen #234 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #305
    │   │   │           └── args[0]: other #233 : &app$Knob
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #306
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: this #232 : app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[242] > verb:
    │   │   ├── signature: @primitives$Unit shared() #320
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #235 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #304
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #236 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #304
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: share #319
    │   │   │   ├── args[0]: knob #235 : app$Knob
    │   │   │   └── args[1]: spare #236 : app$Knob
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[243] > verb:
    │   │   ├── signature: @primitives$Unit arms() #321
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #237 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #304
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #238 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #304
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #302
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #239 : &app$Knob
    │   │   │   └── value: knob #237 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #240 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #305
    │   │   │           └── args[0]: view #239 : &app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: other #241 : &app$Knob
    │   │   │   └── value: spare #238 : app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: dock #242 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: empty
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 0 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: n #245 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: dock #242 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #243 : app$Level <- full
    │   │   │       │   ├── body[0] > assign:
    │   │   │       │   │   ├── target: other #241 : &app$Knob
    │   │   │       │   │   └── value: view #239 : &app$Knob
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #244 : @primitives$I64 <- empty
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: turn #306
    │   │   │           │   └── args[0] > field:
    │   │   │           │       ├── type: app$Level
    │   │   │           │       ├── target: other #241 : &app$Knob
    │   │   │           │       └── field: level (slot 0)
    │   │   │           └── body[1] > return: u #244 : @primitives$I64
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[244] > verb:
    │   │   ├── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #322
    │   │   ├── params[0]: n #246 : @primitives$I64
    │   │   └── body[0] > return: n #246 : @primitives$I64
    │   └── decls[245] > verb:
    │       ├── signature: @primitives$Unit settledFirst() #323
    │       ├── params:
    │       ├── body[0] > let:
    │       │   ├── local: knob #247 : app$Knob
    │       │   └── value > construct:
    │       │       ├── type: app$Knob
    │       │       ├── ctor: Knob #304
    │       │       └── args[0] > construct:
    │       │           ├── type: app$Level
    │       │           ├── ctor: Level #302
    │       │           └── args[0] > construct:
    │       │               ├── type: @primitives$I64
    │       │               ├── ctor: @primitives$I64
    │       │               └── args[0]: 1 : @concepts$Int
    │       ├── body[1] > let:
    │       │   ├── local: view #248 : &app$Knob
    │       │   └── value: knob #247 : app$Knob
    │       ├── body[2] > let:
    │       │   ├── local: halved #250 : @primitives$I64
    │       │   └── value > spawn:
    │       │       ├── type: @primitives$I64
    │       │       └── call > call:
    │       │           ├── type: @primitives$I64
    │       │           ├── callee: halving #322
    │       │           ├── args[0] > construct:
    │       │           │   ├── type: @primitives$I64
    │       │           │   ├── ctor: @primitives$I64
    │       │           │   └── args[0]: 4 : @concepts$Int
    │       │           └── handler:
    │       │               ├── binder: e #249 : @primitives$String
    │       │               ├── body[0] > assign:
    │       │               │   ├── target > field:
    │       │               │   │   ├── type: app$Level
    │       │               │   │   ├── target: knob #247 : app$Knob
    │       │               │   │   └── field: level (slot 0)
    │       │               │   └── value > construct:
    │       │               │       ├── type: app$Level
    │       │               │       ├── ctor: Level #302
    │       │               │       └── args[0] > construct:
    │       │               │           ├── type: @primitives$I64
    │       │               │           ├── ctor: @primitives$I64
    │       │               │           └── args[0]: 0 : @concepts$Int
    │       │               └── body[1] > resolve > construct:
    │       │                   ├── type: @primitives$I64
    │       │                   ├── ctor: @primitives$I64
    │       │                   └── args[0]: 0 : @concepts$Int
    │       ├── body[3] > let:
    │       │   ├── local: n #251 : @primitives$I64
    │       │   └── value: halved #250 : @primitives$I64
    │       ├── body[4] > let:
    │       │   ├── local: seen #252 : @primitives$I64
    │       │   └── value > spawn:
    │       │       ├── type: @primitives$I64
    │       │       └── call > call:
    │       │           ├── type: @primitives$I64
    │       │           ├── callee: sense #305
    │       │           └── args[0]: view #248 : &app$Knob
    │       └── body[5] > return > construct:
    │           ├── type: @primitives$Unit
    │           ├── ctor: @primitives$Unit
    │           └── args:
    ├── packages[1] > package:
    │   ├── name: shapes
    │   ├── decls[0] > alias:
    │   │   ├── name: Float #324
    │   │   └── target: @primitives$F64
    │   ├── decls[1] > alias:
    │   │   ├── name: Unit #325
    │   │   └── target: @primitives$Unit
    │   ├── decls[2] > alias:
    │   │   ├── name: String #326
    │   │   └── target: @primitives$String
    │   ├── decls[3] > type:
    │   │   ├── name: Vec2 #327
    │   │   ├── kind: value
    │   │   ├── struct[0]: x : @primitives$F64
    │   │   └── struct[1]: y : @primitives$F64
    │   ├── decls[4] > verb:
    │   │   ├── signature: Vec2(@primitives$F64, @primitives$F64) #328
    │   │   ├── params[0]: x #253 : @primitives$F64
    │   │   ├── params[1]: y #254 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #253 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #254 : @primitives$F64
    │   ├── decls[5] > verb:
    │   │   ├── signature: Vec2.zero() #329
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
    │   │   ├── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #330
    │   │   ├── params[0]: x #257 : @primitives$F64
    │   │   ├── params[1]: y #258 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #257 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #258 : @primitives$F64
    │   ├── decls[7] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #331
    │   │   ├── params[0]: left #259 : shapes$Vec2
    │   │   ├── params[1]: right #260 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #328
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$add
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: left #259 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: right #260 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #259 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #260 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[8] > verb:
    │   │   ├── signature: shapes$Vec2 ~(shapes$Vec2) #332
    │   │   ├── params[0]: value #261 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #328
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$negate
    │   │       │   └── args[0] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: value #261 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$negate
    │   │           └── args[0] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: value #261 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[9] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #333
    │   │   ├── params[0]: left #262 : shapes$Vec2
    │   │   ├── params[1]: right #263 : @concepts$Float
    │   │   └── body[0] > return > op:
    │   │       ├── type: shapes$Vec2
    │   │       ├── op: +
    │   │       ├── impl: + #331
    │   │       ├── left: left #262 : shapes$Vec2
    │   │       └── right > construct:
    │   │           ├── type: shapes$Vec2
    │   │           ├── ctor: Vec2 #336
    │   │           └── args[0]: right #263 : @concepts$Float
    │   ├── decls[10] > verb:
    │   │   ├── signature: @primitives$F64 length(this shapes$Vec2) #334
    │   │   ├── params[0]: this #264 : shapes$Vec2
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$multiply
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: this #264 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: this #264 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$multiply
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: this #264 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: this #264 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[11] > verb:
    │   │   ├── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #335
    │   │   ├── params[0]: this #265 : shapes$Vec2
    │   │   ├── params[1]: by #266 : @primitives$F64
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #265 : shapes$Vec2
    │   │   │   │   └── field: x (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #265 : shapes$Vec2
    │   │   │       │   └── field: x (slot 0)
    │   │   │       └── args[1]: by #266 : @primitives$F64
    │   │   ├── body[1] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #265 : shapes$Vec2
    │   │   │   │   └── field: y (slot 1)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #265 : shapes$Vec2
    │   │   │       │   └── field: y (slot 1)
    │   │   │       └── args[1]: by #266 : @primitives$F64
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[12] > verb:
    │   │   ├── signature: implicit Vec2(@concepts$Float) #336
    │   │   ├── params[0]: value #267 : @concepts$Float
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value > construct:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── ctor: @primitives$F64
    │   │       │       └── args[0]: value #267 : @concepts$Float
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: value #267 : @concepts$Float
    │   ├── decls[13] > type:
    │   │   ├── name: Shape #337
    │   │   ├── kind: reference
    │   │   ├── variant[0]: circle : @primitives$F64
    │   │   ├── variant[1]: square : @primitives$F64
    │   │   └── variant[2]: point : shapes$Vec2
    │   ├── decls[14] > type:
    │   │   ├── name: Corner #338
    │   │   ├── kind: value
    │   │   ├── enum[0]: topLeft
    │   │   ├── enum[1]: topRight
    │   │   ├── enum[2]: bottomLeft
    │   │   └── enum[3]: bottomRight
    │   ├── decls[15] > enum_map:
    │   │   ├── map: shapes$Corner.label #339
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
    │   │   ├── name: Meters #340
    │   │   ├── kind: value
    │   │   └── struct[0]: _value : @primitives$F64
    │   ├── decls[17] > verb:
    │   │   ├── signature: Meters(@primitives$F64) #341
    │   │   ├── params[0]: value #268 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Meters
    │   │       └── fields[0] > field:
    │   │           ├── name: _value (slot 0)
    │   │           └── value: value #268 : @primitives$F64
    │   ├── decls[18] > verb:
    │   │   ├── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #342
    │   │   ├── params[0]: left #269 : shapes$Meters
    │   │   ├── params[1]: right #270 : shapes$Meters
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Meters
    │   │       ├── ctor: Meters #341
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #269 : shapes$Meters
    │   │           │   └── field: _value (slot 0)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #270 : shapes$Meters
    │   │               └── field: _value (slot 0)
    │   ├── decls[19] > verb:
    │   │   ├── signature: @primitives$F64 inFeet(shapes$Meters) #343
    │   │   ├── params[0]: distance #271 : shapes$Meters
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$multiply
    │   │       ├── args[0] > field:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── target: distance #271 : shapes$Meters
    │   │       │   └── field: _value (slot 0)
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 3.28 : @concepts$Float
    │   ├── decls[20] > verb:
    │   │   ├── signature: @primitives$F64 _half(@primitives$F64) #344
    │   │   ├── params[0]: value #272 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$divide
    │   │       ├── args[0]: value #272 : @primitives$F64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 2.0 : @concepts$Float
    │   ├── decls[21] > verb:
    │   │   ├── signature: @primitives$F64 area(&shapes$Shape) #345
    │   │   ├── params[0]: shape #273 : &shapes$Shape
    │   │   └── body[0] > return > match:
    │   │       ├── type: @primitives$F64
    │   │       ├── scrutinees[0]: shape #273 : &shapes$Shape
    │   │       ├── arms[0] > arm:
    │   │       │   ├── patterns[0]: r #274 : @primitives$F64 <- circle
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: @operators$multiply
    │   │       │       ├── args[0]: r #274 : @primitives$F64
    │   │       │       └── args[1]: r #274 : @primitives$F64
    │   │       ├── arms[1] > arm:
    │   │       │   ├── patterns[0]: s #275 : @primitives$F64 <- square
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: _half #344
    │   │       │       └── args[0] > call:
    │   │       │           ├── type: @primitives$F64
    │   │       │           ├── callee: @operators$add
    │   │       │           ├── args[0]: s #275 : @primitives$F64
    │   │       │           └── args[1]: s #275 : @primitives$F64
    │   │       └── arms[2] > arm:
    │   │           ├── patterns[0]: point
    │   │           └── body[0] > return > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: 0.0 : @concepts$Float
    │   ├── decls[22] > verb:
    │   │   ├── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #346
    │   │   └── body: checked per instance
    │   └── decls[23] > verb:
    │       ├── signature: implicit @primitives$String(shapes$Vec2) #347
    │       ├── params[0]: v #276 : shapes$Vec2
    │       └── body[0] > return > construct:
    │           ├── type: @primitives$String
    │           ├── ctor: @primitives$String
    │           └── args[0]: "vec2" : @concepts$String
    ├── instances[0] > instance:
    │   ├── of: pitchOf #16 with T = app$Lute
    │   ├── params[0]: x #371 : app$Lute
    │   └── body[0] > return: Lute.pitch #14 : @primitives$I64
    ├── instances[1] > instance:
    │   ├── of: volleyed #33 with T = app$Yeoman
    │   ├── params[0]: a #366 : app$Yeoman
    │   ├── body[0] > let:
    │   │   ├── local: b #367 : app$Fletched
    │   │   └── value > call:
    │   │       ├── type: app$Fletched
    │   │       ├── callee: nocked #32
    │   │       └── args[0]: a #366 : app$Yeoman
    │   ├── body[1] > let:
    │   │   ├── local: n #368 : @primitives$I64
    │   │   └── value > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: sharpness #26
    │   │       └── args[0]: b #367 : app$Fletched
    │   └── body[2] > return: n #368 : @primitives$I64
    ├── instances[2] > instance:
    │   ├── of: Butt #35 with T = app$Yeoman
    │   ├── params[0]: a #370 : app$Yeoman
    │   └── body[0] > return > init:
    │       ├── type: app$Butt[app$Yeoman]
    │       ├── fields[0] > field:
    │       │   ├── name: bolt (slot 0)
    │       │   └── value > call:
    │       │       ├── type: app$Fletched
    │       │       ├── callee: nocked #32
    │       │       └── args[0]: a #370 : app$Yeoman
    │       └── fields[1] > field:
    │           ├── name: count (slot 1)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 1 : @concepts$Int
    ├── instances[3] > instance:
    │   ├── of: quivered #36 with T = app$Yeoman
    │   ├── params[0]: b #369 : app$Butt[app$Yeoman]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: sharpness #26
    │       └── args[0] > field:
    │           ├── type: app$Fletched
    │           ├── target: b #369 : app$Butt[app$Yeoman]
    │           └── field: bolt (slot 0)
    ├── instances[4] > instance:
    │   ├── of: each #58 with T = app$Lamp
    │   ├── params[0]: values #363 : &@primitives$ListRef[^app$Lamp]
    │   ├── params[1]: body #364 : @concepts$Block[app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = app$Lamp
    │   │   │   └── args[0]: values #363 : &@primitives$ListRef[^app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #365 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = app$Lamp
    │   │           │   ├── target: values #363 : &@primitives$ListRef[^app$Lamp]
    │   │           │   └── args[0]: position #365 : @primitives$I64
    │   │           └── args[1]: body #364 : @concepts$Block[app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[5] > instance:
    │   ├── of: each #59 with T = app$Lamp
    │   ├── params[0]: values #360 : &@primitives$ListRef[&app$Lamp]
    │   ├── params[1]: body #361 : @concepts$Block[&app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = app$Lamp
    │   │   │   └── args[0]: values #360 : &@primitives$ListRef[&app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #362 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: &app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = app$Lamp
    │   │           │   ├── target: values #360 : &@primitives$ListRef[&app$Lamp]
    │   │           │   └── args[0]: position #362 : @primitives$I64
    │   │           └── args[1]: body #361 : @concepts$Block[&app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[6] > instance:
    │   ├── of: Crate #70 with T = @primitives$I64
    │   ├── params[0]: held #352 : ^@primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Crate[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #352 : @primitives$I64
    ├── instances[7] > instance:
    │   ├── of: Crate #70 with T = app$Gauge
    │   ├── params[0]: held #359 : ^app$Gauge
    │   └── body[0] > return > init:
    │       ├── type: app$Crate[app$Gauge]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #359 : app$Gauge
    ├── instances[8] > instance:
    │   ├── of: Slot #72 with T = @primitives$I64
    │   ├── params[0]: held #356 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Slot[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #356 : @primitives$I64
    ├── instances[9] > instance:
    │   ├── of: Pointer #74 with T = app$Gauge
    │   ├── params[0]: at #354 : &app$Gauge
    │   └── body[0] > return > init:
    │       ├── type: app$Pointer[app$Gauge]
    │       └── fields[0] > field:
    │           ├── name: at (slot 0)
    │           └── value: at #354 : &app$Gauge
    ├── instances[10] > instance:
    │   ├── of: packed #75 with T = @primitives$I64
    │   ├── params[0]: held #357 : ^@primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[@primitives$I64]
    │       ├── ctor: Crate #70 with T = @primitives$I64
    │       └── args[0]: held #357 : @primitives$I64
    ├── instances[11] > instance:
    │   ├── of: packed #75 with T = app$Gauge
    │   ├── params[0]: held #358 : ^app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[app$Gauge]
    │       ├── ctor: Crate #70 with T = app$Gauge
    │       └── args[0]: held #358 : app$Gauge
    ├── instances[12] > instance:
    │   ├── of: slotted #76 with T = @primitives$I64
    │   ├── params[0]: held #355 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Slot[@primitives$I64]
    │       ├── ctor: Slot #72 with T = @primitives$I64
    │       └── args[0]: held #355 : @primitives$I64
    ├── instances[13] > instance:
    │   ├── of: touched #77 with T = app$Gauge
    │   ├── params[0]: at #353 : &app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[14] > instance:
    │   ├── of: widened #78 with T = @primitives$I64
    │   ├── params[0]: held #351 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: app$Crate[@primitives$I64]
    │       ├── ctor: Crate #70 with T = @primitives$I64
    │       └── args[0]: held #351 : @primitives$I64
    ├── instances[15] > instance:
    │   ├── of: forwarded #79 with T = app$Gauge
    │   ├── params[0]: at #350 : &app$Gauge
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: touched #77 with T = app$Gauge
    │       └── args[0]: at #350 : &app$Gauge
    ├── instances[16] > instance:
    │   ├── of: anywhere #80 with T = app$Gauge
    │   ├── params[0]: at #348 : &app$Gauge
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: counted #81 with T = app$Gauge
    │       └── args[0]: at #348 : &app$Gauge
    ├── instances[17] > instance:
    │   ├── of: counted #81 with T = app$Gauge
    │   ├── params[0]: x #349 : app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[18] > instance:
    │   ├── of: weighed #82 with S = @primitives$I64
    │   ├── params[0]: this #346 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[19] > instance:
    │   ├── of: weighed #82 with S = app$Gauge
    │   ├── params[0]: this #347 : app$Gauge
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[20] > instance:
    │   ├── of: pick #95 with T = @primitives$F64
    │   ├── params[0]: first #332 : @primitives$F64
    │   ├── params[1]: second #333 : @primitives$F64
    │   ├── params[2]: takeFirst #334 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #335 : @primitives$F64
    │   │   └── value: second #333 : @primitives$F64
    │   ├── body[1] > let:
    │   │   ├── local: ran #336 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #90
    │   │       ├── args[0]: takeFirst #334 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #335 : @primitives$F64
    │   │           └── value: first #332 : @primitives$F64
    │   └── body[2] > return: chosen #335 : @primitives$F64
    ├── instances[21] > instance:
    │   ├── of: pick #95 with T = @primitives$I64
    │   ├── params[0]: first #337 : @primitives$I64
    │   ├── params[1]: second #338 : @primitives$I64
    │   ├── params[2]: takeFirst #339 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #340 : @primitives$I64
    │   │   └── value: second #338 : @primitives$I64
    │   ├── body[1] > let:
    │   │   ├── local: ran #341 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #90
    │   │       ├── args[0]: takeFirst #339 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #340 : @primitives$I64
    │   │           └── value: first #337 : @primitives$I64
    │   └── body[2] > return: chosen #340 : @primitives$I64
    ├── instances[22] > instance:
    │   ├── of: Pair #97 with T = @primitives$F64
    │   ├── params[0]: left #342 : @primitives$F64
    │   ├── params[1]: right #343 : @primitives$F64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$F64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #342 : @primitives$F64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #343 : @primitives$F64
    ├── instances[23] > instance:
    │   ├── of: Pair #97 with T = @primitives$I64
    │   ├── params[0]: left #344 : @primitives$I64
    │   ├── params[1]: right #345 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$I64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #344 : @primitives$I64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #345 : @primitives$I64
    ├── instances[24] > instance:
    │   ├── of: leftHalf #98 with T = @primitives$F64
    │   ├── params[0]: pair #330 : app$Pair[@primitives$F64]
    │   └── body[0] > return > field:
    │       ├── type: @primitives$F64
    │       ├── target: pair #330 : app$Pair[@primitives$F64]
    │       └── field: left (slot 0)
    ├── instances[25] > instance:
    │   ├── of: leftHalf #98 with T = @primitives$I64
    │   ├── params[0]: pair #331 : app$Pair[@primitives$I64]
    │   └── body[0] > return > field:
    │       ├── type: @primitives$I64
    │       ├── target: pair #331 : app$Pair[@primitives$I64]
    │       └── field: left (slot 0)
    ├── instances[26] > instance:
    │   ├── of: elementCount #99 with T = @primitives$I64, n = 3
    │   ├── params[0]: values #329 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[27] > instance:
    │   ├── of: measured #100 with n = 3
    │   ├── params[0]: values #328 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[28] > instance:
    │   ├── of: relayed #101 with n = 3
    │   ├── params[0]: values #324 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: measured #100 with n = 3
    │       ├── args[0]: values #324 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: n = 3 : @concepts$Int
    ├── instances[29] > instance:
    │   ├── of: forwarded #102 with count = 3
    │   ├── params[0]: values #323 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: relayed #101 with n = 3
    │       ├── args[0]: values #323 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: count = 3 : @concepts$Int
    ├── instances[30] > instance:
    │   ├── of: sizedLike #103 with n = 3
    │   ├── params[0]: values #325 : @primitives$Array[@primitives$I64, 3]
    │   ├── body[0] > let:
    │   │   ├── local: measure #327 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │   └── value > lambda:
    │   │       ├── type: [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │       ├── params[0]: held #326 : @primitives$Array[@primitives$I64, 3]
    │   │       └── body[0] > return > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: n = 3 : @concepts$Int
    │   └── body[1] > return > call_value:
    │       ├── type: @primitives$I64
    │       ├── callee: measure #327 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │       └── args[0]: values #325 : @primitives$Array[@primitives$I64, 3]
    ├── instances[31] > instance:
    │   ├── of: Holder #112 with T = @primitives$I64
    │   ├── params[0]: item #322 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Holder[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: item (slot 0)
    │           └── value: item #322 : @primitives$I64
    ├── instances[32] > instance:
    │   ├── of: relayed #113 with T = @primitives$I64
    │   ├── params[0]: seed #320 : ^@primitives$I64
    │   ├── body[0] > let:
    │   │   ├── local: kept #321 : @primitives$I64
    │   │   └── value: seed #320 : @primitives$I64
    │   └── body[1] > return: kept #321 : @primitives$I64
    ├── instances[33] > instance:
    │   ├── of: relayed #113 with T = shapes$Shape
    │   ├── params[0]: seed #318 : ^shapes$Shape
    │   ├── body[0] > let:
    │   │   ├── local: kept #319 : ^shapes$Shape
    │   │   └── value: seed #318 : shapes$Shape
    │   └── body[1] > return: kept #319 : shapes$Shape
    ├── instances[34] > instance:
    │   ├── of: zeroed #114 with T = app$Grain
    │   ├── params[0]: like #316 : app$Grain
    │   ├── body[0] > let:
    │   │   ├── local: made #317 : app$Grain
    │   │   └── value > construct:
    │   │       ├── type: app$Grain
    │   │       ├── ctor: Grain #126
    │   │       └── args[0]: 0 : @concepts$Int
    │   └── body[1] > return: made #317 : app$Grain
    ├── instances[35] > instance:
    │   ├── of: Pair.zeros #127 with T = app$Grain
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[app$Grain]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value > construct:
    │       │       ├── type: app$Grain
    │       │       ├── ctor: Grain #126
    │       │       └── args[0]: 0 : @concepts$Int
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value > construct:
    │               ├── type: app$Grain
    │               ├── ctor: Grain #126
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[36] > instance:
    │   ├── of: Rack #131 with T = @primitives$I64
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Rack[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: duos (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[^app$Duo[@primitives$I64]]
    │               ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │               └── args[0]: type ^app$Duo[@primitives$I64] : Type
    ├── instances[37] > instance:
    │   ├── of: Tally #132 with T = @primitives$Array[@primitives$I64, 4], n = 4
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[@primitives$Array[@primitives$I64, 4], 4]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[38] > instance:
    │   ├── of: Tally #132 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[39] > instance:
    │   ├── of: Tally #132 with T = [@primitives$I64|@primitives$F64], n = 1
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[[@primitives$I64|@primitives$F64], 1]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[40] > instance:
    │   ├── of: Tally #132 with T = app$Duo[&shapes$Shape], n = 3
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[app$Duo[&shapes$Shape], 3]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[41] > instance:
    │   ├── of: Tally #133 with T = shapes$Shape, n = 2
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[&shapes$Shape, 2]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[42] > instance:
    │   ├── of: Grid #135 with T = @primitives$I64, n = 4
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Grid[@primitives$I64, 4]
    │       └── fields[0] > field:
    │           ├── name: rows (slot 0)
    │           └── value > construct:
    │               ├── type: app$Tally[@primitives$Array[@primitives$I64, 4], 4]
    │               ├── ctor: Tally #132 with T = @primitives$Array[@primitives$I64, 4], n = 4
    │               ├── args[0]: type @primitives$Array[@primitives$I64, 4] : Type
    │               └── args[1]: n = 4 : @concepts$Int
    ├── instances[43] > instance:
    │   ├── of: emptyOf #137 with T = [@primitives$I64|@primitives$F64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │       ├── ctor: @primitives$ListRef with T = [@primitives$I64|@primitives$F64]
    │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    ├── instances[44] > instance:
    │   ├── of: emptyOf #138 with T = app$Duo[&shapes$Shape]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[^app$Duo[&shapes$Shape]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[&shapes$Shape]
    │       └── args[0]: type ^app$Duo[&shapes$Shape] : Type
    ├── instances[45] > instance:
    │   ├── of: emptyOf #138 with T = app$Duo[@primitives$I64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[^app$Duo[@primitives$I64]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │       └── args[0]: type ^app$Duo[@primitives$I64] : Type
    ├── instances[46] > instance:
    │   ├── of: zeroOf #139 with T = app$Grain
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: app$Grain
    │       ├── ctor: Grain #126
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[47] > instance:
    │   ├── of: sized #140 with T = app$Duo[@primitives$F64]
    │   ├── params[0]: this #313 : @primitives$I64
    │   └── body[0] > return: this #313 : @primitives$I64
    ├── instances[48] > instance:
    │   ├── of: sized #141 with T = shapes$Shape
    │   ├── params[0]: this #315 : @primitives$I64
    │   └── body[0] > return: this #315 : @primitives$I64
    ├── instances[49] > instance:
    │   ├── of: bump #142 with T = app$Duo[@primitives$I64]
    │   ├── params[0]: this #314 : @primitives$I64
    │   ├── body[0] > assign:
    │   │   ├── target: this #314 : @primitives$I64
    │   │   └── value > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0]: this #314 : @primitives$I64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 1 : @concepts$Int
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[50] > instance:
    │   ├── of: spin #148 with T = @primitives$I64
    │   ├── params[0]: n #309 : @primitives$I64
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: spin #148 with T = @primitives$I64
    │       ├── args[0]: type @primitives$I64 : Type
    │       └── args[1]: n #309 : @primitives$I64
    ├── instances[51] > instance:
    │   ├── of: markOf #157 with T = app$Mark
    │   ├── params[0]: value #308 : app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[52] > instance:
    │   ├── of: keptOf #158 with T = app$Mark
    │   ├── params[0]: value #307 : &app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[53] > instance:
    │   ├── of: modeNamed #159 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[54] > instance:
    │   ├── of: modeNamed #160 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[55] > instance:
    │   ├── of: modeNamed #161 with T = app$Mark
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 3 : @concepts$Int
    ├── instances[56] > instance:
    │   ├── of: storedBy #164 with T = @primitives$I64
    │   ├── params[0]: value #306 : @primitives$I64
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 1 : @concepts$Int
    ├── instances[57] > instance:
    │   ├── of: storedBy #165 with T = app$Mark
    │   ├── params[0]: value #305 : ^app$Mark
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[58] > instance:
    │   ├── of: listed #167 with T = app$Mark
    │   ├── params[0]: values #304 : &@primitives$ListRef[^app$Mark]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 3 : @concepts$Int
    ├── instances[59] > instance:
    │   ├── of: listed #168 with T = app$Mark
    │   ├── params[0]: values #303 : &@primitives$ListRef[&app$Mark]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 2 : @concepts$Int
    ├── instances[60] > instance:
    │   ├── of: Armory #173 with T = app$Arrow
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Armory[app$Arrow]
    │       └── fields[0] > field:
    │           ├── name: racks (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[^app$Arrow]
    │               ├── ctor: @primitives$ListRef with T = app$Arrow
    │               └── args[0]: type ^app$Arrow : Type
    ├── instances[61] > instance:
    │   ├── of: Armory #174 with T = app$Arrow
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Armory[&app$Arrow]
    │       └── fields[0] > field:
    │           ├── name: racks (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[&app$Arrow]
    │               ├── ctor: @primitives$ListRef with T = app$Arrow
    │               └── args[0]: type &app$Arrow : Type
    ├── instances[62] > instance:
    │   ├── of: tallied #183 with T = @primitives$I64
    │   ├── params[0]: values #302 : &@primitives$ListRef[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = @primitives$I64
    │       └── args[0]: values #302 : &@primitives$ListRef[@primitives$I64]
    ├── instances[63] > instance:
    │   ├── of: tallied #184 with T = app$Arrow
    │   ├── params[0]: values #301 : &@primitives$ListRef[^app$Arrow]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = app$Arrow
    │       └── args[0]: values #301 : &@primitives$ListRef[^app$Arrow]
    ├── instances[64] > instance:
    │   ├── of: tallied #185 with T = app$Arrow
    │   ├── params[0]: values #300 : &@primitives$ListRef[&app$Arrow]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @primitives$size with T = app$Arrow
    │       └── args[0]: values #300 : &@primitives$ListRef[&app$Arrow]
    ├── instances[65] > instance:
    │   ├── of: volley #192 with T = app$Bow
    │   ├── params[0]: this #299 : app$Bow
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: fire #191
    │   │   └── args[0]: this #299 : app$Bow
    │   ├── body[1] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: fire #191
    │   │   └── args[0]: this #299 : app$Bow
    │   └── body[2] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[66] > instance:
    │   ├── of: merged #202 with T = app$Scoreboard
    │   ├── params[0]: x #297 : app$Scoreboard
    │   └── body[0] > return > op:
    │       ├── type: app$Scoreboard
    │       ├── op: +
    │       ├── impl: + #201
    │       ├── left: x #297 : app$Scoreboard
    │       └── right: x #297 : app$Scoreboard
    ├── instances[67] > instance:
    │   ├── of: salvo #204 with T = app$Bow
    │   ├── params[0]: this #298 : app$Bow
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: volley #192 with T = app$Bow
    │   │   └── args[0]: this #298 : app$Bow
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[68] > instance:
    │   ├── of: Medal #208 with T = @primitives$I64
    │   ├── params[0]: held #296 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Medal[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: held (slot 0)
    │           └── value: held #296 : @primitives$I64
    ├── instances[69] > instance:
    │   ├── of: shine #209 with T = @primitives$I64
    │   ├── params[0]: this #295 : app$Medal[@primitives$I64]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[70] > instance:
    │   ├── of: buffed #210 with T = app$Medal[@primitives$I64]
    │   ├── params[0]: x #294 : app$Medal[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: shine #209 with T = @primitives$I64
    │       └── args[0]: x #294 : app$Medal[@primitives$I64]
    ├── instances[71] > instance:
    │   ├── of: hunt #220 with U = app$Stag
    │   ├── params[0]: this #292 : app$Longbow
    │   ├── params[1]: target #293 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: spotted #217
    │       └── args[0]: target #293 : app$Stag
    ├── instances[72] > instance:
    │   ├── of: volleyAt #221 with T = app$Javelin, U = app$Stag
    │   ├── params[0]: this #286 : app$Javelin
    │   ├── params[1]: at #287 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: hunt #225 with U = app$Stag
    │       ├── args[0]: this #286 : app$Javelin
    │       └── args[1]: at #287 : app$Stag
    ├── instances[73] > instance:
    │   ├── of: volleyAt #221 with T = app$Longbow, U = app$Stag
    │   ├── params[0]: this #290 : app$Longbow
    │   ├── params[1]: at #291 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: hunt #220 with U = app$Stag
    │       ├── args[0]: this #290 : app$Longbow
    │       └── args[1]: at #291 : app$Stag
    ├── instances[74] > instance:
    │   ├── of: hunt #225 with U = app$Stag
    │   ├── params[0]: this #288 : app$Javelin
    │   ├── params[1]: target #289 : app$Stag
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: spotted #217
    │       └── args[0]: target #289 : app$Stag
    ├── instances[75] > instance:
    │   ├── of: measured #231 with T = app$Ruler
    │   ├── params[0]: x #285 : app$Ruler
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[76] > instance:
    │   ├── of: fromZero #236 with T = app$Counted
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: app$Counted
    │       ├── ctor: Counted #235
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[77] > instance:
    │   ├── of: lodged #242 with T = app$Inn
    │   ├── params[0]: x #284 : app$Inn
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[78] > instance:
    │   ├── of: capOf #246 with T = app$Inn
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: Inn.cap #245
    │       └── args:
    ├── instances[79] > instance:
    │   ├── of: slashed #258 with T = app$Saber
    │   ├── params[0]: b #283 : app$Saber
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[80] > instance:
    │   ├── of: buffedUp #266 with T = app$Brooch
    │   ├── params[0]: x #282 : app$Brooch
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[81] > instance:
    │   ├── of: glazed #267 with T = app$Brooch
    │   ├── params[0]: x #281 : app$Brooch
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: burnish #273
    │   │   └── args[0]: x #281 : app$Brooch
    │   ├── body[1] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: rub #274
    │   │   ├── args[0]: x #281 : app$Brooch
    │   │   └── args[1] > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 2 : @concepts$Int
    │   ├── body[2] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: buffedUp #266 with T = app$Brooch
    │   │   └── args[0]: x #281 : app$Brooch
    │   └── body[3] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[82] > instance:
    │   ├── of: varnished #270 with T = app$Brooch
    │   ├── params[0]: x #280 : app$Brooch
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: burnish #273
    │   │   └── args[0]: x #280 : app$Brooch
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[83] > instance:
    │   ├── of: combed #279 with T = app$Plank
    │   ├── params[0]: x #279 : app$Plank
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: sand #290
    │   │   ├── args[0]: x #279 : app$Plank
    │   │   └── args[1] > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 80 : @concepts$Int
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[84] > instance:
    │   ├── of: grained #280 with T = app$Plank
    │   ├── params[0]: x #278 : app$Plank
    │   └── body[0] > return > call:
    │       ├── type: @primitives$Unit
    │       ├── callee: combed #279 with T = app$Plank
    │       └── args[0]: x #278 : app$Plank
    ├── instances[85] > instance:
    │   ├── of: stockedUp #299 with T = app$Larder
    │   ├── params[0]: x #277 : app$Larder
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    └── instances[86] > instance:
        ├── of: drive #346 with S = app$Steps
        ├── params[0]: this #310 : app$Steps
        ├── params[1]: step #311 : [@primitives$Bool|this app$Steps] mut
        ├── body[0] > do > call:
        │   ├── type: @primitives$Unit
        │   ├── callee: @controlflow$work with S = app$Steps, R = @primitives$Bool
        │   ├── args[0]: this #310 : app$Steps
        │   ├── args[1]: step #311 : [@primitives$Bool|this app$Steps] mut
        │   └── args[2] > lambda:
        │       ├── type: [@primitives$Bool|@primitives$Bool]
        │       ├── params[0]: result #312 : @primitives$Bool
        │       └── body[0] > return: result #312 : @primitives$Bool
        └── body[1] > return > construct:
            ├── type: @primitives$Unit
            ├── ctor: @primitives$Unit
            └── args:
