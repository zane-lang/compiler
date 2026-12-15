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
    │   ├── decls[9] > type:
    │   │   ├── name: Lute #12
    │   │   ├── kind: value
    │   │   └── struct[0]: courses : @primitives$I64
    │   ├── decls[10] > verb:
    │   │   └── signature: Lute() #13
    │   ├── decls[11] > constant:
    │   │   ├── name: Lute.pitch #14
    │   │   └── type: @primitives$I64
    │   ├── decls[12] > constant:
    │   │   ├── name: Lute.maker #15
    │   │   └── type: @primitives$String
    │   ├── decls[13] > verb:
    │   │   └── signature: @primitives$I64 pitchOf(T) #16
    │   ├── decls[14] > verb:
    │   │   └── signature: @primitives$Unit tuned() #17
    │   ├── decls[15] > verb:
    │   │   └── signature: @primitives$I64 summed(@primitives$I64) #18
    │   ├── decls[16] > type:
    │   │   ├── name: Lamp #19
    │   │   ├── kind: reference
    │   │   └── struct[0]: watts : @primitives$I64
    │   ├── decls[17] > verb:
    │   │   └── signature: Lamp(@primitives$I64) #20
    │   ├── decls[18] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[T], @concepts$Block[T]) #21
    │   ├── decls[19] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[^T], @concepts$Block[T]) #22
    │   ├── decls[20] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[&T], @concepts$Block[&T]) #23
    │   ├── decls[21] > verb:
    │   │   └── signature: @primitives$I64 lit() #24
    │   ├── decls[22] > verb:
    │   │   └── signature: &app$Lamp brightest(&@primitives$ListRef[&app$Lamp], &app$Lamp) #25
    │   ├── decls[23] > verb:
    │   │   └── signature: @primitives$I64 passedOn(@primitives$I64) #26
    │   ├── decls[24] > verb:
    │   │   └── signature: @primitives$I64 tallied() #27
    │   ├── decls[25] > type:
    │   │   ├── name: Gauge #31
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[26] > verb:
    │   │   └── signature: Gauge(@primitives$I64) #32
    │   ├── decls[27] > type:
    │   │   ├── name: Crate #33
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[28] > verb:
    │   │   └── signature: Crate(^T) #34
    │   ├── decls[29] > type:
    │   │   ├── name: Slot #35
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[30] > verb:
    │   │   └── signature: Slot(T) #36
    │   ├── decls[31] > type:
    │   │   ├── name: Pointer #37
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[32] > verb:
    │   │   └── signature: Pointer(&T) #38
    │   ├── decls[33] > verb:
    │   │   └── signature: ^app$Crate[T] packed(^T) #39
    │   ├── decls[34] > verb:
    │   │   └── signature: app$Slot[T] slotted(T) #40
    │   ├── decls[35] > verb:
    │   │   └── signature: @primitives$I64 touched(&T) #41
    │   ├── decls[36] > verb:
    │   │   └── signature: ^app$Crate[T] widened(T) #42
    │   ├── decls[37] > verb:
    │   │   └── signature: @primitives$I64 forwarded(&T) #43
    │   ├── decls[38] > verb:
    │   │   └── signature: @primitives$I64 anywhere(&T) #44
    │   ├── decls[39] > verb:
    │   │   └── signature: @primitives$I64 counted(T) #45
    │   ├── decls[40] > verb:
    │   │   └── signature: @primitives$I64 weighed(this S) #46
    │   ├── decls[41] > verb:
    │   │   └── signature: @primitives$Unit kinds() #47
    │   ├── decls[42] > alias:
    │   │   ├── name: Int #48
    │   │   └── target: @primitives$I64
    │   ├── decls[43] > alias:
    │   │   ├── name: Float #49
    │   │   └── target: @primitives$F64
    │   ├── decls[44] > alias:
    │   │   ├── name: Bool #50
    │   │   └── target: @primitives$Bool
    │   ├── decls[45] > alias:
    │   │   ├── name: Unit #51
    │   │   └── target: @primitives$Unit
    │   ├── decls[46] > alias:
    │   │   ├── name: String #52
    │   │   └── target: @primitives$String
    │   ├── decls[47] > alias:
    │   │   ├── name: Array #53
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[48] > verb:
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #54
    │   ├── decls[49] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #55
    │   ├── decls[50] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #56
    │   ├── decls[51] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #57
    │   ├── decls[52] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #58
    │   ├── decls[53] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #59
    │   ├── decls[54] > type:
    │   │   ├── name: Pair #60
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[55] > verb:
    │   │   └── signature: Pair(T, T) #61
    │   ├── decls[56] > verb:
    │   │   └── signature: T sum(app$Pair[T]) #62
    │   ├── decls[57] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #63
    │   ├── decls[58] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #64
    │   ├── decls[59] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #65
    │   ├── decls[60] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #66
    │   ├── decls[61] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #67
    │   ├── decls[62] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #68
    │   ├── decls[63] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #69
    │   ├── decls[64] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #70
    │   ├── decls[65] > type:
    │   │   ├── name: Crew #71
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[66] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #72
    │   ├── decls[67] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #73
    │   ├── decls[68] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #74
    │   ├── decls[69] > type:
    │   │   ├── name: Holder #75
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[70] > verb:
    │   │   └── signature: Holder(T) #76
    │   ├── decls[71] > verb:
    │   │   └── signature: ^T relayed(^T) #77
    │   ├── decls[72] > verb:
    │   │   └── signature: ^T zeroed(T) #78
    │   ├── decls[73] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #79
    │   ├── decls[74] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #80
    │   ├── decls[75] > verb:
    │   │   └── signature: T twice(T) #83
    │   ├── decls[76] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #84
    │   ├── decls[77] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #85
    │   ├── decls[78] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #86
    │   ├── decls[79] > type:
    │   │   ├── name: Grain #89
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[80] > verb:
    │   │   └── signature: Grain(@concepts$Int) #90
    │   ├── decls[81] > verb:
    │   │   └── signature: Pair.zeros(T Zeroable) #91
    │   ├── decls[82] > type:
    │   │   ├── name: Duo #92
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[83] > type:
    │   │   ├── name: Rack #93
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[84] > type:
    │   │   ├── name: Tally #94
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[85] > verb:
    │   │   └── signature: Rack(T Type) #95
    │   ├── decls[86] > verb:
    │   │   └── signature: Tally(T Either, n @concepts$Int) #96
    │   ├── decls[87] > verb:
    │   │   └── signature: Tally(&T #Type, n @concepts$Int) #97
    │   ├── decls[88] > type:
    │   │   ├── name: Grid #98
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[89] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #99
    │   ├── decls[90] > verb:
    │   │   └── signature: @primitives$Unit racks() #100
    │   ├── decls[91] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #101
    │   ├── decls[92] > verb:
    │   │   └── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #102
    │   ├── decls[93] > verb:
    │   │   └── signature: T zeroOf(T Zeroable) #103
    │   ├── decls[94] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Either) #104
    │   ├── decls[95] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #105
    │   ├── decls[96] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #106
    │   ├── decls[97] > verb:
    │   │   └── signature: T unusedZero(T Zeroable) #107
    │   ├── decls[98] > verb:
    │   │   └── signature: @primitives$Unit takers() #108
    │   ├── decls[99] > type:
    │   │   ├── name: Steps #109
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[100] > verb:
    │   │   └── signature: Steps() #110
    │   ├── decls[101] > verb:
    │   │   └── signature: @primitives$Unit drives() #111
    │   ├── decls[102] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #112
    │   ├── decls[103] > verb:
    │   │   └── signature: @primitives$I64 spun() #113
    │   ├── decls[104] > type:
    │   │   ├── name: Mark #114
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[105] > verb:
    │   │   └── signature: Mark(@primitives$I64) #115
    │   ├── decls[106] > verb:
    │   │   └── signature: @primitives$I64 markOf(T) #116
    │   ├── decls[107] > verb:
    │   │   └── signature: @primitives$I64 keptOf(&T) #117
    │   ├── decls[108] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(T Either) #118
    │   ├── decls[109] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(^T #Type) #119
    │   ├── decls[110] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(&T #Type) #120
    │   ├── decls[111] > verb:
    │   │   └── signature: @primitives$I64 sided(T, U) #121
    │   ├── decls[112] > verb:
    │   │   └── signature: @primitives$I64 sided(U, T) #122
    │   ├── decls[113] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #123
    │   ├── decls[114] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #124
    │   ├── decls[115] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #125
    │   ├── decls[116] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #126
    │   ├── decls[117] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #127
    │   ├── decls[118] > verb:
    │   │   └── signature: @primitives$Unit modes() #128
    │   ├── decls[119] > type:
    │   │   ├── name: Arrow #129
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[120] > verb:
    │   │   └── signature: Arrow(@primitives$I64) #130
    │   ├── decls[121] > type:
    │   │   ├── name: Armory #131
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[122] > verb:
    │   │   └── signature: Armory(^T #Type) #132
    │   ├── decls[123] > verb:
    │   │   └── signature: Armory(&T #Type) #133
    │   ├── decls[124] > alias:
    │   │   ├── name: Stocked #134
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[125] > alias:
    │   │   ├── name: Lent #135
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[126] > type:
    │   │   ├── name: Vault #136
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[127] > type:
    │   │   ├── name: Quiver #137
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[128] > verb:
    │   │   └── signature: Quiver() #138
    │   ├── decls[129] > type:
    │   │   ├── name: Sheath #139
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[130] > type:
    │   │   ├── name: Pin #140
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[131] > alias:
    │   │   ├── name: Lending #141
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[132] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #142
    │   ├── decls[133] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #143
    │   ├── decls[134] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #144
    │   ├── decls[135] > verb:
    │   │   └── signature: @primitives$Unit ownerLists() #145
    │   ├── decls[136] > type:
    │   │   ├── name: Bow #148
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[137] > verb:
    │   │   └── signature: Bow() #149
    │   ├── decls[138] > verb:
    │   │   └── signature: @primitives$Unit fire(this app$Bow) mut #150
    │   ├── decls[139] > verb:
    │   │   └── signature: @primitives$Unit volley(this T) mut #151
    │   ├── decls[140] > type:
    │   │   ├── name: Gunrack #152
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[141] > alias:
    │   │   ├── name: Arrayed #153
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[142] > alias:
    │   │   ├── name: Pointed #154
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[143] > type:
    │   │   ├── name: Scoreboard #158
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[144] > verb:
    │   │   └── signature: Scoreboard() #159
    │   ├── decls[145] > verb:
    │   │   └── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #160
    │   ├── decls[146] > verb:
    │   │   └── signature: T merged(T) #161
    │   ├── decls[147] > verb:
    │   │   └── signature: @primitives$Unit salvo(this T) mut #163
    │   ├── decls[148] > type:
    │   │   ├── name: Medal #166
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[149] > verb:
    │   │   └── signature: Medal(T) #167
    │   ├── decls[150] > verb:
    │   │   └── signature: @primitives$Unit shine(this app$Medal[T]) #168
    │   ├── decls[151] > verb:
    │   │   └── signature: @primitives$Unit buffed(T) #169
    │   ├── decls[152] > type:
    │   │   ├── name: Stag #174
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[153] > verb:
    │   │   └── signature: Stag() #175
    │   ├── decls[154] > verb:
    │   │   └── signature: @primitives$Unit spotted(this app$Stag) #176
    │   ├── decls[155] > type:
    │   │   ├── name: Longbow #177
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[156] > verb:
    │   │   └── signature: Longbow() #178
    │   ├── decls[157] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Longbow, U) #179
    │   ├── decls[158] > verb:
    │   │   └── signature: @primitives$Unit volleyAt(this T, U) #180
    │   ├── decls[159] > type:
    │   │   ├── name: Javelin #182
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[160] > verb:
    │   │   └── signature: Javelin() #183
    │   ├── decls[161] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Javelin, U) #184
    │   ├── decls[162] > type:
    │   │   ├── name: Ruler #187
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[163] > verb:
    │   │   └── signature: Ruler() #188
    │   ├── decls[164] > verb:
    │   │   └── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #189
    │   ├── decls[165] > verb:
    │   │   └── signature: @primitives$Unit measured(T) #190
    │   ├── decls[166] > type:
    │   │   ├── name: Counted #193
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[167] > verb:
    │   │   └── signature: Counted(@concepts$Int) #194
    │   ├── decls[168] > verb:
    │   │   └── signature: T fromZero(T FromLiteral) #195
    │   ├── decls[169] > type:
    │   │   ├── name: Inn #198
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[170] > verb:
    │   │   └── signature: Inn() #199
    │   ├── decls[171] > verb:
    │   │   └── signature: @primitives$Unit host(this app$Inn, U Type) #200
    │   ├── decls[172] > verb:
    │   │   └── signature: @primitives$Unit lodged(T) #201
    │   ├── decls[173] > verb:
    │   │   └── signature: Inn.cap() #204
    │   ├── decls[174] > verb:
    │   │   └── signature: @primitives$I64 capOf(T Capped) #205
    │   ├── decls[175] > type:
    │   │   ├── name: Saber #214
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[176] > verb:
    │   │   └── signature: Saber() #215
    │   ├── decls[177] > verb:
    │   │   └── signature: @primitives$Unit cut(this app$Saber, U) #216
    │   ├── decls[178] > verb:
    │   │   └── signature: @primitives$Unit slashed(T) #217
    │   ├── decls[179] > verb:
    │   │   └── signature: @primitives$Unit buffedUp(T) #225
    │   ├── decls[180] > verb:
    │   │   └── signature: @primitives$Unit glazed(T) #226
    │   ├── decls[181] > verb:
    │   │   └── signature: @primitives$Unit varnished(T) #229
    │   ├── decls[182] > type:
    │   │   ├── name: Brooch #230
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[183] > verb:
    │   │   └── signature: Brooch() #231
    │   ├── decls[184] > verb:
    │   │   └── signature: @primitives$Unit burnish(this app$Brooch) #232
    │   ├── decls[185] > verb:
    │   │   └── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #233
    │   ├── decls[186] > verb:
    │   │   └── signature: @primitives$Unit combed(T) #238
    │   ├── decls[187] > verb:
    │   │   └── signature: @primitives$Unit grained(T) #239
    │   ├── decls[188] > type:
    │   │   ├── name: Plank #240
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[189] > verb:
    │   │   └── signature: Plank() #241
    │   ├── decls[190] > verb:
    │   │   └── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #242
    │   ├── decls[191] > verb:
    │   │   └── signature: Inn.vacancy() #243
    │   ├── decls[192] > verb:
    │   │   └── signature: @primitives$Unit armed() #244
    │   ├── decls[193] > type:
    │   │   ├── name: Level #245
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[194] > verb:
    │   │   └── signature: Level(@primitives$I64) #246
    │   ├── decls[195] > type:
    │   │   ├── name: Knob #247
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[196] > verb:
    │   │   └── signature: Knob(app$Level) #248
    │   ├── decls[197] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #249
    │   ├── decls[198] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #250
    │   ├── decls[199] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #251
    │   ├── decls[200] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #252
    │   ├── decls[201] > verb:
    │   │   └── signature: @primitives$Unit looped() #253
    │   ├── decls[202] > type:
    │   │   ├── name: Grip #254
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[203] > verb:
    │   │   └── signature: Grip(&app$Knob) #255
    │   ├── decls[204] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #256
    │   ├── decls[205] > verb:
    │   │   └── signature: @primitives$Unit gripped() #257
    │   ├── decls[206] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #258
    │   ├── decls[207] > verb:
    │   │   └── signature: @primitives$Unit felt() #259
    │   ├── decls[208] > type:
    │   │   ├── name: Dock #260
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[209] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #261
    │   ├── decls[210] > verb:
    │   │   └── signature: @primitives$Unit bound() #262
    │   ├── decls[211] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #263
    │   ├── decls[212] > verb:
    │   │   └── signature: @primitives$Unit shared() #264
    │   ├── decls[213] > verb:
    │   │   └── signature: @primitives$Unit arms() #265
    │   ├── decls[214] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #266
    │   └── decls[215] > verb:
    │       └── signature: @primitives$Unit settledFirst() #267
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #268
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #269
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #270
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #271
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #272
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #273
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #274
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #275
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #276
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #277
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #278
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #279
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #280
        ├── decls[13] > type:
        │   ├── name: Shape #281
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #282
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #283
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #284
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #285
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #286
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #287
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #288
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #289
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #290
        └── decls[23] > verb:
            └── signature: implicit @primitives$String(shapes$Vec2) #291
