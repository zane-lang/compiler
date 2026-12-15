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
    │   │   └── signature: @primitives$I64 sided(T, U) #113
    │   ├── decls[106] > verb:
    │   │   └── signature: @primitives$I64 sided(U, T) #114
    │   ├── decls[107] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #115
    │   ├── decls[108] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #116
    │   ├── decls[109] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #117
    │   ├── decls[110] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #118
    │   ├── decls[111] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #119
    │   ├── decls[112] > verb:
    │   │   └── signature: @primitives$Unit modes() #120
    │   ├── decls[113] > type:
    │   │   ├── name: Arrow #121
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[114] > verb:
    │   │   └── signature: Arrow(@primitives$I64) #122
    │   ├── decls[115] > type:
    │   │   ├── name: Armory #123
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[116] > verb:
    │   │   └── signature: Armory(^T #Type) #124
    │   ├── decls[117] > verb:
    │   │   └── signature: Armory(&T #Type) #125
    │   ├── decls[118] > alias:
    │   │   ├── name: Stocked #126
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[119] > alias:
    │   │   ├── name: Lent #127
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[120] > type:
    │   │   ├── name: Vault #128
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[121] > type:
    │   │   ├── name: Quiver #129
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[122] > verb:
    │   │   └── signature: Quiver() #130
    │   ├── decls[123] > type:
    │   │   ├── name: Sheath #131
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[124] > type:
    │   │   ├── name: Pin #132
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[125] > alias:
    │   │   ├── name: Lending #133
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[126] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #134
    │   ├── decls[127] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #135
    │   ├── decls[128] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #136
    │   ├── decls[129] > verb:
    │   │   └── signature: @primitives$Unit ownerLists() #137
    │   ├── decls[130] > type:
    │   │   ├── name: Bow #140
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[131] > verb:
    │   │   └── signature: Bow() #141
    │   ├── decls[132] > verb:
    │   │   └── signature: @primitives$Unit fire(this app$Bow) mut #142
    │   ├── decls[133] > verb:
    │   │   └── signature: @primitives$Unit volley(this T) mut #143
    │   ├── decls[134] > type:
    │   │   ├── name: Gunrack #144
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[135] > alias:
    │   │   ├── name: Arrayed #145
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[136] > alias:
    │   │   ├── name: Pointed #146
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[137] > type:
    │   │   ├── name: Scoreboard #150
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[138] > verb:
    │   │   └── signature: Scoreboard() #151
    │   ├── decls[139] > verb:
    │   │   └── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #152
    │   ├── decls[140] > verb:
    │   │   └── signature: T merged(T) #153
    │   ├── decls[141] > verb:
    │   │   └── signature: @primitives$Unit salvo(this T) mut #155
    │   ├── decls[142] > type:
    │   │   ├── name: Medal #158
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[143] > verb:
    │   │   └── signature: Medal(T) #159
    │   ├── decls[144] > verb:
    │   │   └── signature: @primitives$Unit shine(this app$Medal[T]) #160
    │   ├── decls[145] > verb:
    │   │   └── signature: @primitives$Unit buffed(T) #161
    │   ├── decls[146] > type:
    │   │   ├── name: Stag #166
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[147] > verb:
    │   │   └── signature: Stag() #167
    │   ├── decls[148] > verb:
    │   │   └── signature: @primitives$Unit spotted(this app$Stag) #168
    │   ├── decls[149] > type:
    │   │   ├── name: Longbow #169
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[150] > verb:
    │   │   └── signature: Longbow() #170
    │   ├── decls[151] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Longbow, U) #171
    │   ├── decls[152] > verb:
    │   │   └── signature: @primitives$Unit volleyAt(this T, U) #172
    │   ├── decls[153] > type:
    │   │   ├── name: Javelin #174
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[154] > verb:
    │   │   └── signature: Javelin() #175
    │   ├── decls[155] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Javelin, U) #176
    │   ├── decls[156] > type:
    │   │   ├── name: Ruler #179
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[157] > verb:
    │   │   └── signature: Ruler() #180
    │   ├── decls[158] > verb:
    │   │   └── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #181
    │   ├── decls[159] > verb:
    │   │   └── signature: @primitives$Unit measured(T) #182
    │   ├── decls[160] > type:
    │   │   ├── name: Counted #185
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[161] > verb:
    │   │   └── signature: Counted(@concepts$Int) #186
    │   ├── decls[162] > verb:
    │   │   └── signature: T fromZero(T FromLiteral) #187
    │   ├── decls[163] > type:
    │   │   ├── name: Inn #190
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[164] > verb:
    │   │   └── signature: Inn() #191
    │   ├── decls[165] > verb:
    │   │   └── signature: @primitives$Unit host(this app$Inn, U Type) #192
    │   ├── decls[166] > verb:
    │   │   └── signature: @primitives$Unit lodged(T) #193
    │   ├── decls[167] > verb:
    │   │   └── signature: Inn.cap() #196
    │   ├── decls[168] > verb:
    │   │   └── signature: @primitives$I64 capOf(T Capped) #197
    │   ├── decls[169] > type:
    │   │   ├── name: Saber #206
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[170] > verb:
    │   │   └── signature: Saber() #207
    │   ├── decls[171] > verb:
    │   │   └── signature: @primitives$Unit cut(this app$Saber, U) #208
    │   ├── decls[172] > verb:
    │   │   └── signature: @primitives$Unit slashed(T) #209
    │   ├── decls[173] > verb:
    │   │   └── signature: @primitives$Unit buffedUp(T) #217
    │   ├── decls[174] > verb:
    │   │   └── signature: @primitives$Unit glazed(T) #218
    │   ├── decls[175] > verb:
    │   │   └── signature: @primitives$Unit varnished(T) #221
    │   ├── decls[176] > type:
    │   │   ├── name: Brooch #222
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[177] > verb:
    │   │   └── signature: Brooch() #223
    │   ├── decls[178] > verb:
    │   │   └── signature: @primitives$Unit burnish(this app$Brooch) #224
    │   ├── decls[179] > verb:
    │   │   └── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #225
    │   ├── decls[180] > verb:
    │   │   └── signature: @primitives$Unit combed(T) #230
    │   ├── decls[181] > verb:
    │   │   └── signature: @primitives$Unit grained(T) #231
    │   ├── decls[182] > type:
    │   │   ├── name: Plank #232
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[183] > verb:
    │   │   └── signature: Plank() #233
    │   ├── decls[184] > verb:
    │   │   └── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #234
    │   ├── decls[185] > verb:
    │   │   └── signature: Inn.vacancy() #235
    │   ├── decls[186] > verb:
    │   │   └── signature: @primitives$Unit armed() #236
    │   ├── decls[187] > type:
    │   │   ├── name: Level #237
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[188] > verb:
    │   │   └── signature: Level(@primitives$I64) #238
    │   ├── decls[189] > type:
    │   │   ├── name: Knob #239
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[190] > verb:
    │   │   └── signature: Knob(app$Level) #240
    │   ├── decls[191] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #241
    │   ├── decls[192] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #242
    │   ├── decls[193] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #243
    │   ├── decls[194] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #244
    │   ├── decls[195] > verb:
    │   │   └── signature: @primitives$Unit looped() #245
    │   ├── decls[196] > type:
    │   │   ├── name: Grip #246
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[197] > verb:
    │   │   └── signature: Grip(&app$Knob) #247
    │   ├── decls[198] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #248
    │   ├── decls[199] > verb:
    │   │   └── signature: @primitives$Unit gripped() #249
    │   ├── decls[200] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #250
    │   ├── decls[201] > verb:
    │   │   └── signature: @primitives$Unit felt() #251
    │   ├── decls[202] > type:
    │   │   ├── name: Dock #252
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[203] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #253
    │   ├── decls[204] > verb:
    │   │   └── signature: @primitives$Unit bound() #254
    │   ├── decls[205] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #255
    │   ├── decls[206] > verb:
    │   │   └── signature: @primitives$Unit shared() #256
    │   ├── decls[207] > verb:
    │   │   └── signature: @primitives$Unit arms() #257
    │   ├── decls[208] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #258
    │   └── decls[209] > verb:
    │       └── signature: @primitives$Unit settledFirst() #259
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #260
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #261
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #262
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #263
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #264
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #265
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #266
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #267
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #268
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #269
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #270
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #271
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #272
        ├── decls[13] > type:
        │   ├── name: Shape #273
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #274
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #275
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #276
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #277
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #278
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #279
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #280
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #281
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #282
        └── decls[23] > verb:
            └── signature: implicit @primitives$String(shapes$Vec2) #283
