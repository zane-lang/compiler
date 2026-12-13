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
    │   │   │   ├── callee: times #72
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
    │   │   │   ├── callee: times #72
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
    │   │   │   ├── callee: times #72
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
    │   ├── decls[8] > alias:
    │   │   ├── name: Int #9
    │   │   └── target: @primitives$I64
    │   ├── decls[9] > alias:
    │   │   ├── name: Float #10
    │   │   └── target: @primitives$F64
    │   ├── decls[10] > alias:
    │   │   ├── name: Bool #11
    │   │   └── target: @primitives$Bool
    │   ├── decls[11] > alias:
    │   │   ├── name: Unit #12
    │   │   └── target: @primitives$Unit
    │   ├── decls[12] > alias:
    │   │   ├── name: String #13
    │   │   └── target: @primitives$String
    │   ├── decls[13] > alias:
    │   │   ├── name: Array #14
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[14] > verb:
    │   │   ├── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #15
    │   │   ├── params[0]: condition #18 : @primitives$Bool
    │   │   ├── params[1]: body #19 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: condition #18 : @primitives$Bool
    │   │   │   └── args[1]: body #19 : @concepts$Block[@primitives$Unit]
    │   │   └── body[1] > return: condition #18 : @primitives$Bool
    │   ├── decls[15] > verb:
    │   │   ├── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #16
    │   │   ├── params[0]: this #20 : @primitives$Bool
    │   │   ├── params[1]: condition #21 : @primitives$Bool
    │   │   ├── params[2]: body #22 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$conjoin
    │   │   │   │   ├── args[0] > call:
    │   │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   │   ├── callee: @operators$not
    │   │   │   │   │   └── args[0]: this #20 : @primitives$Bool
    │   │   │   │   └── args[1]: condition #21 : @primitives$Bool
    │   │   │   └── args[1]: body #22 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[1] > assign:
    │   │   │   ├── target: this #20 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: @operators$disjoin
    │   │   │       ├── args[0]: this #20 : @primitives$Bool
    │   │   │       └── args[1]: condition #21 : @primitives$Bool
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[16] > verb:
    │   │   ├── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #17
    │   │   ├── params[0]: this #23 : @primitives$Bool
    │   │   ├── params[1]: body #24 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$not
    │   │   │   │   └── args[0]: this #23 : @primitives$Bool
    │   │   │   └── args[1]: body #24 : @concepts$Block[@primitives$Unit]
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[17] > verb:
    │   │   ├── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #18
    │   │   ├── params[0]: this #25 : @primitives$I64
    │   │   ├── params[1]: end #26 : @primitives$I64
    │   │   ├── params[2]: body #27 : @concepts$Block[@primitives$Unit]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── callee: @operators$add
    │   │   │   │   ├── args[0] > call:
    │   │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   │   ├── callee: @operators$add
    │   │   │   │   │   ├── args[0]: end #26 : @primitives$I64
    │   │   │   │   │   └── args[1] > call:
    │   │   │   │   │       ├── type: @primitives$I64
    │   │   │   │   │       ├── callee: @operators$negate
    │   │   │   │   │       └── args[0]: this #25 : @primitives$I64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 1 : @concepts$Int
    │   │   │   ├── args[1] > block[0] > do > call:
    │   │   │   │   ├── type: @primitives$Unit
    │   │   │   │   ├── callee: @controlflow$branch
    │   │   │   │   ├── args[0]: true : @primitives$Bool
    │   │   │   │   └── args[1]: body #27 : @concepts$Block[@primitives$Unit]
    │   │   │   └── args[1] > block[1] > assign:
    │   │   │       ├── target: this #25 : @primitives$I64
    │   │   │       └── value > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: @operators$add
    │   │   │           ├── args[0]: this #25 : @primitives$I64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[18] > verb:
    │   │   ├── signature: @primitives$Unit say(@primitives$String) #19
    │   │   ├── params[0]: text #28 : @primitives$String
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @runtime$print
    │   │   │   ├── args[0]: @program$console : @runtime$Console
    │   │   │   └── args[1]: text #28 : @primitives$String
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[19] > verb:
    │   │   ├── signature: T pick(T, T, @primitives$Bool) #20
    │   │   └── body: checked per instance
    │   ├── decls[20] > type:
    │   │   ├── name: Pair #21
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[21] > verb:
    │   │   ├── signature: Pair(T, T) #22
    │   │   └── body: checked per instance
    │   ├── decls[22] > verb:
    │   │   ├── signature: T sum(app$Pair[T]) #23
    │   │   └── body: checked per instance
    │   ├── decls[23] > verb:
    │   │   ├── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #24
    │   │   └── body: checked per instance
    │   ├── decls[24] > verb:
    │   │   ├── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #25
    │   │   └── body: checked per instance
    │   ├── decls[25] > verb:
    │   │   ├── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #26
    │   │   └── body: checked per instance
    │   ├── decls[26] > verb:
    │   │   ├── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #27
    │   │   └── body: checked per instance
    │   ├── decls[27] > verb:
    │   │   ├── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #28
    │   │   └── body: checked per instance
    │   ├── decls[28] > verb:
    │   │   ├── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #29
    │   │   ├── params[0]: x #29 : @concepts$Int
    │   │   ├── params[1]: y #30 : @concepts$Int
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$I64]
    │   │       ├── ctor: Pair #22 with T = @primitives$I64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── ctor: @primitives$I64
    │   │       │   └── args[0]: x #29 : @concepts$Int
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: y #30 : @concepts$Int
    │   ├── decls[29] > verb:
    │   │   ├── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #30
    │   │   ├── params[0]: x #31 : @concepts$Float
    │   │   ├── params[1]: y #32 : @concepts$Float
    │   │   └── body[0] > return > construct:
    │   │       ├── type: app$Pair[@primitives$F64]
    │   │       ├── ctor: Pair #22 with T = @primitives$F64
    │   │       ├── args[0] > construct:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── ctor: @primitives$F64
    │   │       │   └── args[0]: x #31 : @concepts$Float
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: y #32 : @concepts$Float
    │   ├── decls[30] > verb:
    │   │   ├── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #31
    │   │   ├── params[0]: numerator #33 : @primitives$F64
    │   │   ├── params[1]: denominator #34 : @primitives$F64
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Bool
    │   │   │   ├── callee: if #15
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$equal
    │   │   │   │   ├── args[0]: denominator #34 : @primitives$F64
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
    │   │   │   ├── callee: if #15
    │   │   │   ├── args[0] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$lessThan
    │   │   │   │   ├── args[0]: denominator #34 : @primitives$F64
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
    │   │       ├── args[0]: numerator #33 : @primitives$F64
    │   │       └── args[1]: denominator #34 : @primitives$F64
    │   ├── decls[31] > type:
    │   │   ├── name: Crew #32
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[32] > verb:
    │   │   ├── signature: Crew(^shapes$Shape, &shapes$Shape) #33
    │   │   ├── params[0]: lead #35 : ^shapes$Shape
    │   │   ├── params[1]: backup #36 : &shapes$Shape
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Crew
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: lead (slot 0)
    │   │       │   └── value: lead #35 : shapes$Shape
    │   │       └── fields[1] > field:
    │   │           ├── name: backup (slot 1)
    │   │           └── value: backup #36 : &shapes$Shape
    │   ├── decls[33] > verb:
    │   │   ├── signature: ^shapes$Shape grown(^shapes$Shape) #34
    │   │   ├── params[0]: shape #37 : ^shapes$Shape
    │   │   ├── body[0] > let:
    │   │   │   ├── local: kept #38 : ^shapes$Shape
    │   │   │   └── value: shape #37 : shapes$Shape
    │   │   └── body[1] > return: kept #38 : shapes$Shape
    │   ├── decls[34] > verb:
    │   │   ├── signature: &shapes$Shape leadOf(&app$Crew) #35
    │   │   ├── params[0]: crew #39 : &app$Crew
    │   │   └── body[0] > return > field:
    │   │       ├── type: shapes$Shape
    │   │       ├── target: crew #39 : &app$Crew
    │   │       └── field: lead (slot 0)
    │   ├── decls[35] > type:
    │   │   ├── name: Holder #36
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[36] > verb:
    │   │   ├── signature: Holder(T) #37
    │   │   └── body: checked per instance
    │   ├── decls[37] > verb:
    │   │   ├── signature: ^T relayed(^T) #38
    │   │   └── body: checked per instance
    │   ├── decls[38] > verb:
    │   │   ├── signature: ^T zeroed(T) #39
    │   │   └── body: checked per instance
    │   ├── decls[39] > verb:
    │   │   ├── signature: @primitives$String describe(shapes$Corner) #40
    │   │   ├── params[0]: corner #40 : shapes$Corner
    │   │   └── body[0] > return > match:
    │   │       ├── type: @primitives$String
    │   │       ├── scrutinees[0]: corner #40 : shapes$Corner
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
    │   ├── decls[40] > verb:
    │   │   ├── signature: @primitives$Unit?@primitives$String main() #41
    │   │   ├── params:
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #19
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "hello" : @concepts$String
    │   │   ├── body[1] > let:
    │   │   │   ├── local: origin #41 : shapes$Vec2
    │   │   │   └── value > construct:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2.zero #94
    │   │   │       └── args:
    │   │   ├── body[2] > let:
    │   │   │   ├── local: moved #42 : shapes$Vec2
    │   │   │   └── value > op:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── op: +
    │   │   │       ├── impl: + #98
    │   │   │       ├── left: origin #41 : shapes$Vec2
    │   │   │       └── right: 3.0 : @concepts$Float
    │   │   ├── body[3] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: scale #100
    │   │   │   ├── args[0]: moved #42 : shapes$Vec2
    │   │   │   └── args[1] > construct:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── ctor: @primitives$F64
    │   │   │       └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[4] > let:
    │   │   │   ├── local: flat #43 : shapes$Vec2
    │   │   │   └── value > construct_fields:
    │   │   │       ├── type: shapes$Vec2
    │   │   │       ├── ctor: Vec2 #95
    │   │   │       └── fields[0] > field:
    │   │   │           ├── name: x (slot 0)
    │   │   │           └── value > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 1.0 : @concepts$Float
    │   │   ├── body[5] > let:
    │   │   │   ├── local: size #44 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: length #99
    │   │   │       └── args[0]: moved #42 : shapes$Vec2
    │   │   ├── body[6] > let:
    │   │   │   ├── local: shape #45 : shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[7] > let:
    │   │   │   ├── local: covered #46 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: area #110
    │   │   │       └── args[0]: shape #45 : shapes$Shape
    │   │   ├── body[8] > let:
    │   │   │   ├── local: radius #47 : @primitives$F64
    │   │   │   └── value > case_read:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── target: shape #45 : shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── handler:
    │   │   │           ├── binder: none
    │   │   │           └── body[0] > resolve > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.0 : @concepts$Float
    │   │   ├── body[9] > let:
    │   │   │   ├── local: half #49 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: safeDivide #31
    │   │   │       ├── args[0]: covered #46 : @primitives$F64
    │   │   │       ├── args[1] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 2.0 : @concepts$Float
    │   │   │       └── handler:
    │   │   │           ├── binder: reason #48 : @primitives$String
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: say #19
    │   │   │           │   └── args[0]: reason #48 : @primitives$String
    │   │   │           └── body[1] > resolve > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 0.0 : @concepts$Float
    │   │   ├── body[10] > let:
    │   │   │   ├── local: picked #50 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: pick #20 with T = @primitives$I64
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
    │   │   │   ├── local: chance #51 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: pick #20 with T = @primitives$F64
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
    │   │   │   ├── local: pair #52 : app$Pair[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── ctor: Pair #22 with T = @primitives$I64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 3 : @concepts$Int
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   ├── body[13] > let:
    │   │   │   ├── local: total #53 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sum #23 with T = @primitives$I64
    │   │   │       └── args[0]: pair #52 : app$Pair[@primitives$I64]
    │   │   ├── body[14] > let:
    │   │   │   ├── local: floats #54 : app$Pair[@primitives$F64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── ctor: Pair #22 with T = @primitives$F64
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── ctor: @primitives$F64
    │   │   │       │   └── args[0]: 1.0 : @concepts$Float
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[15] > let:
    │   │   │   ├── local: both #55 : @primitives$F64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: sum #23 with T = @primitives$F64
    │   │   │       └── args[0]: floats #54 : app$Pair[@primitives$F64]
    │   │   ├── body[16] > let:
    │   │   │   ├── local: intZeros #56 : app$Pair[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── ctor: Pair.zeros #46 with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[17] > let:
    │   │   │   ├── local: smallZeros #57 : app$Pair[@primitives$I32]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Pair[@primitives$I32]
    │   │   │       ├── ctor: Pair.zeros #46 with T = @primitives$I32
    │   │   │       └── args[0]: type @primitives$I32 : Type
    │   │   ├── body[18] > let:
    │   │   │   ├── local: spare #58 : ^shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 1.0 : @concepts$Float
    │   │   ├── body[19] > assign:
    │   │   │   ├── target: spare #58 : shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── callee: grown #34
    │   │   │       └── args[0]: spare #58 : shapes$Shape
    │   │   ├── body[20] > let:
    │   │   │   ├── local: crew #59 : app$Crew
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Crew
    │   │   │       ├── ctor: Crew #33
    │   │   │       ├── args[0]: spare #58 : shapes$Shape
    │   │   │       └── args[1]: shape #45 : shapes$Shape
    │   │   ├── body[21] > let:
    │   │   │   ├── local: lead #60 : &shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: &shapes$Shape
    │   │   │       ├── callee: leadOf #35
    │   │   │       └── args[0]: crew #59 : app$Crew
    │   │   ├── body[22] > let:
    │   │   │   ├── local: shapes #61 : @primitives$ArrayRef[shapes$Shape, 2]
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
    │   │   │   ├── local: second #62 : &shapes$Shape
    │   │   │   └── value > subscript:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── impl: @primitives$[] with T = shapes$Shape, n = 2
    │   │   │       ├── target: shapes #61 : @primitives$ArrayRef[shapes$Shape, 2]
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[24] > let:
    │   │   │   ├── local: tiles #65 : @primitives$ArrayRef[@primitives$I64, 4]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[@primitives$I64, 4]
    │   │   │       ├── ctor: @primitives$ArrayRef.fill with T = @primitives$I64, n = 4, I = @primitives$I64
    │   │   │       ├── args[0]: 4 : @concepts$Int
    │   │   │       ├── args[1] > lambda:
    │   │   │       │   ├── type: [@primitives$I64|@primitives$I64]
    │   │   │       │   ├── params[0]: n #63 : @primitives$I64
    │   │   │       │   └── body[0] > return > call:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── callee: @operators$multiply
    │   │   │       │       ├── args[0]: n #63 : @primitives$I64
    │   │   │       │       └── args[1]: n #63 : @primitives$I64
    │   │   │       └── args[2] > lambda:
    │   │   │           ├── type: [@primitives$I64|@primitives$I64]
    │   │   │           ├── params[0]: position #64 : @primitives$I64
    │   │   │           └── body[0] > return: position #64 : @primitives$I64
    │   │   ├── body[25] > let:
    │   │   │   ├── local: corners #66 : @primitives$ArrayRef[@primitives$I64, 2]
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
    │   │   │   ├── local: leads #67 : @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef with T = &shapes$Shape, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[&shapes$Shape, 2]
    │   │   │           ├── items[0]: lead #60 : &shapes$Shape
    │   │   │           └── items[1]: second #62 : &shapes$Shape
    │   │   ├── body[27] > let:
    │   │   │   ├── local: pointed #68 : @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ArrayRef[&shapes$Shape, 2]
    │   │   │       ├── ctor: @primitives$ArrayRef.refs with T = shapes$Shape, n = 2
    │   │   │       └── args[0] > array:
    │   │   │           ├── type: @concepts$Array[&shapes$Shape, 2]
    │   │   │           ├── items[0]: shape #45 : shapes$Shape
    │   │   │           └── items[1]: lead #60 : &shapes$Shape
    │   │   ├── body[28] > let:
    │   │   │   ├── local: numbers #69 : @primitives$Array[@primitives$I64, 3]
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
    │   │   │   ├── local: first #70 : @primitives$I64
    │   │   │   └── value > subscript:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── impl: @primitives$[] with T = @primitives$I64, n = 3
    │   │   │       ├── target: numbers #69 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[30] > let:
    │   │   │   ├── local: length #71 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: elementCount #24 with T = @primitives$I64, n = 3
    │   │   │       └── args[0]: numbers #69 : @primitives$Array[@primitives$I64, 3]
    │   │   ├── body[31] > let:
    │   │   │   ├── local: sized #72 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: measured #25 with n = 3
    │   │   │       ├── args[0]: numbers #69 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[32] > let:
    │   │   │   ├── local: like #73 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sizedLike #28 with n = 3
    │   │   │       ├── args[0]: numbers #69 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[33] > let:
    │   │   │   ├── local: passed #74 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: forwarded #27 with count = 3
    │   │   │       ├── args[0]: numbers #69 : @primitives$Array[@primitives$I64, 3]
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[34] > let:
    │   │   │   ├── local: ints #75 : app$Pair[@primitives$I64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$I64]
    │   │   │       ├── callee: pairOf #29
    │   │   │       ├── args[0]: 2 : @concepts$Int
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[35] > let:
    │   │   │   ├── local: decimals #76 : app$Pair[@primitives$F64]
    │   │   │   └── value > call:
    │   │   │       ├── type: app$Pair[@primitives$F64]
    │   │   │       ├── callee: pairOf #30
    │   │   │       ├── args[0]: 2.5 : @concepts$Float
    │   │   │       └── args[1]: 3.5 : @concepts$Float
    │   │   ├── body[36] > let:
    │   │   │   ├── local: label #77 : @primitives$String
    │   │   │   └── value > map_read:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── target: .topLeft : shapes$Corner
    │   │   │       └── map: label #104
    │   │   ├── body[37] > let:
    │   │   │   ├── local: named #78 : @primitives$String
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String #112
    │   │   │       └── args[0]: moved #42 : shapes$Vec2
    │   │   ├── body[38] > let:
    │   │   │   ├── local: stopped #79 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: if #15
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$Bool
    │   │   │       │   ├── callee: @operators$not
    │   │   │       │   └── args[0]: true : @primitives$Bool
    │   │   │       └── args[1] > block[0] > abort: named #78 : @primitives$String
    │   │   ├── body[39] > let:
    │   │   │   ├── local: side #80 : @primitives$String
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── callee: describe #40
    │   │   │       └── args[0]: .bottomRight : shapes$Corner
    │   │   ├── body[40] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #19
    │   │   │   └── args[0]: side #80 : @primitives$String
    │   │   ├── body[41] > let:
    │   │   │   ├── local: i #81 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 1 : @concepts$Int
    │   │   ├── body[42] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: to #18
    │   │   │   ├── args[0]: i #81 : @primitives$I64
    │   │   │   ├── args[1] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 3 : @concepts$Int
    │   │   │   └── args[2] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #19
    │   │   │       └── args[0] > call:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── callee: describe #40
    │   │   │           └── args[0]: .topLeft : shapes$Corner
    │   │   ├── body[43] > let:
    │   │   │   ├── local: double #83 : [@primitives$F64|@primitives$F64]
    │   │   │   └── value > lambda:
    │   │   │       ├── type: [@primitives$F64|@primitives$F64]
    │   │   │       ├── params[0]: value #82 : @primitives$F64
    │   │   │       └── body[0] > return > call:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── callee: @operators$multiply
    │   │   │           ├── args[0]: value #82 : @primitives$F64
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 2.0 : @concepts$Float
    │   │   ├── body[44] > let:
    │   │   │   ├── local: doubled #84 : @primitives$F64
    │   │   │   └── value > call_value:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: double #83 : [@primitives$F64|@primitives$F64]
    │   │   │       └── args[0]: half #49 : @primitives$F64
    │   │   ├── body[45] > let:
    │   │   │   ├── local: chain #85 : @primitives$Bool
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$Bool
    │   │   │       ├── callee: if #15
    │   │   │       ├── args[0] > call:
    │   │   │       │   ├── type: @primitives$Bool
    │   │   │       │   ├── callee: @operators$lessThan
    │   │   │       │   ├── args[0]: total #53 : @primitives$I64
    │   │   │       │   └── args[1] > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 5 : @concepts$Int
    │   │   │       └── args[1] > block[0] > do > call:
    │   │   │           ├── type: @primitives$Unit
    │   │   │           ├── callee: say #19
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$String
    │   │   │               ├── ctor: @primitives$String
    │   │   │               └── args[0]: "small" : @concepts$String
    │   │   ├── body[46] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: elif #16
    │   │   │   ├── args[0]: chain #85 : @primitives$Bool
    │   │   │   ├── args[1] > call:
    │   │   │   │   ├── type: @primitives$Bool
    │   │   │   │   ├── callee: @operators$equal
    │   │   │   │   ├── args[0]: total #53 : @primitives$I64
    │   │   │   │   └── args[1] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 7 : @concepts$Int
    │   │   │   └── args[2] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #19
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── ctor: @primitives$String
    │   │   │           └── args[0]: "seven" : @concepts$String
    │   │   ├── body[47] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: else #17
    │   │   │   ├── args[0]: chain #85 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > do > call:
    │   │   │       ├── type: @primitives$Unit
    │   │   │       ├── callee: say #19
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$String
    │   │   │           ├── ctor: @primitives$String
    │   │   │           └── args[0]: "large" : @concepts$String
    │   │   ├── body[48] > let:
    │   │   │   ├── local: drawn #86 : ^shapes$Shape
    │   │   │   └── value > case:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── case: circle
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$F64
    │   │   │           ├── ctor: @primitives$F64
    │   │   │           └── args[0]: 5.0 : @concepts$Float
    │   │   ├── body[49] > let:
    │   │   │   ├── local: team #87 : ^app$Crew
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Crew
    │   │   │       ├── ctor: Crew #33
    │   │   │       ├── args[0]: drawn #86 : shapes$Shape
    │   │   │       └── args[1]: shape #45 : shapes$Shape
    │   │   ├── body[50] > let:
    │   │   │   ├── local: kept #88 : app$Crew
    │   │   │   └── value: team #87 : app$Crew
    │   │   ├── body[51] > let:
    │   │   │   ├── local: boxed #89 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #37 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   ├── body[52] > let:
    │   │   │   ├── local: spelled #90 : ^app$Holder[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Holder[@primitives$I64]
    │   │   │       ├── ctor: Holder #37 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 2 : @concepts$Int
    │   │   ├── body[53] > let:
    │   │   │   ├── local: shelf #91 : app$Holder[@primitives$I64]
    │   │   │   └── value: boxed #89 : app$Holder[@primitives$I64]
    │   │   ├── body[54] > let:
    │   │   │   ├── local: relayedInt #92 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: relayed #38 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 5 : @concepts$Int
    │   │   ├── body[55] > let:
    │   │   │   ├── local: relayedShape #93 : shapes$Shape
    │   │   │   └── value > call:
    │   │   │       ├── type: shapes$Shape
    │   │   │       ├── callee: relayed #38 with T = shapes$Shape
    │   │   │       └── args[0] > case:
    │   │   │           ├── type: shapes$Shape
    │   │   │           ├── case: circle
    │   │   │           └── payload > construct:
    │   │   │               ├── type: @primitives$F64
    │   │   │               ├── ctor: @primitives$F64
    │   │   │               └── args[0]: 6.0 : @concepts$Float
    │   │   ├── body[56] > let:
    │   │   │   ├── local: nothing #94 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: zeroed #39 with T = @primitives$I64
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 7 : @concepts$Int
    │   │   ├── body[57] > let:
    │   │   │   ├── local: who #95 : @primitives$String
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String
    │   │   │       └── args[0]: "world" : @concepts$String
    │   │   ├── body[58] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: say #19
    │   │   │   └── args[0] > construct:
    │   │   │       ├── type: @primitives$String
    │   │   │       ├── ctor: @primitives$String.escaped
    │   │   │       └── args[0] > text:
    │   │   │           ├── type: @concepts$String
    │   │   │           ├── pieces[0]: "hello "
    │   │   │           ├── pieces[1]: who #95 : @primitives$String
    │   │   │           └── pieces[2]: "\\n"
    │   │   └── body[59] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[41] > verb:
    │   │   ├── signature: T twice(T) #42
    │   │   └── body: checked per instance
    │   ├── decls[42] > verb:
    │   │   ├── signature: @primitives$I64 lowByte(@primitives$I64) #43
    │   │   ├── params[0]: value #96 : @primitives$I64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: @math$bitAnd
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$I64
    │   │       │   ├── callee: @math$shiftRightLogical
    │   │       │   ├── args[0]: value #96 : @primitives$I64
    │   │       │   └── args[1] > construct:
    │   │       │       ├── type: @primitives$I64
    │   │       │       ├── ctor: @primitives$I64
    │   │       │       └── args[0]: 8 : @concepts$Int
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 255 : @concepts$Int
    │   ├── decls[43] > verb:
    │   │   ├── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #44
    │   │   ├── params[0]: a #97 : @primitives$F64
    │   │   ├── params[1]: b #98 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @math$sqrt
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @math$fma
    │   │           ├── args[0]: a #97 : @primitives$F64
    │   │           ├── args[1]: a #97 : @primitives$F64
    │   │           └── args[2] > call:
    │   │               ├── type: @primitives$F64
    │   │               ├── callee: @operators$multiply
    │   │               ├── args[0]: b #98 : @primitives$F64
    │   │               └── args[1]: b #98 : @primitives$F64
    │   ├── decls[44] > verb:
    │   │   ├── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #45
    │   │   ├── params[0]: y #99 : @primitives$F64
    │   │   ├── params[1]: x #100 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @math$atan2
    │   │       ├── args[0]: y #99 : @primitives$F64
    │   │       └── args[1]: x #100 : @primitives$F64
    │   ├── decls[45] > verb:
    │   │   ├── signature: Pair.zeros(T Type) #46
    │   │   └── body: checked per instance
    │   ├── decls[46] > type:
    │   │   ├── name: Duo #47
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[47] > type:
    │   │   ├── name: Rack #48
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[app$Duo[T]]
    │   ├── decls[48] > type:
    │   │   ├── name: Tally #49
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[49] > verb:
    │   │   ├── signature: Rack(T Type) #50
    │   │   └── body: checked per instance
    │   ├── decls[50] > verb:
    │   │   ├── signature: Tally(T Type, n @concepts$Int) #51
    │   │   └── body: checked per instance
    │   ├── decls[51] > type:
    │   │   ├── name: Grid #52
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[52] > verb:
    │   │   ├── signature: Grid(T Type, n @concepts$Int) #53
    │   │   └── body: checked per instance
    │   ├── decls[53] > verb:
    │   │   ├── signature: @primitives$Unit racks() #54
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: ints #101 : app$Rack[@primitives$I64]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Rack[@primitives$I64]
    │   │   │       ├── ctor: Rack #50 with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: duos #102 : @primitives$ListRef[app$Duo[@primitives$F64]]
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$ListRef[app$Duo[@primitives$F64]]
    │   │   │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$F64]
    │   │   │       └── args[0]: type app$Duo[@primitives$F64] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: pointed #103 : app$Tally[&shapes$Shape, 2]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[&shapes$Shape, 2]
    │   │   │       ├── ctor: Tally #51 with T = &shapes$Shape, n = 2
    │   │   │       ├── args[0]: type &shapes$Shape : Type
    │   │   │       └── args[1]: 2 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: paired #104 : app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[app$Duo[&shapes$Shape], 3]
    │   │   │       ├── ctor: Tally #51 with T = app$Duo[&shapes$Shape], n = 3
    │   │   │       ├── args[0]: type app$Duo[&shapes$Shape] : Type
    │   │   │       └── args[1]: 3 : @concepts$Int
    │   │   ├── body[4] > let:
    │   │   │   ├── local: grid #105 : app$Grid[@primitives$I64, 4]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grid[@primitives$I64, 4]
    │   │   │       ├── ctor: Grid #53 with T = @primitives$I64, n = 4
    │   │   │       ├── args[0]: type @primitives$I64 : Type
    │   │   │       └── args[1]: 4 : @concepts$Int
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #106 : app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64|@primitives$F64], 1]
    │   │   │       ├── ctor: Tally #51 with T = [@primitives$I64|@primitives$F64], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: failing #107 : app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │   │   │       ├── ctor: Tally #51 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
    │   │   │       ├── args[0]: type [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]] : Type
    │   │   │       └── args[1]: 1 : @concepts$Int
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[54] > verb:
    │   │   ├── signature: ^@primitives$ListRef[T] emptyOf(T Type) #55
    │   │   └── body: checked per instance
    │   ├── decls[55] > verb:
    │   │   ├── signature: T zeroOf(T Type) #56
    │   │   └── body: checked per instance
    │   ├── decls[56] > verb:
    │   │   ├── signature: @primitives$I64 sized(this @primitives$I64, T Type) #57
    │   │   └── body: checked per instance
    │   ├── decls[57] > verb:
    │   │   ├── signature: @primitives$Unit bump(this @primitives$I64, T Type) mut #58
    │   │   └── body: checked per instance
    │   ├── decls[58] > verb:
    │   │   ├── signature: T unusedZero(T Type) #59
    │   │   └── body: checked per instance
    │   ├── decls[59] > verb:
    │   │   ├── signature: @primitives$Unit takers() #60
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: duos #108 : ^@primitives$ListRef[app$Duo[@primitives$I64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[app$Duo[@primitives$I64]]
    │   │   │       ├── callee: emptyOf #55 with T = app$Duo[@primitives$I64]
    │   │   │       └── args[0]: type app$Duo[@primitives$I64] : Type
    │   │   ├── body[1] > let:
    │   │   │   ├── local: pointed #109 : ^@primitives$ListRef[app$Duo[&shapes$Shape]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[app$Duo[&shapes$Shape]]
    │   │   │       ├── callee: emptyOf #55 with T = app$Duo[&shapes$Shape]
    │   │   │       └── args[0]: type app$Duo[&shapes$Shape] : Type
    │   │   ├── body[2] > let:
    │   │   │   ├── local: shapes #110 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #57 with T = &shapes$Shape
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 2 : @concepts$Int
    │   │   │       └── args[1]: type &shapes$Shape : Type
    │   │   ├── body[3] > let:
    │   │   │   ├── local: bumped #111 : @primitives$I64
    │   │   │   └── value > construct:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── ctor: @primitives$I64
    │   │   │       └── args[0]: 0 : @concepts$Int
    │   │   ├── body[4] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: bump #58 with T = app$Duo[@primitives$I64]
    │   │   │   ├── args[0]: bumped #111 : @primitives$I64
    │   │   │   └── args[1]: type app$Duo[@primitives$I64] : Type
    │   │   ├── body[5] > let:
    │   │   │   ├── local: calls #112 : ^@primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │   │   │       ├── callee: emptyOf #55 with T = [@primitives$I64|@primitives$F64]
    │   │   │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    │   │   ├── body[6] > let:
    │   │   │   ├── local: zero #113 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: zeroOf #56 with T = @primitives$I64
    │   │   │       └── args[0]: type @primitives$I64 : Type
    │   │   ├── body[7] > let:
    │   │   │   ├── local: small #114 : @primitives$I32
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I32
    │   │   │       ├── callee: zeroOf #56 with T = @primitives$I32
    │   │   │       └── args[0]: type @primitives$I32 : Type
    │   │   ├── body[8] > let:
    │   │   │   ├── local: read #115 : @primitives$I64
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: sized #57 with T = app$Duo[@primitives$F64]
    │   │   │       ├── args[0] > construct:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── ctor: @primitives$I64
    │   │   │       │   └── args[0]: 3 : @concepts$Int
    │   │   │       └── args[1]: type app$Duo[@primitives$F64] : Type
    │   │   └── body[9] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[60] > type:
    │   │   ├── name: Steps #61
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[61] > verb:
    │   │   ├── signature: Steps() #62
    │   │   ├── params:
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Steps
    │   │       └── fields[0] > field:
    │   │           ├── name: n (slot 0)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$I64
    │   │               ├── ctor: @primitives$I64
    │   │               └── args[0]: 0 : @concepts$Int
    │   ├── decls[62] > verb:
    │   │   ├── signature: @primitives$Unit drives() #63
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: s #116 : app$Steps
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Steps
    │   │   │       ├── ctor: Steps #62
    │   │   │       └── args:
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: drive #111 with S = app$Steps
    │   │   │   ├── args[0]: s #116 : app$Steps
    │   │   │   └── args[1] > lambda:
    │   │   │       ├── type: [@primitives$Bool|this app$Steps] mut
    │   │   │       ├── params[0]: this #117 : app$Steps
    │   │   │       ├── body[0] > assign:
    │   │   │       │   ├── target > field:
    │   │   │       │   │   ├── type: @primitives$I64
    │   │   │       │   │   ├── target: this #117 : app$Steps
    │   │   │       │   │   └── field: n (slot 0)
    │   │   │       │   └── value > call:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── callee: @operators$add
    │   │   │       │       ├── args[0] > field:
    │   │   │       │       │   ├── type: @primitives$I64
    │   │   │       │       │   ├── target: this #117 : app$Steps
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
    │   │   │           │   ├── target: this #117 : app$Steps
    │   │   │           │   └── field: n (slot 0)
    │   │   │           └── args[1] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$register with S = app$Steps, R = @primitives$Bool
    │   │   │   ├── args[0]: s #116 : app$Steps
    │   │   │   ├── args[1] > construct:
    │   │   │   │   ├── type: @primitives$EventSource
    │   │   │   │   ├── ctor: @primitives$EventSource.every
    │   │   │   │   └── args[0] > construct:
    │   │   │   │       ├── type: @primitives$I64
    │   │   │   │       ├── ctor: @primitives$I64
    │   │   │   │       └── args[0]: 1000 : @concepts$Int
    │   │   │   ├── args[2] > lambda:
    │   │   │   │   ├── type: [@primitives$Bool|this app$Steps] mut
    │   │   │   │   ├── params[0]: this #118 : app$Steps
    │   │   │   │   └── body[0] > return: false : @primitives$Bool
    │   │   │   └── args[3] > lambda:
    │   │   │       ├── type: [@primitives$Bool|@primitives$Bool]
    │   │   │       ├── params[0]: result #119 : @primitives$Bool
    │   │   │       └── body[0] > return: result #119 : @primitives$Bool
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[63] > verb:
    │   │   ├── signature: @primitives$I64 spin(T Type, @primitives$I64) #64
    │   │   └── body: checked per instance
    │   ├── decls[64] > verb:
    │   │   ├── signature: @primitives$I64 spun() #65
    │   │   ├── params:
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: spin #64 with T = @primitives$I64
    │   │       ├── args[0]: type @primitives$I64 : Type
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 3 : @concepts$Int
    │   ├── decls[65] > type:
    │   │   ├── name: Level #66
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[66] > verb:
    │   │   ├── signature: Level(@primitives$I64) #67
    │   │   ├── params[0]: value #120 : @primitives$I64
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Level
    │   │       └── fields[0] > field:
    │   │           ├── name: value (slot 0)
    │   │           └── value: value #120 : @primitives$I64
    │   ├── decls[67] > type:
    │   │   ├── name: Knob #68
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[68] > verb:
    │   │   ├── signature: Knob(app$Level) #69
    │   │   ├── params[0]: level #121 : app$Level
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Knob
    │   │       └── fields[0] > field:
    │   │           ├── name: level (slot 0)
    │   │           └── value: level #121 : app$Level
    │   ├── decls[69] > verb:
    │   │   ├── signature: @primitives$I64 sense(&app$Knob) #70
    │   │   ├── params[0]: knob #122 : &app$Knob
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target: knob #122 : &app$Knob
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[70] > verb:
    │   │   ├── signature: @primitives$Unit turn(this app$Level) mut #71
    │   │   ├── params[0]: this #123 : app$Level
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── target: this #123 : app$Level
    │   │   │   │   └── field: value (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── callee: @operators$add
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$I64
    │   │   │       │   ├── target: this #123 : app$Level
    │   │   │       │   └── field: value (slot 0)
    │   │   │       └── args[1] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 1 : @concepts$Int
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[71] > verb:
    │   │   ├── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #72
    │   │   ├── params[0]: count #124 : @primitives$I64
    │   │   ├── params[1]: body #125 : @concepts$Block[@primitives$I64]
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$repeat
    │   │   │   ├── args[0]: count #124 : @primitives$I64
    │   │   │   └── args[1]: body #125 : @concepts$Block[@primitives$I64]
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[72] > verb:
    │   │   ├── signature: @primitives$Unit branched(@primitives$Bool) #73
    │   │   ├── params[0]: flag #126 : @primitives$Bool
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #127 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #69
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #128 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #69
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #129 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #69
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #130 : &app$Knob
    │   │   │   └── value: knob #127 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #131 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #70
    │   │   │           └── args[0]: view #130 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #132 : &app$Knob
    │   │   │   └── value: spare #128 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: @controlflow$branch
    │   │   │   ├── args[0]: flag #126 : @primitives$Bool
    │   │   │   └── args[1] > block[0] > assign:
    │   │   │       ├── target: other #132 : &app$Knob
    │   │   │       └── value: third #129 : app$Knob
    │   │   ├── body[7] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #71
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #132 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[8] > assign:
    │   │   │   ├── target: other #132 : &app$Knob
    │   │   │   └── value: view #130 : &app$Knob
    │   │   ├── body[9] > assign:
    │   │   │   ├── target: other #132 : &app$Knob
    │   │   │   └── value: spare #128 : app$Knob
    │   │   ├── body[10] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #71
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: other #132 : &app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[11] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[73] > verb:
    │   │   ├── signature: @primitives$Unit looped() #74
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #133 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #69
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #134 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #69
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: third #135 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #69
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 3 : @concepts$Int
    │   │   ├── body[3] > let:
    │   │   │   ├── local: view #136 : &app$Knob
    │   │   │   └── value: knob #133 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #137 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #70
    │   │   │           └── args[0]: view #136 : &app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: other #138 : &app$Knob
    │   │   │   └── value: spare #134 : app$Knob
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: times #72
    │   │   │   ├── args[0] > construct:
    │   │   │   │   ├── type: @primitives$I64
    │   │   │   │   ├── ctor: @primitives$I64
    │   │   │   │   └── args[0]: 2 : @concepts$Int
    │   │   │   ├── args[1] > block[0] > do > call:
    │   │   │   │   ├── type: @primitives$Unit
    │   │   │   │   ├── callee: turn #71
    │   │   │   │   └── args[0] > field:
    │   │   │   │       ├── type: app$Level
    │   │   │   │       ├── target: other #138 : &app$Knob
    │   │   │   │       └── field: level (slot 0)
    │   │   │   └── args[1] > block[1] > assign:
    │   │   │       ├── target: other #138 : &app$Knob
    │   │   │       └── value: third #135 : app$Knob
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[74] > type:
    │   │   ├── name: Grip #75
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[75] > verb:
    │   │   ├── signature: Grip(&app$Knob) #76
    │   │   ├── params[0]: knob #139 : &app$Knob
    │   │   └── body[0] > return > init:
    │   │       ├── type: app$Grip
    │   │       └── fields[0] > field:
    │   │           ├── name: knob (slot 0)
    │   │           └── value: knob #139 : &app$Knob
    │   ├── decls[76] > verb:
    │   │   ├── signature: @primitives$Unit squeeze(this app$Grip) mut #77
    │   │   ├── params[0]: this #140 : app$Grip
    │   │   ├── body[0] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #71
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: this #140 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   └── body[1] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[77] > verb:
    │   │   ├── signature: @primitives$Unit gripped() #78
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #141 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #69
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #142 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #69
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #143 : &app$Knob
    │   │   │   └── value: knob #141 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: grip #144 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #76
    │   │   │       └── args[0]: spare #142 : app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: seen #145 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #70
    │   │   │           └── args[0]: view #143 : &app$Knob
    │   │   ├── body[5] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #71
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target > field:
    │   │   │       │   ├── type: &app$Knob
    │   │   │       │   ├── target: grip #144 : app$Grip
    │   │   │       │   └── field: knob (slot 0)
    │   │   │       └── field: level (slot 0)
    │   │   ├── body[6] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: squeeze #77
    │   │   │   └── args[0]: grip #144 : app$Grip
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[78] > verb:
    │   │   ├── signature: @primitives$I64 feel(app$Grip) #79
    │   │   ├── params[0]: grip #146 : app$Grip
    │   │   └── body[0] > return > field:
    │   │       ├── type: @primitives$I64
    │   │       ├── target > field:
    │   │       │   ├── type: app$Level
    │   │       │   ├── target > field:
    │   │       │   │   ├── type: &app$Knob
    │   │       │   │   ├── target: grip #146 : app$Grip
    │   │       │   │   └── field: knob (slot 0)
    │   │       │   └── field: level (slot 0)
    │   │       └── field: value (slot 0)
    │   ├── decls[79] > verb:
    │   │   ├── signature: @primitives$Unit felt() #80
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #147 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #69
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #148 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #69
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: grip #149 : app$Grip
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Grip
    │   │   │       ├── ctor: Grip #76
    │   │   │       └── args[0]: spare #148 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #150 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: feel #79
    │   │   │           └── args[0]: grip #149 : app$Grip
    │   │   ├── body[4] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: app$Level
    │   │   │   │   ├── target: knob #147 : app$Knob
    │   │   │   │   └── field: level (slot 0)
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Level
    │   │   │       ├── ctor: Level #67
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 4 : @concepts$Int
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[80] > type:
    │   │   ├── name: Dock #81
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[81] > verb:
    │   │   ├── signature: @primitives$I64 docked(&app$Dock) #82
    │   │   ├── params[0]: dock #151 : &app$Dock
    │   │   └── body[0] > return > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 1 : @concepts$Int
    │   ├── decls[82] > verb:
    │   │   ├── signature: @primitives$Unit bound() #83
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: dock #152 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: other #153 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: full
    │   │   │       └── payload > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #154 : &app$Dock
    │   │   │   └── value: dock #152 : app$Dock
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #155 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: docked #82
    │   │   │           └── args[0]: view #154 : &app$Dock
    │   │   ├── body[4] > let:
    │   │   │   ├── local: n #158 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: other #153 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #156 : app$Level <- full
    │   │   │       │   ├── body[0] > do > call:
    │   │   │       │   │   ├── type: @primitives$Unit
    │   │   │       │   │   ├── callee: turn #71
    │   │   │       │   │   └── args[0]: l #156 : app$Level
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #157 : @primitives$I64 <- empty
    │   │   │           └── body[0] > return: u #157 : @primitives$I64
    │   │   └── body[5] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[83] > verb:
    │   │   ├── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #84
    │   │   ├── params[0]: this #159 : app$Knob
    │   │   ├── params[1]: other #160 : &app$Knob
    │   │   ├── body[0] > let:
    │   │   │   ├── local: seen #161 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #70
    │   │   │           └── args[0]: other #160 : &app$Knob
    │   │   ├── body[1] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: turn #71
    │   │   │   └── args[0] > field:
    │   │   │       ├── type: app$Level
    │   │   │       ├── target: this #159 : app$Knob
    │   │   │       └── field: level (slot 0)
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[84] > verb:
    │   │   ├── signature: @primitives$Unit shared() #85
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #162 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #69
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #163 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #69
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > do > call:
    │   │   │   ├── type: @primitives$Unit
    │   │   │   ├── callee: share #84
    │   │   │   ├── args[0]: knob #162 : app$Knob
    │   │   │   └── args[1]: spare #163 : app$Knob
    │   │   └── body[3] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[85] > verb:
    │   │   ├── signature: @primitives$Unit arms() #86
    │   │   ├── params:
    │   │   ├── body[0] > let:
    │   │   │   ├── local: knob #164 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #69
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 1 : @concepts$Int
    │   │   ├── body[1] > let:
    │   │   │   ├── local: spare #165 : app$Knob
    │   │   │   └── value > construct:
    │   │   │       ├── type: app$Knob
    │   │   │       ├── ctor: Knob #69
    │   │   │       └── args[0] > construct:
    │   │   │           ├── type: app$Level
    │   │   │           ├── ctor: Level #67
    │   │   │           └── args[0] > construct:
    │   │   │               ├── type: @primitives$I64
    │   │   │               ├── ctor: @primitives$I64
    │   │   │               └── args[0]: 2 : @concepts$Int
    │   │   ├── body[2] > let:
    │   │   │   ├── local: view #166 : &app$Knob
    │   │   │   └── value: knob #164 : app$Knob
    │   │   ├── body[3] > let:
    │   │   │   ├── local: seen #167 : @primitives$I64
    │   │   │   └── value > spawn:
    │   │   │       ├── type: @primitives$I64
    │   │   │       └── call > call:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── callee: sense #70
    │   │   │           └── args[0]: view #166 : &app$Knob
    │   │   ├── body[4] > let:
    │   │   │   ├── local: other #168 : &app$Knob
    │   │   │   └── value: spare #165 : app$Knob
    │   │   ├── body[5] > let:
    │   │   │   ├── local: dock #169 : app$Dock
    │   │   │   └── value > case:
    │   │   │       ├── type: app$Dock
    │   │   │       ├── case: empty
    │   │   │       └── payload > construct:
    │   │   │           ├── type: @primitives$I64
    │   │   │           ├── ctor: @primitives$I64
    │   │   │           └── args[0]: 0 : @concepts$Int
    │   │   ├── body[6] > let:
    │   │   │   ├── local: n #172 : @primitives$I64
    │   │   │   └── value > match:
    │   │   │       ├── type: @primitives$I64
    │   │   │       ├── scrutinees[0]: dock #169 : app$Dock
    │   │   │       ├── arms[0] > arm:
    │   │   │       │   ├── patterns[0]: l #170 : app$Level <- full
    │   │   │       │   ├── body[0] > assign:
    │   │   │       │   │   ├── target: other #168 : &app$Knob
    │   │   │       │   │   └── value: view #166 : &app$Knob
    │   │   │       │   └── body[1] > return > construct:
    │   │   │       │       ├── type: @primitives$I64
    │   │   │       │       ├── ctor: @primitives$I64
    │   │   │       │       └── args[0]: 1 : @concepts$Int
    │   │   │       └── arms[1] > arm:
    │   │   │           ├── patterns[0]: u #171 : @primitives$I64 <- empty
    │   │   │           ├── body[0] > do > call:
    │   │   │           │   ├── type: @primitives$Unit
    │   │   │           │   ├── callee: turn #71
    │   │   │           │   └── args[0] > field:
    │   │   │           │       ├── type: app$Level
    │   │   │           │       ├── target: other #168 : &app$Knob
    │   │   │           │       └── field: level (slot 0)
    │   │   │           └── body[1] > return: u #171 : @primitives$I64
    │   │   └── body[7] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[86] > verb:
    │   │   ├── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #87
    │   │   ├── params[0]: n #173 : @primitives$I64
    │   │   └── body[0] > return: n #173 : @primitives$I64
    │   └── decls[87] > verb:
    │       ├── signature: @primitives$Unit settledFirst() #88
    │       ├── params:
    │       ├── body[0] > let:
    │       │   ├── local: knob #174 : app$Knob
    │       │   └── value > construct:
    │       │       ├── type: app$Knob
    │       │       ├── ctor: Knob #69
    │       │       └── args[0] > construct:
    │       │           ├── type: app$Level
    │       │           ├── ctor: Level #67
    │       │           └── args[0] > construct:
    │       │               ├── type: @primitives$I64
    │       │               ├── ctor: @primitives$I64
    │       │               └── args[0]: 1 : @concepts$Int
    │       ├── body[1] > let:
    │       │   ├── local: view #175 : &app$Knob
    │       │   └── value: knob #174 : app$Knob
    │       ├── body[2] > let:
    │       │   ├── local: halved #177 : @primitives$I64
    │       │   └── value > spawn:
    │       │       ├── type: @primitives$I64
    │       │       └── call > call:
    │       │           ├── type: @primitives$I64
    │       │           ├── callee: halving #87
    │       │           ├── args[0] > construct:
    │       │           │   ├── type: @primitives$I64
    │       │           │   ├── ctor: @primitives$I64
    │       │           │   └── args[0]: 4 : @concepts$Int
    │       │           └── handler:
    │       │               ├── binder: e #176 : @primitives$String
    │       │               ├── body[0] > assign:
    │       │               │   ├── target > field:
    │       │               │   │   ├── type: app$Level
    │       │               │   │   ├── target: knob #174 : app$Knob
    │       │               │   │   └── field: level (slot 0)
    │       │               │   └── value > construct:
    │       │               │       ├── type: app$Level
    │       │               │       ├── ctor: Level #67
    │       │               │       └── args[0] > construct:
    │       │               │           ├── type: @primitives$I64
    │       │               │           ├── ctor: @primitives$I64
    │       │               │           └── args[0]: 0 : @concepts$Int
    │       │               └── body[1] > resolve > construct:
    │       │                   ├── type: @primitives$I64
    │       │                   ├── ctor: @primitives$I64
    │       │                   └── args[0]: 0 : @concepts$Int
    │       ├── body[3] > let:
    │       │   ├── local: n #178 : @primitives$I64
    │       │   └── value: halved #177 : @primitives$I64
    │       ├── body[4] > let:
    │       │   ├── local: seen #179 : @primitives$I64
    │       │   └── value > spawn:
    │       │       ├── type: @primitives$I64
    │       │       └── call > call:
    │       │           ├── type: @primitives$I64
    │       │           ├── callee: sense #70
    │       │           └── args[0]: view #175 : &app$Knob
    │       └── body[5] > return > construct:
    │           ├── type: @primitives$Unit
    │           ├── ctor: @primitives$Unit
    │           └── args:
    ├── packages[1] > package:
    │   ├── name: shapes
    │   ├── decls[0] > alias:
    │   │   ├── name: Float #89
    │   │   └── target: @primitives$F64
    │   ├── decls[1] > alias:
    │   │   ├── name: Unit #90
    │   │   └── target: @primitives$Unit
    │   ├── decls[2] > alias:
    │   │   ├── name: String #91
    │   │   └── target: @primitives$String
    │   ├── decls[3] > type:
    │   │   ├── name: Vec2 #92
    │   │   ├── kind: value
    │   │   ├── struct[0]: x : @primitives$F64
    │   │   └── struct[1]: y : @primitives$F64
    │   ├── decls[4] > verb:
    │   │   ├── signature: Vec2(@primitives$F64, @primitives$F64) #93
    │   │   ├── params[0]: x #180 : @primitives$F64
    │   │   ├── params[1]: y #181 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #180 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #181 : @primitives$F64
    │   ├── decls[5] > verb:
    │   │   ├── signature: Vec2.zero() #94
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
    │   │   ├── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #95
    │   │   ├── params[0]: x #184 : @primitives$F64
    │   │   ├── params[1]: y #185 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value: x #184 : @primitives$F64
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value: y #185 : @primitives$F64
    │   ├── decls[7] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #96
    │   │   ├── params[0]: left #186 : shapes$Vec2
    │   │   ├── params[1]: right #187 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #93
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$add
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: left #186 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: right #187 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #186 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #187 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[8] > verb:
    │   │   ├── signature: shapes$Vec2 ~(shapes$Vec2) #97
    │   │   ├── params[0]: value #188 : shapes$Vec2
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Vec2
    │   │       ├── ctor: Vec2 #93
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$negate
    │   │       │   └── args[0] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: value #188 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$negate
    │   │           └── args[0] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: value #188 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[9] > verb:
    │   │   ├── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #98
    │   │   ├── params[0]: left #189 : shapes$Vec2
    │   │   ├── params[1]: right #190 : @concepts$Float
    │   │   └── body[0] > return > op:
    │   │       ├── type: shapes$Vec2
    │   │       ├── op: +
    │   │       ├── impl: + #96
    │   │       ├── left: left #189 : shapes$Vec2
    │   │       └── right > construct:
    │   │           ├── type: shapes$Vec2
    │   │           ├── ctor: Vec2 #101
    │   │           └── args[0]: right #190 : @concepts$Float
    │   ├── decls[10] > verb:
    │   │   ├── signature: @primitives$F64 length(this shapes$Vec2) #99
    │   │   ├── params[0]: this #191 : shapes$Vec2
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0] > call:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── callee: @operators$multiply
    │   │       │   ├── args[0] > field:
    │   │       │   │   ├── type: @primitives$F64
    │   │       │   │   ├── target: this #191 : shapes$Vec2
    │   │       │   │   └── field: x (slot 0)
    │   │       │   └── args[1] > field:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── target: this #191 : shapes$Vec2
    │   │       │       └── field: x (slot 0)
    │   │       └── args[1] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$multiply
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: this #191 : shapes$Vec2
    │   │           │   └── field: y (slot 1)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: this #191 : shapes$Vec2
    │   │               └── field: y (slot 1)
    │   ├── decls[11] > verb:
    │   │   ├── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #100
    │   │   ├── params[0]: this #192 : shapes$Vec2
    │   │   ├── params[1]: by #193 : @primitives$F64
    │   │   ├── body[0] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #192 : shapes$Vec2
    │   │   │   │   └── field: x (slot 0)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #192 : shapes$Vec2
    │   │   │       │   └── field: x (slot 0)
    │   │   │       └── args[1]: by #193 : @primitives$F64
    │   │   ├── body[1] > assign:
    │   │   │   ├── target > field:
    │   │   │   │   ├── type: @primitives$F64
    │   │   │   │   ├── target: this #192 : shapes$Vec2
    │   │   │   │   └── field: y (slot 1)
    │   │   │   └── value > call:
    │   │   │       ├── type: @primitives$F64
    │   │   │       ├── callee: @operators$multiply
    │   │   │       ├── args[0] > field:
    │   │   │       │   ├── type: @primitives$F64
    │   │   │       │   ├── target: this #192 : shapes$Vec2
    │   │   │       │   └── field: y (slot 1)
    │   │   │       └── args[1]: by #193 : @primitives$F64
    │   │   └── body[2] > return > construct:
    │   │       ├── type: @primitives$Unit
    │   │       ├── ctor: @primitives$Unit
    │   │       └── args:
    │   ├── decls[12] > verb:
    │   │   ├── signature: implicit Vec2(@concepts$Float) #101
    │   │   ├── params[0]: value #194 : @concepts$Float
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Vec2
    │   │       ├── fields[0] > field:
    │   │       │   ├── name: x (slot 0)
    │   │       │   └── value > construct:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── ctor: @primitives$F64
    │   │       │       └── args[0]: value #194 : @concepts$Float
    │   │       └── fields[1] > field:
    │   │           ├── name: y (slot 1)
    │   │           └── value > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: value #194 : @concepts$Float
    │   ├── decls[13] > type:
    │   │   ├── name: Shape #102
    │   │   ├── kind: reference
    │   │   ├── variant[0]: circle : @primitives$F64
    │   │   ├── variant[1]: square : @primitives$F64
    │   │   └── variant[2]: point : shapes$Vec2
    │   ├── decls[14] > type:
    │   │   ├── name: Corner #103
    │   │   ├── kind: value
    │   │   ├── enum[0]: topLeft
    │   │   ├── enum[1]: topRight
    │   │   ├── enum[2]: bottomLeft
    │   │   └── enum[3]: bottomRight
    │   ├── decls[15] > enum_map:
    │   │   ├── map: shapes$Corner.label #104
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
    │   │   ├── name: Meters #105
    │   │   ├── kind: value
    │   │   └── struct[0]: _value : @primitives$F64
    │   ├── decls[17] > verb:
    │   │   ├── signature: Meters(@primitives$F64) #106
    │   │   ├── params[0]: value #195 : @primitives$F64
    │   │   └── body[0] > return > init:
    │   │       ├── type: shapes$Meters
    │   │       └── fields[0] > field:
    │   │           ├── name: _value (slot 0)
    │   │           └── value: value #195 : @primitives$F64
    │   ├── decls[18] > verb:
    │   │   ├── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #107
    │   │   ├── params[0]: left #196 : shapes$Meters
    │   │   ├── params[1]: right #197 : shapes$Meters
    │   │   └── body[0] > return > construct:
    │   │       ├── type: shapes$Meters
    │   │       ├── ctor: Meters #106
    │   │       └── args[0] > call:
    │   │           ├── type: @primitives$F64
    │   │           ├── callee: @operators$add
    │   │           ├── args[0] > field:
    │   │           │   ├── type: @primitives$F64
    │   │           │   ├── target: left #196 : shapes$Meters
    │   │           │   └── field: _value (slot 0)
    │   │           └── args[1] > field:
    │   │               ├── type: @primitives$F64
    │   │               ├── target: right #197 : shapes$Meters
    │   │               └── field: _value (slot 0)
    │   ├── decls[19] > verb:
    │   │   ├── signature: @primitives$F64 inFeet(shapes$Meters) #108
    │   │   ├── params[0]: distance #198 : shapes$Meters
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$multiply
    │   │       ├── args[0] > field:
    │   │       │   ├── type: @primitives$F64
    │   │       │   ├── target: distance #198 : shapes$Meters
    │   │       │   └── field: _value (slot 0)
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 3.28 : @concepts$Float
    │   ├── decls[20] > verb:
    │   │   ├── signature: @primitives$F64 _half(@primitives$F64) #109
    │   │   ├── params[0]: value #199 : @primitives$F64
    │   │   └── body[0] > return > call:
    │   │       ├── type: @primitives$F64
    │   │       ├── callee: @operators$divide
    │   │       ├── args[0]: value #199 : @primitives$F64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$F64
    │   │           ├── ctor: @primitives$F64
    │   │           └── args[0]: 2.0 : @concepts$Float
    │   ├── decls[21] > verb:
    │   │   ├── signature: @primitives$F64 area(&shapes$Shape) #110
    │   │   ├── params[0]: shape #200 : &shapes$Shape
    │   │   └── body[0] > return > match:
    │   │       ├── type: @primitives$F64
    │   │       ├── scrutinees[0]: shape #200 : &shapes$Shape
    │   │       ├── arms[0] > arm:
    │   │       │   ├── patterns[0]: r #201 : @primitives$F64 <- circle
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: @operators$multiply
    │   │       │       ├── args[0]: r #201 : @primitives$F64
    │   │       │       └── args[1]: r #201 : @primitives$F64
    │   │       ├── arms[1] > arm:
    │   │       │   ├── patterns[0]: s #202 : @primitives$F64 <- square
    │   │       │   └── body[0] > return > call:
    │   │       │       ├── type: @primitives$F64
    │   │       │       ├── callee: _half #109
    │   │       │       └── args[0] > call:
    │   │       │           ├── type: @primitives$F64
    │   │       │           ├── callee: @operators$add
    │   │       │           ├── args[0]: s #202 : @primitives$F64
    │   │       │           └── args[1]: s #202 : @primitives$F64
    │   │       └── arms[2] > arm:
    │   │           ├── patterns[0]: point
    │   │           └── body[0] > return > construct:
    │   │               ├── type: @primitives$F64
    │   │               ├── ctor: @primitives$F64
    │   │               └── args[0]: 0.0 : @concepts$Float
    │   ├── decls[22] > verb:
    │   │   ├── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #111
    │   │   └── body: checked per instance
    │   └── decls[23] > verb:
    │       ├── signature: implicit @primitives$String(shapes$Vec2) #112
    │       ├── params[0]: v #203 : shapes$Vec2
    │       └── body[0] > return > construct:
    │           ├── type: @primitives$String
    │           ├── ctor: @primitives$String
    │           └── args[0]: "vec2" : @concepts$String
    ├── instances[0] > instance:
    │   ├── of: each #4 with T = &app$Lamp
    │   ├── params[0]: values #241 : &@primitives$ListRef[&app$Lamp]
    │   ├── params[1]: body #242 : @concepts$Block[&app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = &app$Lamp
    │   │   │   └── args[0]: values #241 : &@primitives$ListRef[&app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #243 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = &app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: &app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = &app$Lamp
    │   │           │   ├── target: values #241 : &@primitives$ListRef[&app$Lamp]
    │   │           │   └── args[0]: position #243 : @primitives$I64
    │   │           └── args[1]: body #242 : @concepts$Block[&app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[1] > instance:
    │   ├── of: each #4 with T = app$Lamp
    │   ├── params[0]: values #244 : &@primitives$ListRef[app$Lamp]
    │   ├── params[1]: body #245 : @concepts$Block[app$Lamp]
    │   ├── body[0] > do > call:
    │   │   ├── type: @primitives$Unit
    │   │   ├── callee: @controlflow$repeat
    │   │   ├── args[0] > call:
    │   │   │   ├── type: @primitives$I64
    │   │   │   ├── callee: @primitives$size with T = app$Lamp
    │   │   │   └── args[0]: values #244 : &@primitives$ListRef[app$Lamp]
    │   │   └── args[1] > block:
    │   │       ├── binder: position #246 : @primitives$I64
    │   │       └── body[0] > do > call:
    │   │           ├── type: @primitives$Unit
    │   │           ├── callee: @controlflow$run with T = app$Lamp
    │   │           ├── args[0] > subscript:
    │   │           │   ├── type: app$Lamp
    │   │           │   ├── impl: @primitives$[] with T = app$Lamp
    │   │           │   ├── target: values #244 : &@primitives$ListRef[app$Lamp]
    │   │           │   └── args[0]: position #246 : @primitives$I64
    │   │           └── args[1]: body #245 : @concepts$Block[app$Lamp]
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[2] > instance:
    │   ├── of: pick #20 with T = @primitives$F64
    │   ├── params[0]: first #227 : @primitives$F64
    │   ├── params[1]: second #228 : @primitives$F64
    │   ├── params[2]: takeFirst #229 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #230 : @primitives$F64
    │   │   └── value: second #228 : @primitives$F64
    │   ├── body[1] > let:
    │   │   ├── local: ran #231 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #15
    │   │       ├── args[0]: takeFirst #229 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #230 : @primitives$F64
    │   │           └── value: first #227 : @primitives$F64
    │   └── body[2] > return: chosen #230 : @primitives$F64
    ├── instances[3] > instance:
    │   ├── of: pick #20 with T = @primitives$I64
    │   ├── params[0]: first #232 : @primitives$I64
    │   ├── params[1]: second #233 : @primitives$I64
    │   ├── params[2]: takeFirst #234 : @primitives$Bool
    │   ├── body[0] > let:
    │   │   ├── local: chosen #235 : @primitives$I64
    │   │   └── value: second #233 : @primitives$I64
    │   ├── body[1] > let:
    │   │   ├── local: ran #236 : @primitives$Bool
    │   │   └── value > call:
    │   │       ├── type: @primitives$Bool
    │   │       ├── callee: if #15
    │   │       ├── args[0]: takeFirst #234 : @primitives$Bool
    │   │       └── args[1] > block[0] > assign:
    │   │           ├── target: chosen #235 : @primitives$I64
    │   │           └── value: first #232 : @primitives$I64
    │   └── body[2] > return: chosen #235 : @primitives$I64
    ├── instances[4] > instance:
    │   ├── of: Pair #22 with T = @primitives$F64
    │   ├── params[0]: left #237 : @primitives$F64
    │   ├── params[1]: right #238 : @primitives$F64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$F64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #237 : @primitives$F64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #238 : @primitives$F64
    ├── instances[5] > instance:
    │   ├── of: Pair #22 with T = @primitives$I64
    │   ├── params[0]: left #239 : @primitives$I64
    │   ├── params[1]: right #240 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Pair[@primitives$I64]
    │       ├── fields[0] > field:
    │       │   ├── name: left (slot 0)
    │       │   └── value: left #239 : @primitives$I64
    │       └── fields[1] > field:
    │           ├── name: right (slot 1)
    │           └── value: right #240 : @primitives$I64
    ├── instances[6] > instance:
    │   ├── of: sum #23 with T = @primitives$F64
    │   ├── params[0]: pair #225 : app$Pair[@primitives$F64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$F64
    │       ├── callee: @operators$add
    │       ├── args[0] > field:
    │       │   ├── type: @primitives$F64
    │       │   ├── target: pair #225 : app$Pair[@primitives$F64]
    │       │   └── field: left (slot 0)
    │       └── args[1] > field:
    │           ├── type: @primitives$F64
    │           ├── target: pair #225 : app$Pair[@primitives$F64]
    │           └── field: right (slot 1)
    ├── instances[7] > instance:
    │   ├── of: sum #23 with T = @primitives$I64
    │   ├── params[0]: pair #226 : app$Pair[@primitives$I64]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: @operators$add
    │       ├── args[0] > field:
    │       │   ├── type: @primitives$I64
    │       │   ├── target: pair #226 : app$Pair[@primitives$I64]
    │       │   └── field: left (slot 0)
    │       └── args[1] > field:
    │           ├── type: @primitives$I64
    │           ├── target: pair #226 : app$Pair[@primitives$I64]
    │           └── field: right (slot 1)
    ├── instances[8] > instance:
    │   ├── of: elementCount #24 with T = @primitives$I64, n = 3
    │   ├── params[0]: values #224 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[9] > instance:
    │   ├── of: measured #25 with n = 3
    │   ├── params[0]: values #223 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: n = 3 : @concepts$Int
    ├── instances[10] > instance:
    │   ├── of: relayed #26 with n = 3
    │   ├── params[0]: values #219 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: measured #25 with n = 3
    │       ├── args[0]: values #219 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: n = 3 : @concepts$Int
    ├── instances[11] > instance:
    │   ├── of: forwarded #27 with count = 3
    │   ├── params[0]: values #218 : @primitives$Array[@primitives$I64, 3]
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: relayed #26 with n = 3
    │       ├── args[0]: values #218 : @primitives$Array[@primitives$I64, 3]
    │       └── args[1]: count = 3 : @concepts$Int
    ├── instances[12] > instance:
    │   ├── of: sizedLike #28 with n = 3
    │   ├── params[0]: values #220 : @primitives$Array[@primitives$I64, 3]
    │   ├── body[0] > let:
    │   │   ├── local: measure #222 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │   └── value > lambda:
    │   │       ├── type: [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │   │       ├── params[0]: held #221 : @primitives$Array[@primitives$I64, 3]
    │   │       └── body[0] > return > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: n = 3 : @concepts$Int
    │   └── body[1] > return > call_value:
    │       ├── type: @primitives$I64
    │       ├── callee: measure #222 : [@primitives$I64|@primitives$Array[@primitives$I64, 3]]
    │       └── args[0]: values #220 : @primitives$Array[@primitives$I64, 3]
    ├── instances[13] > instance:
    │   ├── of: Holder #37 with T = @primitives$I64
    │   ├── params[0]: item #217 : @primitives$I64
    │   └── body[0] > return > init:
    │       ├── type: app$Holder[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: item (slot 0)
    │           └── value: item #217 : @primitives$I64
    ├── instances[14] > instance:
    │   ├── of: relayed #38 with T = @primitives$I64
    │   ├── params[0]: seed #215 : ^@primitives$I64
    │   ├── body[0] > let:
    │   │   ├── local: kept #216 : @primitives$I64
    │   │   └── value: seed #215 : @primitives$I64
    │   └── body[1] > return: kept #216 : @primitives$I64
    ├── instances[15] > instance:
    │   ├── of: relayed #38 with T = shapes$Shape
    │   ├── params[0]: seed #213 : ^shapes$Shape
    │   ├── body[0] > let:
    │   │   ├── local: kept #214 : ^shapes$Shape
    │   │   └── value: seed #213 : shapes$Shape
    │   └── body[1] > return: kept #214 : shapes$Shape
    ├── instances[16] > instance:
    │   ├── of: zeroed #39 with T = @primitives$I64
    │   ├── params[0]: like #211 : @primitives$I64
    │   ├── body[0] > let:
    │   │   ├── local: made #212 : @primitives$I64
    │   │   └── value > construct:
    │   │       ├── type: @primitives$I64
    │   │       ├── ctor: @primitives$I64
    │   │       └── args[0]: 0 : @concepts$Int
    │   └── body[1] > return: made #212 : @primitives$I64
    ├── instances[17] > instance:
    │   ├── of: Pair.zeros #46 with T = @primitives$I32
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
    ├── instances[18] > instance:
    │   ├── of: Pair.zeros #46 with T = @primitives$I64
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
    ├── instances[19] > instance:
    │   ├── of: Rack #50 with T = @primitives$I64
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Rack[@primitives$I64]
    │       └── fields[0] > field:
    │           ├── name: duos (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$ListRef[app$Duo[@primitives$I64]]
    │               ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │               └── args[0]: type app$Duo[@primitives$I64] : Type
    ├── instances[20] > instance:
    │   ├── of: Tally #51 with T = &shapes$Shape, n = 2
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[&shapes$Shape, 2]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[21] > instance:
    │   ├── of: Tally #51 with T = @primitives$Array[@primitives$I64, 4], n = 4
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[@primitives$Array[@primitives$I64, 4], 4]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[22] > instance:
    │   ├── of: Tally #51 with T = [@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], n = 1
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[[@primitives$I64?@primitives$String|app$Duo[@primitives$I64]], 1]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[23] > instance:
    │   ├── of: Tally #51 with T = [@primitives$I64|@primitives$F64], n = 1
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[[@primitives$I64|@primitives$F64], 1]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[24] > instance:
    │   ├── of: Tally #51 with T = app$Duo[&shapes$Shape], n = 3
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Tally[app$Duo[&shapes$Shape], 3]
    │       └── fields[0] > field:
    │           ├── name: count (slot 0)
    │           └── value > construct:
    │               ├── type: @primitives$I64
    │               ├── ctor: @primitives$I64
    │               └── args[0]: 0 : @concepts$Int
    ├── instances[25] > instance:
    │   ├── of: Grid #53 with T = @primitives$I64, n = 4
    │   ├── params:
    │   └── body[0] > return > init:
    │       ├── type: app$Grid[@primitives$I64, 4]
    │       └── fields[0] > field:
    │           ├── name: rows (slot 0)
    │           └── value > construct:
    │               ├── type: app$Tally[@primitives$Array[@primitives$I64, 4], 4]
    │               ├── ctor: Tally #51 with T = @primitives$Array[@primitives$I64, 4], n = 4
    │               ├── args[0]: type @primitives$Array[@primitives$I64, 4] : Type
    │               └── args[1]: n = 4 : @concepts$Int
    ├── instances[26] > instance:
    │   ├── of: emptyOf #55 with T = [@primitives$I64|@primitives$F64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[[@primitives$I64|@primitives$F64]]
    │       ├── ctor: @primitives$ListRef with T = [@primitives$I64|@primitives$F64]
    │       └── args[0]: type [@primitives$I64|@primitives$F64] : Type
    ├── instances[27] > instance:
    │   ├── of: emptyOf #55 with T = app$Duo[&shapes$Shape]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[app$Duo[&shapes$Shape]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[&shapes$Shape]
    │       └── args[0]: type app$Duo[&shapes$Shape] : Type
    ├── instances[28] > instance:
    │   ├── of: emptyOf #55 with T = app$Duo[@primitives$I64]
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$ListRef[app$Duo[@primitives$I64]]
    │       ├── ctor: @primitives$ListRef with T = app$Duo[@primitives$I64]
    │       └── args[0]: type app$Duo[@primitives$I64] : Type
    ├── instances[29] > instance:
    │   ├── of: zeroOf #56 with T = @primitives$I32
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I32
    │       ├── ctor: @primitives$I32
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[30] > instance:
    │   ├── of: zeroOf #56 with T = @primitives$I64
    │   ├── params:
    │   └── body[0] > return > construct:
    │       ├── type: @primitives$I64
    │       ├── ctor: @primitives$I64
    │       └── args[0]: 0 : @concepts$Int
    ├── instances[31] > instance:
    │   ├── of: sized #57 with T = &shapes$Shape
    │   ├── params[0]: this #210 : @primitives$I64
    │   └── body[0] > return: this #210 : @primitives$I64
    ├── instances[32] > instance:
    │   ├── of: sized #57 with T = app$Duo[@primitives$F64]
    │   ├── params[0]: this #208 : @primitives$I64
    │   └── body[0] > return: this #208 : @primitives$I64
    ├── instances[33] > instance:
    │   ├── of: bump #58 with T = app$Duo[@primitives$I64]
    │   ├── params[0]: this #209 : @primitives$I64
    │   ├── body[0] > assign:
    │   │   ├── target: this #209 : @primitives$I64
    │   │   └── value > call:
    │   │       ├── type: @primitives$I64
    │   │       ├── callee: @operators$add
    │   │       ├── args[0]: this #209 : @primitives$I64
    │   │       └── args[1] > construct:
    │   │           ├── type: @primitives$I64
    │   │           ├── ctor: @primitives$I64
    │   │           └── args[0]: 1 : @concepts$Int
    │   └── body[1] > return > construct:
    │       ├── type: @primitives$Unit
    │       ├── ctor: @primitives$Unit
    │       └── args:
    ├── instances[34] > instance:
    │   ├── of: spin #64 with T = @primitives$I64
    │   ├── params[0]: n #204 : @primitives$I64
    │   └── body[0] > return > call:
    │       ├── type: @primitives$I64
    │       ├── callee: spin #64 with T = @primitives$I64
    │       ├── args[0]: type @primitives$I64 : Type
    │       └── args[1]: n #204 : @primitives$I64
    └── instances[35] > instance:
        ├── of: drive #111 with S = app$Steps
        ├── params[0]: this #205 : app$Steps
        ├── params[1]: step #206 : [@primitives$Bool|this app$Steps] mut
        ├── body[0] > do > call:
        │   ├── type: @primitives$Unit
        │   ├── callee: @controlflow$work with S = app$Steps, R = @primitives$Bool
        │   ├── args[0]: this #205 : app$Steps
        │   ├── args[1]: step #206 : [@primitives$Bool|this app$Steps] mut
        │   └── args[2] > lambda:
        │       ├── type: [@primitives$Bool|@primitives$Bool]
        │       ├── params[0]: result #207 : @primitives$Bool
        │       └── body[0] > return: result #207 : @primitives$Bool
        └── body[1] > return > construct:
            ├── type: @primitives$Unit
            ├── ctor: @primitives$Unit
            └── args:
