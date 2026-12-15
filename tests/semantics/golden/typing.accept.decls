└── program:
    ├── packages[0] > package:
    │   ├── name: app
    │   ├── decls[0] > type:
    │   │   ├── name: Organ #1
    │   │   ├── kind: reference
    │   │   └── struct[0]: _pipes : @primitives$I64
    │   ├── decls[1] > verb:
    │   │   └── signature: Organ() #2
    │   ├── decls[2] > verb:
    │   │   └── signature: Organ.stops() #3
    │   ├── decls[3] > verb:
    │   │   └── signature: Organ.built() #4
    │   ├── decls[4] > verb:
    │   │   └── signature: Organ.doubled(@primitives$I64) #5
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
    │   │   └── signature: Console(^app$Pedal) #8
    │   ├── decls[8] > verb:
    │   │   └── signature: @primitives$Unit voiced() #9
    │   ├── decls[9] > verb:
    │   │   └── signature: @primitives$I64 summed(@primitives$I64) #10
    │   ├── decls[10] > type:
    │   │   ├── name: Lamp #11
    │   │   ├── kind: reference
    │   │   └── struct[0]: watts : @primitives$I64
    │   ├── decls[11] > verb:
    │   │   └── signature: Lamp(@primitives$I64) #12
    │   ├── decls[12] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[T], @concepts$Block[T]) #13
    │   ├── decls[13] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[^T], @concepts$Block[T]) #14
    │   ├── decls[14] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[&T], @concepts$Block[&T]) #15
    │   ├── decls[15] > verb:
    │   │   └── signature: @primitives$I64 lit() #16
    │   ├── decls[16] > verb:
    │   │   └── signature: &app$Lamp brightest(&@primitives$ListRef[&app$Lamp], &app$Lamp) #17
    │   ├── decls[17] > verb:
    │   │   └── signature: @primitives$I64 passedOn(@primitives$I64) #18
    │   ├── decls[18] > verb:
    │   │   └── signature: @primitives$I64 tallied() #19
    │   ├── decls[19] > type:
    │   │   ├── name: Gauge #24
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[20] > verb:
    │   │   └── signature: Gauge(@primitives$I64) #25
    │   ├── decls[21] > type:
    │   │   ├── name: Crate #26
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[22] > verb:
    │   │   └── signature: Crate(^T) #27
    │   ├── decls[23] > type:
    │   │   ├── name: Slot #28
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[24] > verb:
    │   │   └── signature: Slot(T) #29
    │   ├── decls[25] > type:
    │   │   ├── name: Pointer #30
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[26] > verb:
    │   │   └── signature: Pointer(&T) #31
    │   ├── decls[27] > verb:
    │   │   └── signature: ^app$Crate[T] packed(^T) #32
    │   ├── decls[28] > verb:
    │   │   └── signature: app$Slot[T] slotted(T) #33
    │   ├── decls[29] > verb:
    │   │   └── signature: @primitives$I64 touched(&T) #34
    │   ├── decls[30] > verb:
    │   │   └── signature: ^app$Crate[T] widened(T) #35
    │   ├── decls[31] > verb:
    │   │   └── signature: @primitives$I64 forwarded(&T) #36
    │   ├── decls[32] > verb:
    │   │   └── signature: @primitives$I64 anywhere(&T) #37
    │   ├── decls[33] > verb:
    │   │   └── signature: @primitives$I64 counted(T) #38
    │   ├── decls[34] > verb:
    │   │   └── signature: @primitives$I64 weighed(this S) #39
    │   ├── decls[35] > verb:
    │   │   └── signature: @primitives$Unit kinds() #40
    │   ├── decls[36] > alias:
    │   │   ├── name: Int #41
    │   │   └── target: @primitives$I64
    │   ├── decls[37] > alias:
    │   │   ├── name: Float #42
    │   │   └── target: @primitives$F64
    │   ├── decls[38] > alias:
    │   │   ├── name: Bool #43
    │   │   └── target: @primitives$Bool
    │   ├── decls[39] > alias:
    │   │   ├── name: Unit #44
    │   │   └── target: @primitives$Unit
    │   ├── decls[40] > alias:
    │   │   ├── name: String #45
    │   │   └── target: @primitives$String
    │   ├── decls[41] > alias:
    │   │   ├── name: Array #46
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[42] > verb:
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #47
    │   ├── decls[43] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #48
    │   ├── decls[44] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #49
    │   ├── decls[45] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #50
    │   ├── decls[46] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #51
    │   ├── decls[47] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #52
    │   ├── decls[48] > type:
    │   │   ├── name: Pair #53
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[49] > verb:
    │   │   └── signature: Pair(T, T) #54
    │   ├── decls[50] > verb:
    │   │   └── signature: T sum(app$Pair[T]) #55
    │   ├── decls[51] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #56
    │   ├── decls[52] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #57
    │   ├── decls[53] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #58
    │   ├── decls[54] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #59
    │   ├── decls[55] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #60
    │   ├── decls[56] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #61
    │   ├── decls[57] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #62
    │   ├── decls[58] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #63
    │   ├── decls[59] > type:
    │   │   ├── name: Crew #64
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[60] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #65
    │   ├── decls[61] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #66
    │   ├── decls[62] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #67
    │   ├── decls[63] > type:
    │   │   ├── name: Holder #68
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[64] > verb:
    │   │   └── signature: Holder(T) #69
    │   ├── decls[65] > verb:
    │   │   └── signature: ^T relayed(^T) #70
    │   ├── decls[66] > verb:
    │   │   └── signature: ^T zeroed(T) #71
    │   ├── decls[67] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #72
    │   ├── decls[68] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #73
    │   ├── decls[69] > verb:
    │   │   └── signature: T twice(T) #76
    │   ├── decls[70] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #77
    │   ├── decls[71] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #78
    │   ├── decls[72] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #79
    │   ├── decls[73] > verb:
    │   │   └── signature: Pair.zeros(T Type) #80
    │   ├── decls[74] > type:
    │   │   ├── name: Duo #81
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[75] > type:
    │   │   ├── name: Rack #82
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[76] > type:
    │   │   ├── name: Tally #83
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[77] > verb:
    │   │   └── signature: Rack(T Type) #84
    │   ├── decls[78] > verb:
    │   │   └── signature: Tally(T Type or #Type, n @concepts$Int) #85
    │   ├── decls[79] > verb:
    │   │   └── signature: Tally(&T #Type, n @concepts$Int) #86
    │   ├── decls[80] > type:
    │   │   ├── name: Grid #87
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[81] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #88
    │   ├── decls[82] > verb:
    │   │   └── signature: @primitives$Unit racks() #89
    │   ├── decls[83] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #90
    │   ├── decls[84] > verb:
    │   │   └── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #91
    │   ├── decls[85] > verb:
    │   │   └── signature: T zeroOf(T Type) #92
    │   ├── decls[86] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Type or #Type) #93
    │   ├── decls[87] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #94
    │   ├── decls[88] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Type or #Type) mut #95
    │   ├── decls[89] > verb:
    │   │   └── signature: T unusedZero(T Type) #96
    │   ├── decls[90] > verb:
    │   │   └── signature: @primitives$Unit takers() #97
    │   ├── decls[91] > type:
    │   │   ├── name: Steps #98
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[92] > verb:
    │   │   └── signature: Steps() #99
    │   ├── decls[93] > verb:
    │   │   └── signature: @primitives$Unit drives() #100
    │   ├── decls[94] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #101
    │   ├── decls[95] > verb:
    │   │   └── signature: @primitives$I64 spun() #102
    │   ├── decls[96] > type:
    │   │   ├── name: Mark #103
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[97] > verb:
    │   │   └── signature: Mark(@primitives$I64) #104
    │   ├── decls[98] > verb:
    │   │   └── signature: @primitives$I64 markOf(T) #105
    │   ├── decls[99] > verb:
    │   │   └── signature: @primitives$I64 keptOf(&T) #106
    │   ├── decls[100] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(T Type or #Type) #107
    │   ├── decls[101] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(^T #Type) #108
    │   ├── decls[102] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(&T #Type) #109
    │   ├── decls[103] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #110
    │   ├── decls[104] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #111
    │   ├── decls[105] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #112
    │   ├── decls[106] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #113
    │   ├── decls[107] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #114
    │   ├── decls[108] > verb:
    │   │   └── signature: @primitives$Unit modes() #115
    │   ├── decls[109] > type:
    │   │   ├── name: Arrow #116
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[110] > verb:
    │   │   └── signature: Arrow(@primitives$I64) #117
    │   ├── decls[111] > type:
    │   │   ├── name: Armory #118
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[112] > verb:
    │   │   └── signature: Armory(^T #Type) #119
    │   ├── decls[113] > verb:
    │   │   └── signature: Armory(&T #Type) #120
    │   ├── decls[114] > alias:
    │   │   ├── name: Stocked #121
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[115] > alias:
    │   │   ├── name: Lent #122
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[116] > type:
    │   │   ├── name: Vault #123
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[117] > type:
    │   │   ├── name: Quiver #124
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[118] > verb:
    │   │   └── signature: Quiver() #125
    │   ├── decls[119] > type:
    │   │   ├── name: Sheath #126
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[120] > type:
    │   │   ├── name: Pin #127
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[121] > alias:
    │   │   ├── name: Lending #128
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[122] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #129
    │   ├── decls[123] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #130
    │   ├── decls[124] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #131
    │   ├── decls[125] > verb:
    │   │   └── signature: @primitives$Unit ownerLists() #132
    │   ├── decls[126] > type:
    │   │   ├── name: Bow #135
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[127] > verb:
    │   │   └── signature: Bow() #136
    │   ├── decls[128] > verb:
    │   │   └── signature: @primitives$Unit fire(this app$Bow) mut #137
    │   ├── decls[129] > verb:
    │   │   └── signature: @primitives$Unit volley(this T) mut #138
    │   ├── decls[130] > type:
    │   │   ├── name: Gunrack #139
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[131] > alias:
    │   │   ├── name: Arrayed #140
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[132] > alias:
    │   │   ├── name: Pointed #141
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[133] > type:
    │   │   ├── name: Scoreboard #145
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[134] > verb:
    │   │   └── signature: Scoreboard() #146
    │   ├── decls[135] > verb:
    │   │   └── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #147
    │   ├── decls[136] > verb:
    │   │   └── signature: T merged(T) #148
    │   ├── decls[137] > verb:
    │   │   └── signature: @primitives$Unit salvo(this T) mut #150
    │   ├── decls[138] > type:
    │   │   ├── name: Medal #153
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[139] > verb:
    │   │   └── signature: Medal(T) #154
    │   ├── decls[140] > verb:
    │   │   └── signature: @primitives$Unit shine(this app$Medal[T]) #155
    │   ├── decls[141] > verb:
    │   │   └── signature: @primitives$Unit buffed(T) #156
    │   ├── decls[142] > verb:
    │   │   └── signature: @primitives$Unit armed() #157
    │   ├── decls[143] > type:
    │   │   ├── name: Level #158
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[144] > verb:
    │   │   └── signature: Level(@primitives$I64) #159
    │   ├── decls[145] > type:
    │   │   ├── name: Knob #160
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[146] > verb:
    │   │   └── signature: Knob(app$Level) #161
    │   ├── decls[147] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #162
    │   ├── decls[148] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #163
    │   ├── decls[149] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #164
    │   ├── decls[150] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #165
    │   ├── decls[151] > verb:
    │   │   └── signature: @primitives$Unit looped() #166
    │   ├── decls[152] > type:
    │   │   ├── name: Grip #167
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[153] > verb:
    │   │   └── signature: Grip(&app$Knob) #168
    │   ├── decls[154] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #169
    │   ├── decls[155] > verb:
    │   │   └── signature: @primitives$Unit gripped() #170
    │   ├── decls[156] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #171
    │   ├── decls[157] > verb:
    │   │   └── signature: @primitives$Unit felt() #172
    │   ├── decls[158] > type:
    │   │   ├── name: Dock #173
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[159] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #174
    │   ├── decls[160] > verb:
    │   │   └── signature: @primitives$Unit bound() #175
    │   ├── decls[161] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #176
    │   ├── decls[162] > verb:
    │   │   └── signature: @primitives$Unit shared() #177
    │   ├── decls[163] > verb:
    │   │   └── signature: @primitives$Unit arms() #178
    │   ├── decls[164] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #179
    │   └── decls[165] > verb:
    │       └── signature: @primitives$Unit settledFirst() #180
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #181
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #182
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #183
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #184
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #185
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #186
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #187
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #188
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #189
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #190
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #191
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #192
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #193
        ├── decls[13] > type:
        │   ├── name: Shape #194
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #195
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #196
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #197
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #198
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #199
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #200
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #201
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #202
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #203
        └── decls[23] > verb:
            └── signature: implicit @primitives$String(shapes$Vec2) #204
