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
    │   │   ├── name: Gauge #23
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[20] > verb:
    │   │   └── signature: Gauge(@primitives$I64) #24
    │   ├── decls[21] > type:
    │   │   ├── name: Crate #25
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[22] > verb:
    │   │   └── signature: Crate(^T) #26
    │   ├── decls[23] > type:
    │   │   ├── name: Slot #27
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[24] > verb:
    │   │   └── signature: Slot(T) #28
    │   ├── decls[25] > type:
    │   │   ├── name: Pointer #29
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[26] > verb:
    │   │   └── signature: Pointer(&T) #30
    │   ├── decls[27] > verb:
    │   │   └── signature: ^app$Crate[T] packed(^T) #31
    │   ├── decls[28] > verb:
    │   │   └── signature: app$Slot[T] slotted(T) #32
    │   ├── decls[29] > verb:
    │   │   └── signature: @primitives$I64 touched(&T) #33
    │   ├── decls[30] > verb:
    │   │   └── signature: ^app$Crate[T] widened(T) #34
    │   ├── decls[31] > verb:
    │   │   └── signature: @primitives$I64 forwarded(&T) #35
    │   ├── decls[32] > verb:
    │   │   └── signature: @primitives$I64 anywhere(&T) #36
    │   ├── decls[33] > verb:
    │   │   └── signature: @primitives$I64 counted(T) #37
    │   ├── decls[34] > verb:
    │   │   └── signature: @primitives$I64 weighed(this S) #38
    │   ├── decls[35] > verb:
    │   │   └── signature: @primitives$Unit kinds() #39
    │   ├── decls[36] > alias:
    │   │   ├── name: Int #40
    │   │   └── target: @primitives$I64
    │   ├── decls[37] > alias:
    │   │   ├── name: Float #41
    │   │   └── target: @primitives$F64
    │   ├── decls[38] > alias:
    │   │   ├── name: Bool #42
    │   │   └── target: @primitives$Bool
    │   ├── decls[39] > alias:
    │   │   ├── name: Unit #43
    │   │   └── target: @primitives$Unit
    │   ├── decls[40] > alias:
    │   │   ├── name: String #44
    │   │   └── target: @primitives$String
    │   ├── decls[41] > alias:
    │   │   ├── name: Array #45
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[42] > verb:
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #46
    │   ├── decls[43] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #47
    │   ├── decls[44] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #48
    │   ├── decls[45] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #49
    │   ├── decls[46] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #50
    │   ├── decls[47] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #51
    │   ├── decls[48] > type:
    │   │   ├── name: Pair #52
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[49] > verb:
    │   │   └── signature: Pair(T, T) #53
    │   ├── decls[50] > verb:
    │   │   └── signature: T sum(app$Pair[T]) #54
    │   ├── decls[51] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #55
    │   ├── decls[52] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #56
    │   ├── decls[53] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #57
    │   ├── decls[54] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #58
    │   ├── decls[55] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #59
    │   ├── decls[56] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #60
    │   ├── decls[57] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #61
    │   ├── decls[58] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #62
    │   ├── decls[59] > type:
    │   │   ├── name: Crew #63
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[60] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #64
    │   ├── decls[61] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #65
    │   ├── decls[62] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #66
    │   ├── decls[63] > type:
    │   │   ├── name: Holder #67
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[64] > verb:
    │   │   └── signature: Holder(T) #68
    │   ├── decls[65] > verb:
    │   │   └── signature: ^T relayed(^T) #69
    │   ├── decls[66] > verb:
    │   │   └── signature: ^T zeroed(T) #70
    │   ├── decls[67] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #71
    │   ├── decls[68] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #72
    │   ├── decls[69] > verb:
    │   │   └── signature: T twice(T) #75
    │   ├── decls[70] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #76
    │   ├── decls[71] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #77
    │   ├── decls[72] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #78
    │   ├── decls[73] > type:
    │   │   ├── name: Grain #81
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[74] > verb:
    │   │   └── signature: Grain(@concepts$Int) #82
    │   ├── decls[75] > verb:
    │   │   └── signature: Pair.zeros(T Zeroable) #83
    │   ├── decls[76] > type:
    │   │   ├── name: Duo #84
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[77] > type:
    │   │   ├── name: Rack #85
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[78] > type:
    │   │   ├── name: Tally #86
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[79] > verb:
    │   │   └── signature: Rack(T Type) #87
    │   ├── decls[80] > verb:
    │   │   └── signature: Tally(T Either, n @concepts$Int) #88
    │   ├── decls[81] > verb:
    │   │   └── signature: Tally(&T #Type, n @concepts$Int) #89
    │   ├── decls[82] > type:
    │   │   ├── name: Grid #90
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[83] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #91
    │   ├── decls[84] > verb:
    │   │   └── signature: @primitives$Unit racks() #92
    │   ├── decls[85] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #93
    │   ├── decls[86] > verb:
    │   │   └── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #94
    │   ├── decls[87] > verb:
    │   │   └── signature: T zeroOf(T Zeroable) #95
    │   ├── decls[88] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Either) #96
    │   ├── decls[89] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #97
    │   ├── decls[90] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #98
    │   ├── decls[91] > verb:
    │   │   └── signature: T unusedZero(T Zeroable) #99
    │   ├── decls[92] > verb:
    │   │   └── signature: @primitives$Unit takers() #100
    │   ├── decls[93] > type:
    │   │   ├── name: Steps #101
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[94] > verb:
    │   │   └── signature: Steps() #102
    │   ├── decls[95] > verb:
    │   │   └── signature: @primitives$Unit drives() #103
    │   ├── decls[96] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #104
    │   ├── decls[97] > verb:
    │   │   └── signature: @primitives$I64 spun() #105
    │   ├── decls[98] > type:
    │   │   ├── name: Mark #106
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[99] > verb:
    │   │   └── signature: Mark(@primitives$I64) #107
    │   ├── decls[100] > verb:
    │   │   └── signature: @primitives$I64 markOf(T) #108
    │   ├── decls[101] > verb:
    │   │   └── signature: @primitives$I64 keptOf(&T) #109
    │   ├── decls[102] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(T Either) #110
    │   ├── decls[103] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(^T #Type) #111
    │   ├── decls[104] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(&T #Type) #112
    │   ├── decls[105] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #113
    │   ├── decls[106] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #114
    │   ├── decls[107] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #115
    │   ├── decls[108] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #116
    │   ├── decls[109] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #117
    │   ├── decls[110] > verb:
    │   │   └── signature: @primitives$Unit modes() #118
    │   ├── decls[111] > type:
    │   │   ├── name: Arrow #119
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[112] > verb:
    │   │   └── signature: Arrow(@primitives$I64) #120
    │   ├── decls[113] > type:
    │   │   ├── name: Armory #121
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[114] > verb:
    │   │   └── signature: Armory(^T #Type) #122
    │   ├── decls[115] > verb:
    │   │   └── signature: Armory(&T #Type) #123
    │   ├── decls[116] > alias:
    │   │   ├── name: Stocked #124
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[117] > alias:
    │   │   ├── name: Lent #125
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[118] > type:
    │   │   ├── name: Vault #126
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[119] > type:
    │   │   ├── name: Quiver #127
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[120] > verb:
    │   │   └── signature: Quiver() #128
    │   ├── decls[121] > type:
    │   │   ├── name: Sheath #129
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[122] > type:
    │   │   ├── name: Pin #130
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[123] > alias:
    │   │   ├── name: Lending #131
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[124] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #132
    │   ├── decls[125] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #133
    │   ├── decls[126] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #134
    │   ├── decls[127] > verb:
    │   │   └── signature: @primitives$Unit ownerLists() #135
    │   ├── decls[128] > type:
    │   │   ├── name: Bow #138
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[129] > verb:
    │   │   └── signature: Bow() #139
    │   ├── decls[130] > verb:
    │   │   └── signature: @primitives$Unit fire(this app$Bow) mut #140
    │   ├── decls[131] > verb:
    │   │   └── signature: @primitives$Unit volley(this T) mut #141
    │   ├── decls[132] > type:
    │   │   ├── name: Gunrack #142
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[133] > alias:
    │   │   ├── name: Arrayed #143
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[134] > alias:
    │   │   ├── name: Pointed #144
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[135] > type:
    │   │   ├── name: Scoreboard #148
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[136] > verb:
    │   │   └── signature: Scoreboard() #149
    │   ├── decls[137] > verb:
    │   │   └── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #150
    │   ├── decls[138] > verb:
    │   │   └── signature: T merged(T) #151
    │   ├── decls[139] > verb:
    │   │   └── signature: @primitives$Unit salvo(this T) mut #153
    │   ├── decls[140] > type:
    │   │   ├── name: Medal #156
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[141] > verb:
    │   │   └── signature: Medal(T) #157
    │   ├── decls[142] > verb:
    │   │   └── signature: @primitives$Unit shine(this app$Medal[T]) #158
    │   ├── decls[143] > verb:
    │   │   └── signature: @primitives$Unit buffed(T) #159
    │   ├── decls[144] > type:
    │   │   ├── name: Stag #164
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[145] > verb:
    │   │   └── signature: Stag() #165
    │   ├── decls[146] > verb:
    │   │   └── signature: @primitives$Unit spotted(this app$Stag) #166
    │   ├── decls[147] > type:
    │   │   ├── name: Longbow #167
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[148] > verb:
    │   │   └── signature: Longbow() #168
    │   ├── decls[149] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Longbow, U) #169
    │   ├── decls[150] > verb:
    │   │   └── signature: @primitives$Unit volleyAt(this T, U) #170
    │   ├── decls[151] > type:
    │   │   ├── name: Javelin #172
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[152] > verb:
    │   │   └── signature: Javelin() #173
    │   ├── decls[153] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Javelin, U) #174
    │   ├── decls[154] > type:
    │   │   ├── name: Ruler #177
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[155] > verb:
    │   │   └── signature: Ruler() #178
    │   ├── decls[156] > verb:
    │   │   └── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #179
    │   ├── decls[157] > verb:
    │   │   └── signature: @primitives$Unit measured(T) #180
    │   ├── decls[158] > type:
    │   │   ├── name: Counted #183
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[159] > verb:
    │   │   └── signature: Counted(@concepts$Int) #184
    │   ├── decls[160] > verb:
    │   │   └── signature: T fromZero(T FromLiteral) #185
    │   ├── decls[161] > type:
    │   │   ├── name: Inn #188
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[162] > verb:
    │   │   └── signature: Inn() #189
    │   ├── decls[163] > verb:
    │   │   └── signature: @primitives$Unit host(this app$Inn, U Type) #190
    │   ├── decls[164] > verb:
    │   │   └── signature: @primitives$Unit lodged(T) #191
    │   ├── decls[165] > verb:
    │   │   └── signature: Inn.cap() #194
    │   ├── decls[166] > verb:
    │   │   └── signature: @primitives$I64 capOf(T Capped) #195
    │   ├── decls[167] > verb:
    │   │   └── signature: Inn.vacancy() #196
    │   ├── decls[168] > verb:
    │   │   └── signature: @primitives$Unit armed() #197
    │   ├── decls[169] > type:
    │   │   ├── name: Level #198
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[170] > verb:
    │   │   └── signature: Level(@primitives$I64) #199
    │   ├── decls[171] > type:
    │   │   ├── name: Knob #200
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[172] > verb:
    │   │   └── signature: Knob(app$Level) #201
    │   ├── decls[173] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #202
    │   ├── decls[174] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #203
    │   ├── decls[175] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #204
    │   ├── decls[176] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #205
    │   ├── decls[177] > verb:
    │   │   └── signature: @primitives$Unit looped() #206
    │   ├── decls[178] > type:
    │   │   ├── name: Grip #207
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[179] > verb:
    │   │   └── signature: Grip(&app$Knob) #208
    │   ├── decls[180] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #209
    │   ├── decls[181] > verb:
    │   │   └── signature: @primitives$Unit gripped() #210
    │   ├── decls[182] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #211
    │   ├── decls[183] > verb:
    │   │   └── signature: @primitives$Unit felt() #212
    │   ├── decls[184] > type:
    │   │   ├── name: Dock #213
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[185] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #214
    │   ├── decls[186] > verb:
    │   │   └── signature: @primitives$Unit bound() #215
    │   ├── decls[187] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #216
    │   ├── decls[188] > verb:
    │   │   └── signature: @primitives$Unit shared() #217
    │   ├── decls[189] > verb:
    │   │   └── signature: @primitives$Unit arms() #218
    │   ├── decls[190] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #219
    │   └── decls[191] > verb:
    │       └── signature: @primitives$Unit settledFirst() #220
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #221
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #222
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #223
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #224
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #225
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #226
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #227
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #228
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #229
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #230
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #231
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #232
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #233
        ├── decls[13] > type:
        │   ├── name: Shape #234
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #235
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #236
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #237
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #238
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #239
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #240
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #241
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #242
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #243
        └── decls[23] > verb:
            └── signature: implicit @primitives$String(shapes$Vec2) #244
