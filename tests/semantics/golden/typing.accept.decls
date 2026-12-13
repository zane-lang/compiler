└── program:
    ├── packages[0] > package:
    │   ├── name: app
    │   ├── decls[0] > verb:
    │   │   └── signature: @primitives$I64 summed(@primitives$I64) #1
    │   ├── decls[1] > type:
    │   │   ├── name: Lamp #2
    │   │   ├── kind: reference
    │   │   └── struct[0]: watts : @primitives$I64
    │   ├── decls[2] > verb:
    │   │   └── signature: Lamp(@primitives$I64) #3
    │   ├── decls[3] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[T], @concepts$Block[T]) #4
    │   ├── decls[4] > verb:
    │   │   └── signature: @primitives$I64 lit() #5
    │   ├── decls[5] > verb:
    │   │   └── signature: &app$Lamp brightest(&@primitives$ListRef[&app$Lamp], &app$Lamp) #6
    │   ├── decls[6] > verb:
    │   │   └── signature: @primitives$I64 passedOn(@primitives$I64) #7
    │   ├── decls[7] > verb:
    │   │   └── signature: @primitives$I64 tallied() #8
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
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #15
    │   ├── decls[15] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #16
    │   ├── decls[16] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #17
    │   ├── decls[17] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #18
    │   ├── decls[18] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #19
    │   ├── decls[19] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #20
    │   ├── decls[20] > type:
    │   │   ├── name: Pair #21
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[21] > verb:
    │   │   └── signature: Pair(T, T) #22
    │   ├── decls[22] > verb:
    │   │   └── signature: T sum(app$Pair[T]) #23
    │   ├── decls[23] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #24
    │   ├── decls[24] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #25
    │   ├── decls[25] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #26
    │   ├── decls[26] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #27
    │   ├── decls[27] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #28
    │   ├── decls[28] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #29
    │   ├── decls[29] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #30
    │   ├── decls[30] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #31
    │   ├── decls[31] > type:
    │   │   ├── name: Crew #32
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[32] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #33
    │   ├── decls[33] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #34
    │   ├── decls[34] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #35
    │   ├── decls[35] > type:
    │   │   ├── name: Holder #36
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[36] > verb:
    │   │   └── signature: Holder(T) #37
    │   ├── decls[37] > verb:
    │   │   └── signature: ^T relayed(^T) #38
    │   ├── decls[38] > verb:
    │   │   └── signature: ^T zeroed(T) #39
    │   ├── decls[39] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #40
    │   ├── decls[40] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #41
    │   ├── decls[41] > verb:
    │   │   └── signature: T twice(T) #42
    │   ├── decls[42] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #43
    │   ├── decls[43] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #44
    │   ├── decls[44] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #45
    │   ├── decls[45] > verb:
    │   │   └── signature: Pair.zeros(T Type) #46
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
    │   │   └── signature: Rack(T Type) #50
    │   ├── decls[50] > verb:
    │   │   └── signature: Tally(T Type, n @concepts$Int) #51
    │   ├── decls[51] > type:
    │   │   ├── name: Grid #52
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[52] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #53
    │   ├── decls[53] > verb:
    │   │   └── signature: @primitives$Unit racks() #54
    │   ├── decls[54] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #55
    │   ├── decls[55] > verb:
    │   │   └── signature: T zeroOf(T Type) #56
    │   ├── decls[56] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Type) #57
    │   ├── decls[57] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Type) mut #58
    │   ├── decls[58] > verb:
    │   │   └── signature: T unusedZero(T Type) #59
    │   ├── decls[59] > verb:
    │   │   └── signature: @primitives$Unit takers() #60
    │   ├── decls[60] > type:
    │   │   ├── name: Steps #61
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[61] > verb:
    │   │   └── signature: Steps() #62
    │   ├── decls[62] > verb:
    │   │   └── signature: @primitives$Unit drives() #63
    │   ├── decls[63] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #64
    │   ├── decls[64] > verb:
    │   │   └── signature: @primitives$I64 spun() #65
    │   ├── decls[65] > type:
    │   │   ├── name: Level #66
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[66] > verb:
    │   │   └── signature: Level(@primitives$I64) #67
    │   ├── decls[67] > type:
    │   │   ├── name: Knob #68
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[68] > verb:
    │   │   └── signature: Knob(app$Level) #69
    │   ├── decls[69] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #70
    │   ├── decls[70] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #71
    │   ├── decls[71] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #72
    │   ├── decls[72] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #73
    │   ├── decls[73] > verb:
    │   │   └── signature: @primitives$Unit looped() #74
    │   ├── decls[74] > type:
    │   │   ├── name: Grip #75
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[75] > verb:
    │   │   └── signature: Grip(&app$Knob) #76
    │   ├── decls[76] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #77
    │   ├── decls[77] > verb:
    │   │   └── signature: @primitives$Unit gripped() #78
    │   ├── decls[78] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #79
    │   ├── decls[79] > verb:
    │   │   └── signature: @primitives$Unit felt() #80
    │   ├── decls[80] > type:
    │   │   ├── name: Dock #81
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[81] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #82
    │   ├── decls[82] > verb:
    │   │   └── signature: @primitives$Unit bound() #83
    │   ├── decls[83] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #84
    │   ├── decls[84] > verb:
    │   │   └── signature: @primitives$Unit shared() #85
    │   ├── decls[85] > verb:
    │   │   └── signature: @primitives$Unit arms() #86
    │   ├── decls[86] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #87
    │   └── decls[87] > verb:
    │       └── signature: @primitives$Unit settledFirst() #88
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #89
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #90
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #91
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #92
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #93
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #94
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #95
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #96
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #97
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #98
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #99
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #100
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #101
        ├── decls[13] > type:
        │   ├── name: Shape #102
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #103
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #104
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #105
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #106
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #107
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #108
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #109
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #110
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #111
        └── decls[23] > verb:
            └── signature: implicit @primitives$String(shapes$Vec2) #112
