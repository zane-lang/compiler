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
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[&T], @concepts$Block[&T]) #5
    │   ├── decls[5] > verb:
    │   │   └── signature: @primitives$I64 lit() #6
    │   ├── decls[6] > verb:
    │   │   └── signature: &app$Lamp brightest(&@primitives$ListRef[&app$Lamp], &app$Lamp) #7
    │   ├── decls[7] > verb:
    │   │   └── signature: @primitives$I64 passedOn(@primitives$I64) #8
    │   ├── decls[8] > verb:
    │   │   └── signature: @primitives$I64 tallied() #9
    │   ├── decls[9] > type:
    │   │   ├── name: Gauge #14
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[10] > verb:
    │   │   └── signature: Gauge(@primitives$I64) #15
    │   ├── decls[11] > type:
    │   │   ├── name: Crate #16
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[12] > verb:
    │   │   └── signature: Crate(^T) #17
    │   ├── decls[13] > type:
    │   │   ├── name: Slot #18
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[14] > verb:
    │   │   └── signature: Slot(T) #19
    │   ├── decls[15] > type:
    │   │   ├── name: Pointer #20
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[16] > verb:
    │   │   └── signature: Pointer(&T) #21
    │   ├── decls[17] > verb:
    │   │   └── signature: ^app$Crate[T] packed(^T) #22
    │   ├── decls[18] > verb:
    │   │   └── signature: app$Slot[T] slotted(T) #23
    │   ├── decls[19] > verb:
    │   │   └── signature: @primitives$I64 touched(&T) #24
    │   ├── decls[20] > verb:
    │   │   └── signature: ^app$Crate[T] widened(T) #25
    │   ├── decls[21] > verb:
    │   │   └── signature: @primitives$I64 forwarded(&T) #26
    │   ├── decls[22] > verb:
    │   │   └── signature: @primitives$I64 anywhere(&T) #27
    │   ├── decls[23] > verb:
    │   │   └── signature: @primitives$I64 counted(T) #28
    │   ├── decls[24] > verb:
    │   │   └── signature: @primitives$I64 weighed(this S) #29
    │   ├── decls[25] > verb:
    │   │   └── signature: @primitives$Unit kinds() #30
    │   ├── decls[26] > alias:
    │   │   ├── name: Int #31
    │   │   └── target: @primitives$I64
    │   ├── decls[27] > alias:
    │   │   ├── name: Float #32
    │   │   └── target: @primitives$F64
    │   ├── decls[28] > alias:
    │   │   ├── name: Bool #33
    │   │   └── target: @primitives$Bool
    │   ├── decls[29] > alias:
    │   │   ├── name: Unit #34
    │   │   └── target: @primitives$Unit
    │   ├── decls[30] > alias:
    │   │   ├── name: String #35
    │   │   └── target: @primitives$String
    │   ├── decls[31] > alias:
    │   │   ├── name: Array #36
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[32] > verb:
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #37
    │   ├── decls[33] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #38
    │   ├── decls[34] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #39
    │   ├── decls[35] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #40
    │   ├── decls[36] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #41
    │   ├── decls[37] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #42
    │   ├── decls[38] > type:
    │   │   ├── name: Pair #43
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[39] > verb:
    │   │   └── signature: Pair(T, T) #44
    │   ├── decls[40] > verb:
    │   │   └── signature: T sum(app$Pair[T]) #45
    │   ├── decls[41] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #46
    │   ├── decls[42] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #47
    │   ├── decls[43] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #48
    │   ├── decls[44] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #49
    │   ├── decls[45] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #50
    │   ├── decls[46] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #51
    │   ├── decls[47] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #52
    │   ├── decls[48] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #53
    │   ├── decls[49] > type:
    │   │   ├── name: Crew #54
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[50] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #55
    │   ├── decls[51] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #56
    │   ├── decls[52] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #57
    │   ├── decls[53] > type:
    │   │   ├── name: Holder #58
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[54] > verb:
    │   │   └── signature: Holder(T) #59
    │   ├── decls[55] > verb:
    │   │   └── signature: ^T relayed(^T) #60
    │   ├── decls[56] > verb:
    │   │   └── signature: ^T zeroed(T) #61
    │   ├── decls[57] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #62
    │   ├── decls[58] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #63
    │   ├── decls[59] > verb:
    │   │   └── signature: T twice(T) #64
    │   ├── decls[60] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #65
    │   ├── decls[61] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #66
    │   ├── decls[62] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #67
    │   ├── decls[63] > verb:
    │   │   └── signature: Pair.zeros(T Type) #68
    │   ├── decls[64] > type:
    │   │   ├── name: Duo #69
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[65] > type:
    │   │   ├── name: Rack #70
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[app$Duo[T]]
    │   ├── decls[66] > type:
    │   │   ├── name: Tally #71
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[67] > verb:
    │   │   └── signature: Rack(T Type) #72
    │   ├── decls[68] > verb:
    │   │   └── signature: Tally(T Type or #Type, n @concepts$Int) #73
    │   ├── decls[69] > verb:
    │   │   └── signature: Tally(&T #Type, n @concepts$Int) #74
    │   ├── decls[70] > type:
    │   │   ├── name: Grid #75
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[71] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #76
    │   ├── decls[72] > verb:
    │   │   └── signature: @primitives$Unit racks() #77
    │   ├── decls[73] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type or #Type) #78
    │   ├── decls[74] > verb:
    │   │   └── signature: T zeroOf(T Type) #79
    │   ├── decls[75] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Type or #Type) #80
    │   ├── decls[76] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #81
    │   ├── decls[77] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Type or #Type) mut #82
    │   ├── decls[78] > verb:
    │   │   └── signature: T unusedZero(T Type) #83
    │   ├── decls[79] > verb:
    │   │   └── signature: @primitives$Unit takers() #84
    │   ├── decls[80] > type:
    │   │   ├── name: Steps #85
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[81] > verb:
    │   │   └── signature: Steps() #86
    │   ├── decls[82] > verb:
    │   │   └── signature: @primitives$Unit drives() #87
    │   ├── decls[83] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #88
    │   ├── decls[84] > verb:
    │   │   └── signature: @primitives$I64 spun() #89
    │   ├── decls[85] > type:
    │   │   ├── name: Mark #90
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[86] > verb:
    │   │   └── signature: Mark(@primitives$I64) #91
    │   ├── decls[87] > verb:
    │   │   └── signature: @primitives$I64 markOf(T) #92
    │   ├── decls[88] > verb:
    │   │   └── signature: @primitives$I64 keptOf(&T) #93
    │   ├── decls[89] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(T Type or #Type) #94
    │   ├── decls[90] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(^T #Type) #95
    │   ├── decls[91] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(&T #Type) #96
    │   ├── decls[92] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #97
    │   ├── decls[93] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #98
    │   ├── decls[94] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #99
    │   ├── decls[95] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #100
    │   ├── decls[96] > verb:
    │   │   └── signature: @primitives$Unit modes() #101
    │   ├── decls[97] > type:
    │   │   ├── name: Level #102
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[98] > verb:
    │   │   └── signature: Level(@primitives$I64) #103
    │   ├── decls[99] > type:
    │   │   ├── name: Knob #104
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[100] > verb:
    │   │   └── signature: Knob(app$Level) #105
    │   ├── decls[101] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #106
    │   ├── decls[102] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #107
    │   ├── decls[103] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #108
    │   ├── decls[104] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #109
    │   ├── decls[105] > verb:
    │   │   └── signature: @primitives$Unit looped() #110
    │   ├── decls[106] > type:
    │   │   ├── name: Grip #111
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[107] > verb:
    │   │   └── signature: Grip(&app$Knob) #112
    │   ├── decls[108] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #113
    │   ├── decls[109] > verb:
    │   │   └── signature: @primitives$Unit gripped() #114
    │   ├── decls[110] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #115
    │   ├── decls[111] > verb:
    │   │   └── signature: @primitives$Unit felt() #116
    │   ├── decls[112] > type:
    │   │   ├── name: Dock #117
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[113] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #118
    │   ├── decls[114] > verb:
    │   │   └── signature: @primitives$Unit bound() #119
    │   ├── decls[115] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #120
    │   ├── decls[116] > verb:
    │   │   └── signature: @primitives$Unit shared() #121
    │   ├── decls[117] > verb:
    │   │   └── signature: @primitives$Unit arms() #122
    │   ├── decls[118] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #123
    │   └── decls[119] > verb:
    │       └── signature: @primitives$Unit settledFirst() #124
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #125
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #126
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #127
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #128
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #129
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #130
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #131
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #132
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #133
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #134
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #135
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #136
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #137
        ├── decls[13] > type:
        │   ├── name: Shape #138
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #139
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #140
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #141
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #142
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #143
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #144
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #145
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #146
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #147
        └── decls[23] > verb:
            └── signature: implicit @primitives$String(shapes$Vec2) #148
