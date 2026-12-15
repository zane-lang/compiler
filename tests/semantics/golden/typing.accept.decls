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
    │   ├── decls[8] > type:
    │   │   ├── name: Gauge #13
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[9] > verb:
    │   │   └── signature: Gauge(@primitives$I64) #14
    │   ├── decls[10] > type:
    │   │   ├── name: Crate #15
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[11] > verb:
    │   │   └── signature: Crate(^T) #16
    │   ├── decls[12] > type:
    │   │   ├── name: Slot #17
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[13] > verb:
    │   │   └── signature: Slot(T) #18
    │   ├── decls[14] > type:
    │   │   ├── name: Pointer #19
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[15] > verb:
    │   │   └── signature: Pointer(&T) #20
    │   ├── decls[16] > verb:
    │   │   └── signature: ^app$Crate[T] packed(^T) #21
    │   ├── decls[17] > verb:
    │   │   └── signature: app$Slot[T] slotted(T) #22
    │   ├── decls[18] > verb:
    │   │   └── signature: @primitives$I64 touched(&T) #23
    │   ├── decls[19] > verb:
    │   │   └── signature: ^app$Crate[T] widened(T) #24
    │   ├── decls[20] > verb:
    │   │   └── signature: @primitives$I64 forwarded(&T) #25
    │   ├── decls[21] > verb:
    │   │   └── signature: @primitives$I64 anywhere(&T) #26
    │   ├── decls[22] > verb:
    │   │   └── signature: @primitives$I64 counted(T) #27
    │   ├── decls[23] > verb:
    │   │   └── signature: @primitives$I64 weighed(this S) #28
    │   ├── decls[24] > verb:
    │   │   └── signature: @primitives$Unit kinds() #29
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
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #36
    │   ├── decls[32] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #37
    │   ├── decls[33] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #38
    │   ├── decls[34] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #39
    │   ├── decls[35] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #40
    │   ├── decls[36] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #41
    │   ├── decls[37] > type:
    │   │   ├── name: Pair #42
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[38] > verb:
    │   │   └── signature: Pair(T, T) #43
    │   ├── decls[39] > verb:
    │   │   └── signature: T sum(app$Pair[T]) #44
    │   ├── decls[40] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #45
    │   ├── decls[41] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #46
    │   ├── decls[42] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #47
    │   ├── decls[43] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #48
    │   ├── decls[44] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #49
    │   ├── decls[45] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #50
    │   ├── decls[46] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #51
    │   ├── decls[47] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #52
    │   ├── decls[48] > type:
    │   │   ├── name: Crew #53
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[49] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #54
    │   ├── decls[50] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #55
    │   ├── decls[51] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #56
    │   ├── decls[52] > type:
    │   │   ├── name: Holder #57
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[53] > verb:
    │   │   └── signature: Holder(T) #58
    │   ├── decls[54] > verb:
    │   │   └── signature: ^T relayed(^T) #59
    │   ├── decls[55] > verb:
    │   │   └── signature: ^T zeroed(T) #60
    │   ├── decls[56] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #61
    │   ├── decls[57] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #62
    │   ├── decls[58] > verb:
    │   │   └── signature: T twice(T) #63
    │   ├── decls[59] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #64
    │   ├── decls[60] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #65
    │   ├── decls[61] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #66
    │   ├── decls[62] > verb:
    │   │   └── signature: Pair.zeros(T Type) #67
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
    │   │   └── signature: Rack(T Type) #71
    │   ├── decls[67] > verb:
    │   │   └── signature: Tally(T Type, n @concepts$Int) #72
    │   ├── decls[68] > type:
    │   │   ├── name: Grid #73
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[69] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #74
    │   ├── decls[70] > verb:
    │   │   └── signature: @primitives$Unit racks() #75
    │   ├── decls[71] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #76
    │   ├── decls[72] > verb:
    │   │   └── signature: T zeroOf(T Type) #77
    │   ├── decls[73] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Type) #78
    │   ├── decls[74] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Type) mut #79
    │   ├── decls[75] > verb:
    │   │   └── signature: T unusedZero(T Type) #80
    │   ├── decls[76] > verb:
    │   │   └── signature: @primitives$Unit takers() #81
    │   ├── decls[77] > type:
    │   │   ├── name: Steps #82
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[78] > verb:
    │   │   └── signature: Steps() #83
    │   ├── decls[79] > verb:
    │   │   └── signature: @primitives$Unit drives() #84
    │   ├── decls[80] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #85
    │   ├── decls[81] > verb:
    │   │   └── signature: @primitives$I64 spun() #86
    │   ├── decls[82] > type:
    │   │   ├── name: Level #87
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[83] > verb:
    │   │   └── signature: Level(@primitives$I64) #88
    │   ├── decls[84] > type:
    │   │   ├── name: Knob #89
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[85] > verb:
    │   │   └── signature: Knob(app$Level) #90
    │   ├── decls[86] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #91
    │   ├── decls[87] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #92
    │   ├── decls[88] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #93
    │   ├── decls[89] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #94
    │   ├── decls[90] > verb:
    │   │   └── signature: @primitives$Unit looped() #95
    │   ├── decls[91] > type:
    │   │   ├── name: Grip #96
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[92] > verb:
    │   │   └── signature: Grip(&app$Knob) #97
    │   ├── decls[93] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #98
    │   ├── decls[94] > verb:
    │   │   └── signature: @primitives$Unit gripped() #99
    │   ├── decls[95] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #100
    │   ├── decls[96] > verb:
    │   │   └── signature: @primitives$Unit felt() #101
    │   ├── decls[97] > type:
    │   │   ├── name: Dock #102
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[98] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #103
    │   ├── decls[99] > verb:
    │   │   └── signature: @primitives$Unit bound() #104
    │   ├── decls[100] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #105
    │   ├── decls[101] > verb:
    │   │   └── signature: @primitives$Unit shared() #106
    │   ├── decls[102] > verb:
    │   │   └── signature: @primitives$Unit arms() #107
    │   ├── decls[103] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #108
    │   └── decls[104] > verb:
    │       └── signature: @primitives$Unit settledFirst() #109
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #110
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #111
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #112
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #113
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #114
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #115
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #116
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #117
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #118
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #119
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #120
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #121
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #122
        ├── decls[13] > type:
        │   ├── name: Shape #123
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #124
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #125
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #126
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #127
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #128
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #129
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #130
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #131
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #132
        └── decls[23] > verb:
            └── signature: implicit @primitives$String(shapes$Vec2) #133
