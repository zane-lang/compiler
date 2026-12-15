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
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[^T], @concepts$Block[T]) #5
    │   ├── decls[5] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[&T], @concepts$Block[&T]) #6
    │   ├── decls[6] > verb:
    │   │   └── signature: @primitives$I64 lit() #7
    │   ├── decls[7] > verb:
    │   │   └── signature: &app$Lamp brightest(&@primitives$ListRef[&app$Lamp], &app$Lamp) #8
    │   ├── decls[8] > verb:
    │   │   └── signature: @primitives$I64 passedOn(@primitives$I64) #9
    │   ├── decls[9] > verb:
    │   │   └── signature: @primitives$I64 tallied() #10
    │   ├── decls[10] > type:
    │   │   ├── name: Gauge #15
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[11] > verb:
    │   │   └── signature: Gauge(@primitives$I64) #16
    │   ├── decls[12] > type:
    │   │   ├── name: Crate #17
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[13] > verb:
    │   │   └── signature: Crate(^T) #18
    │   ├── decls[14] > type:
    │   │   ├── name: Slot #19
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[15] > verb:
    │   │   └── signature: Slot(T) #20
    │   ├── decls[16] > type:
    │   │   ├── name: Pointer #21
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[17] > verb:
    │   │   └── signature: Pointer(&T) #22
    │   ├── decls[18] > verb:
    │   │   └── signature: ^app$Crate[T] packed(^T) #23
    │   ├── decls[19] > verb:
    │   │   └── signature: app$Slot[T] slotted(T) #24
    │   ├── decls[20] > verb:
    │   │   └── signature: @primitives$I64 touched(&T) #25
    │   ├── decls[21] > verb:
    │   │   └── signature: ^app$Crate[T] widened(T) #26
    │   ├── decls[22] > verb:
    │   │   └── signature: @primitives$I64 forwarded(&T) #27
    │   ├── decls[23] > verb:
    │   │   └── signature: @primitives$I64 anywhere(&T) #28
    │   ├── decls[24] > verb:
    │   │   └── signature: @primitives$I64 counted(T) #29
    │   ├── decls[25] > verb:
    │   │   └── signature: @primitives$I64 weighed(this S) #30
    │   ├── decls[26] > verb:
    │   │   └── signature: @primitives$Unit kinds() #31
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
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #38
    │   ├── decls[34] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #39
    │   ├── decls[35] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #40
    │   ├── decls[36] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #41
    │   ├── decls[37] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #42
    │   ├── decls[38] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #43
    │   ├── decls[39] > type:
    │   │   ├── name: Pair #44
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[40] > verb:
    │   │   └── signature: Pair(T, T) #45
    │   ├── decls[41] > verb:
    │   │   └── signature: T sum(app$Pair[T]) #46
    │   ├── decls[42] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #47
    │   ├── decls[43] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #48
    │   ├── decls[44] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #49
    │   ├── decls[45] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #50
    │   ├── decls[46] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #51
    │   ├── decls[47] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #52
    │   ├── decls[48] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #53
    │   ├── decls[49] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #54
    │   ├── decls[50] > type:
    │   │   ├── name: Crew #55
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[51] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #56
    │   ├── decls[52] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #57
    │   ├── decls[53] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #58
    │   ├── decls[54] > type:
    │   │   ├── name: Holder #59
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[55] > verb:
    │   │   └── signature: Holder(T) #60
    │   ├── decls[56] > verb:
    │   │   └── signature: ^T relayed(^T) #61
    │   ├── decls[57] > verb:
    │   │   └── signature: ^T zeroed(T) #62
    │   ├── decls[58] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #63
    │   ├── decls[59] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #64
    │   ├── decls[60] > verb:
    │   │   └── signature: T twice(T) #65
    │   ├── decls[61] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #66
    │   ├── decls[62] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #67
    │   ├── decls[63] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #68
    │   ├── decls[64] > verb:
    │   │   └── signature: Pair.zeros(T Type) #69
    │   ├── decls[65] > type:
    │   │   ├── name: Duo #70
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[66] > type:
    │   │   ├── name: Rack #71
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[67] > type:
    │   │   ├── name: Tally #72
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[68] > verb:
    │   │   └── signature: Rack(T Type) #73
    │   ├── decls[69] > verb:
    │   │   └── signature: Tally(T Type or #Type, n @concepts$Int) #74
    │   ├── decls[70] > verb:
    │   │   └── signature: Tally(&T #Type, n @concepts$Int) #75
    │   ├── decls[71] > type:
    │   │   ├── name: Grid #76
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[72] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #77
    │   ├── decls[73] > verb:
    │   │   └── signature: @primitives$Unit racks() #78
    │   ├── decls[74] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #79
    │   ├── decls[75] > verb:
    │   │   └── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #80
    │   ├── decls[76] > verb:
    │   │   └── signature: T zeroOf(T Type) #81
    │   ├── decls[77] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Type or #Type) #82
    │   ├── decls[78] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #83
    │   ├── decls[79] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Type or #Type) mut #84
    │   ├── decls[80] > verb:
    │   │   └── signature: T unusedZero(T Type) #85
    │   ├── decls[81] > verb:
    │   │   └── signature: @primitives$Unit takers() #86
    │   ├── decls[82] > type:
    │   │   ├── name: Steps #87
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[83] > verb:
    │   │   └── signature: Steps() #88
    │   ├── decls[84] > verb:
    │   │   └── signature: @primitives$Unit drives() #89
    │   ├── decls[85] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #90
    │   ├── decls[86] > verb:
    │   │   └── signature: @primitives$I64 spun() #91
    │   ├── decls[87] > type:
    │   │   ├── name: Mark #92
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[88] > verb:
    │   │   └── signature: Mark(@primitives$I64) #93
    │   ├── decls[89] > verb:
    │   │   └── signature: @primitives$I64 markOf(T) #94
    │   ├── decls[90] > verb:
    │   │   └── signature: @primitives$I64 keptOf(&T) #95
    │   ├── decls[91] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(T Type or #Type) #96
    │   ├── decls[92] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(^T #Type) #97
    │   ├── decls[93] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(&T #Type) #98
    │   ├── decls[94] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #99
    │   ├── decls[95] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #100
    │   ├── decls[96] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #101
    │   ├── decls[97] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #102
    │   ├── decls[98] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #103
    │   ├── decls[99] > verb:
    │   │   └── signature: @primitives$Unit modes() #104
    │   ├── decls[100] > type:
    │   │   ├── name: Arrow #105
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[101] > verb:
    │   │   └── signature: Arrow(@primitives$I64) #106
    │   ├── decls[102] > type:
    │   │   ├── name: Armory #107
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[103] > verb:
    │   │   └── signature: Armory(^T #Type) #108
    │   ├── decls[104] > verb:
    │   │   └── signature: Armory(&T #Type) #109
    │   ├── decls[105] > alias:
    │   │   ├── name: Stocked #110
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[106] > alias:
    │   │   ├── name: Lent #111
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[107] > type:
    │   │   ├── name: Vault #112
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[108] > type:
    │   │   ├── name: Quiver #113
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[109] > verb:
    │   │   └── signature: Quiver() #114
    │   ├── decls[110] > type:
    │   │   ├── name: Sheath #115
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[111] > type:
    │   │   ├── name: Pin #116
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[112] > alias:
    │   │   ├── name: Lending #117
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[113] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #118
    │   ├── decls[114] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #119
    │   ├── decls[115] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #120
    │   ├── decls[116] > verb:
    │   │   └── signature: @primitives$Unit ownerLists() #121
    │   ├── decls[117] > type:
    │   │   ├── name: Level #122
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[118] > verb:
    │   │   └── signature: Level(@primitives$I64) #123
    │   ├── decls[119] > type:
    │   │   ├── name: Knob #124
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[120] > verb:
    │   │   └── signature: Knob(app$Level) #125
    │   ├── decls[121] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #126
    │   ├── decls[122] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #127
    │   ├── decls[123] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #128
    │   ├── decls[124] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #129
    │   ├── decls[125] > verb:
    │   │   └── signature: @primitives$Unit looped() #130
    │   ├── decls[126] > type:
    │   │   ├── name: Grip #131
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[127] > verb:
    │   │   └── signature: Grip(&app$Knob) #132
    │   ├── decls[128] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #133
    │   ├── decls[129] > verb:
    │   │   └── signature: @primitives$Unit gripped() #134
    │   ├── decls[130] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #135
    │   ├── decls[131] > verb:
    │   │   └── signature: @primitives$Unit felt() #136
    │   ├── decls[132] > type:
    │   │   ├── name: Dock #137
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[133] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #138
    │   ├── decls[134] > verb:
    │   │   └── signature: @primitives$Unit bound() #139
    │   ├── decls[135] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #140
    │   ├── decls[136] > verb:
    │   │   └── signature: @primitives$Unit shared() #141
    │   ├── decls[137] > verb:
    │   │   └── signature: @primitives$Unit arms() #142
    │   ├── decls[138] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #143
    │   └── decls[139] > verb:
    │       └── signature: @primitives$Unit settledFirst() #144
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #145
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #146
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #147
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #148
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #149
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #150
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #151
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #152
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #153
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #154
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #155
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #156
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #157
        ├── decls[13] > type:
        │   ├── name: Shape #158
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #159
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #160
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #161
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #162
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #163
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #164
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #165
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #166
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #167
        └── decls[23] > verb:
            └── signature: implicit @primitives$String(shapes$Vec2) #168
