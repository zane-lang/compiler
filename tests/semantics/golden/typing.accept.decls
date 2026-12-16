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
    │   ├── decls[15] > type:
    │   │   ├── name: Fletched #24
    │   │   ├── kind: value
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[16] > verb:
    │   │   └── signature: Fletched() #25
    │   ├── decls[17] > verb:
    │   │   └── signature: @primitives$I64 sharpness(this app$Fletched) #26
    │   ├── decls[18] > constant:
    │   │   ├── name: Fletched.length #27
    │   │   └── type: @primitives$I64
    │   ├── decls[19] > type:
    │   │   ├── name: Yeoman #28
    │   │   ├── kind: value
    │   │   └── struct[0]: shots : @primitives$I64
    │   ├── decls[20] > verb:
    │   │   └── signature: Yeoman() #29
    │   ├── decls[21] > alias:
    │   │   ├── name: Yeoman.Bolt #30
    │   │   └── target: app$Fletched
    │   ├── decls[22] > alias:
    │   │   ├── name: Yeoman.Count #31
    │   │   └── target: @primitives$I64
    │   ├── decls[23] > verb:
    │   │   └── signature: app$Fletched nocked(this app$Yeoman) #32
    │   ├── decls[24] > verb:
    │   │   └── signature: @primitives$I64 volleyed(T) #33
    │   ├── decls[25] > type:
    │   │   ├── name: Butt #34
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: bolt : T.Bolt
    │   │   └── struct[1]: count : @primitives$I64
    │   ├── decls[26] > verb:
    │   │   └── signature: Butt(T) #35
    │   ├── decls[27] > verb:
    │   │   └── signature: @primitives$I64 quivered(app$Butt[T]) #36
    │   ├── decls[28] > alias:
    │   │   ├── name: Lifted #37
    │   │   ├── params: T Type
    │   │   └── target: @primitives$I64
    │   ├── decls[29] > verb:
    │   │   └── signature: @primitives$I64 quotaOf(T) #40
    │   ├── decls[30] > verb:
    │   │   └── signature: @primitives$Unit mustered() #41
    │   ├── decls[31] > verb:
    │   │   └── signature: @primitives$I64 hafted(T) #51
    │   ├── decls[32] > verb:
    │   │   └── signature: @primitives$I64 poled(T) #52
    │   ├── decls[33] > verb:
    │   │   └── signature: @primitives$I64 thrust(T) #53
    │   ├── decls[34] > verb:
    │   │   └── signature: @primitives$I64 summed(@primitives$I64) #54
    │   ├── decls[35] > type:
    │   │   ├── name: Lamp #55
    │   │   ├── kind: reference
    │   │   └── struct[0]: watts : @primitives$I64
    │   ├── decls[36] > verb:
    │   │   └── signature: Lamp(@primitives$I64) #56
    │   ├── decls[37] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[T], @concepts$Block[T]) #57
    │   ├── decls[38] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[^T], @concepts$Block[T]) #58
    │   ├── decls[39] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[&T], @concepts$Block[&T]) #59
    │   ├── decls[40] > verb:
    │   │   └── signature: @primitives$I64 lit() #60
    │   ├── decls[41] > verb:
    │   │   └── signature: &app$Lamp brightest(&@primitives$ListRef[&app$Lamp], &app$Lamp) #61
    │   ├── decls[42] > verb:
    │   │   └── signature: @primitives$I64 passedOn(@primitives$I64) #62
    │   ├── decls[43] > verb:
    │   │   └── signature: @primitives$I64 tallied() #63
    │   ├── decls[44] > type:
    │   │   ├── name: Gauge #67
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[45] > verb:
    │   │   └── signature: Gauge(@primitives$I64) #68
    │   ├── decls[46] > type:
    │   │   ├── name: Crate #69
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[47] > verb:
    │   │   └── signature: Crate(^T) #70
    │   ├── decls[48] > type:
    │   │   ├── name: Slot #71
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[49] > verb:
    │   │   └── signature: Slot(T) #72
    │   ├── decls[50] > type:
    │   │   ├── name: Pointer #73
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[51] > verb:
    │   │   └── signature: Pointer(&T) #74
    │   ├── decls[52] > verb:
    │   │   └── signature: ^app$Crate[T] packed(^T) #75
    │   ├── decls[53] > verb:
    │   │   └── signature: app$Slot[T] slotted(T) #76
    │   ├── decls[54] > verb:
    │   │   └── signature: @primitives$I64 touched(&T) #77
    │   ├── decls[55] > verb:
    │   │   └── signature: ^app$Crate[T] widened(T) #78
    │   ├── decls[56] > verb:
    │   │   └── signature: @primitives$I64 forwarded(&T) #79
    │   ├── decls[57] > verb:
    │   │   └── signature: @primitives$I64 anywhere(&T) #80
    │   ├── decls[58] > verb:
    │   │   └── signature: @primitives$I64 counted(T) #81
    │   ├── decls[59] > verb:
    │   │   └── signature: @primitives$I64 weighed(this S) #82
    │   ├── decls[60] > verb:
    │   │   └── signature: @primitives$Unit kinds() #83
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
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #90
    │   ├── decls[68] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #91
    │   ├── decls[69] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #92
    │   ├── decls[70] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #93
    │   ├── decls[71] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #94
    │   ├── decls[72] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #95
    │   ├── decls[73] > type:
    │   │   ├── name: Pair #96
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[74] > verb:
    │   │   └── signature: Pair(T, T) #97
    │   ├── decls[75] > verb:
    │   │   └── signature: T leftHalf(app$Pair[T]) #98
    │   ├── decls[76] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #99
    │   ├── decls[77] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #100
    │   ├── decls[78] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #101
    │   ├── decls[79] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #102
    │   ├── decls[80] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #103
    │   ├── decls[81] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #104
    │   ├── decls[82] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #105
    │   ├── decls[83] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #106
    │   ├── decls[84] > type:
    │   │   ├── name: Crew #107
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[85] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #108
    │   ├── decls[86] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #109
    │   ├── decls[87] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #110
    │   ├── decls[88] > type:
    │   │   ├── name: Holder #111
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[89] > verb:
    │   │   └── signature: Holder(T) #112
    │   ├── decls[90] > verb:
    │   │   └── signature: ^T relayed(^T) #113
    │   ├── decls[91] > verb:
    │   │   └── signature: ^T zeroed(T) #114
    │   ├── decls[92] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #115
    │   ├── decls[93] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #116
    │   ├── decls[94] > verb:
    │   │   └── signature: T twice(T) #119
    │   ├── decls[95] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #120
    │   ├── decls[96] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #121
    │   ├── decls[97] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #122
    │   ├── decls[98] > type:
    │   │   ├── name: Grain #125
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[99] > verb:
    │   │   └── signature: Grain(@concepts$Int) #126
    │   ├── decls[100] > verb:
    │   │   └── signature: Pair.zeros(T Zeroable) #127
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
    │   │   └── signature: Rack(T Type) #131
    │   ├── decls[105] > verb:
    │   │   └── signature: Tally(T Either, n @concepts$Int) #132
    │   ├── decls[106] > verb:
    │   │   └── signature: Tally(&T #Type, n @concepts$Int) #133
    │   ├── decls[107] > type:
    │   │   ├── name: Grid #134
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[108] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #135
    │   ├── decls[109] > verb:
    │   │   └── signature: @primitives$Unit racks() #136
    │   ├── decls[110] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #137
    │   ├── decls[111] > verb:
    │   │   └── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #138
    │   ├── decls[112] > verb:
    │   │   └── signature: T zeroOf(T Zeroable) #139
    │   ├── decls[113] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Either) #140
    │   ├── decls[114] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #141
    │   ├── decls[115] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #142
    │   ├── decls[116] > verb:
    │   │   └── signature: T unusedZero(T Zeroable) #143
    │   ├── decls[117] > verb:
    │   │   └── signature: @primitives$Unit takers() #144
    │   ├── decls[118] > type:
    │   │   ├── name: Steps #145
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[119] > verb:
    │   │   └── signature: Steps() #146
    │   ├── decls[120] > verb:
    │   │   └── signature: @primitives$Unit drives() #147
    │   ├── decls[121] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #148
    │   ├── decls[122] > verb:
    │   │   └── signature: @primitives$I64 spun() #149
    │   ├── decls[123] > type:
    │   │   ├── name: Mark #150
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[124] > verb:
    │   │   └── signature: Mark(@primitives$I64) #151
    │   ├── decls[125] > verb:
    │   │   └── signature: @primitives$I64 markOf(T) #152
    │   ├── decls[126] > verb:
    │   │   └── signature: @primitives$I64 keptOf(&T) #153
    │   ├── decls[127] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(T Either) #154
    │   ├── decls[128] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(^T #Type) #155
    │   ├── decls[129] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(&T #Type) #156
    │   ├── decls[130] > verb:
    │   │   └── signature: @primitives$I64 sided(T, U) #157
    │   ├── decls[131] > verb:
    │   │   └── signature: @primitives$I64 sided(U, T) #158
    │   ├── decls[132] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #159
    │   ├── decls[133] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #160
    │   ├── decls[134] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #161
    │   ├── decls[135] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #162
    │   ├── decls[136] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #163
    │   ├── decls[137] > verb:
    │   │   └── signature: @primitives$Unit modes() #164
    │   ├── decls[138] > type:
    │   │   ├── name: Arrow #165
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[139] > verb:
    │   │   └── signature: Arrow(@primitives$I64) #166
    │   ├── decls[140] > type:
    │   │   ├── name: Armory #167
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[141] > verb:
    │   │   └── signature: Armory(^T #Type) #168
    │   ├── decls[142] > verb:
    │   │   └── signature: Armory(&T #Type) #169
    │   ├── decls[143] > alias:
    │   │   ├── name: Stocked #170
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[144] > alias:
    │   │   ├── name: Lent #171
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[145] > type:
    │   │   ├── name: Vault #172
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[146] > type:
    │   │   ├── name: Quiver #173
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[147] > verb:
    │   │   └── signature: Quiver() #174
    │   ├── decls[148] > type:
    │   │   ├── name: Sheath #175
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[149] > type:
    │   │   ├── name: Pin #176
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[150] > alias:
    │   │   ├── name: Lending #177
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[151] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #178
    │   ├── decls[152] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #179
    │   ├── decls[153] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #180
    │   ├── decls[154] > verb:
    │   │   └── signature: @primitives$Unit ownerLists() #181
    │   ├── decls[155] > type:
    │   │   ├── name: Bow #184
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[156] > verb:
    │   │   └── signature: Bow() #185
    │   ├── decls[157] > verb:
    │   │   └── signature: @primitives$Unit fire(this app$Bow) mut #186
    │   ├── decls[158] > verb:
    │   │   └── signature: @primitives$Unit volley(this T) mut #187
    │   ├── decls[159] > type:
    │   │   ├── name: Gunrack #188
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[160] > alias:
    │   │   ├── name: Arrayed #189
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[161] > alias:
    │   │   ├── name: Pointed #190
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[162] > type:
    │   │   ├── name: Scoreboard #194
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[163] > verb:
    │   │   └── signature: Scoreboard() #195
    │   ├── decls[164] > verb:
    │   │   └── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #196
    │   ├── decls[165] > verb:
    │   │   └── signature: T merged(T) #197
    │   ├── decls[166] > verb:
    │   │   └── signature: @primitives$Unit salvo(this T) mut #199
    │   ├── decls[167] > type:
    │   │   ├── name: Medal #202
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[168] > verb:
    │   │   └── signature: Medal(T) #203
    │   ├── decls[169] > verb:
    │   │   └── signature: @primitives$Unit shine(this app$Medal[T]) #204
    │   ├── decls[170] > verb:
    │   │   └── signature: @primitives$Unit buffed(T) #205
    │   ├── decls[171] > type:
    │   │   ├── name: Stag #210
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[172] > verb:
    │   │   └── signature: Stag() #211
    │   ├── decls[173] > verb:
    │   │   └── signature: @primitives$Unit spotted(this app$Stag) #212
    │   ├── decls[174] > type:
    │   │   ├── name: Longbow #213
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[175] > verb:
    │   │   └── signature: Longbow() #214
    │   ├── decls[176] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Longbow, U) #215
    │   ├── decls[177] > verb:
    │   │   └── signature: @primitives$Unit volleyAt(this T, U) #216
    │   ├── decls[178] > type:
    │   │   ├── name: Javelin #218
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[179] > verb:
    │   │   └── signature: Javelin() #219
    │   ├── decls[180] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Javelin, U) #220
    │   ├── decls[181] > type:
    │   │   ├── name: Ruler #223
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[182] > verb:
    │   │   └── signature: Ruler() #224
    │   ├── decls[183] > verb:
    │   │   └── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #225
    │   ├── decls[184] > verb:
    │   │   └── signature: @primitives$Unit measured(T) #226
    │   ├── decls[185] > type:
    │   │   ├── name: Counted #229
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[186] > verb:
    │   │   └── signature: Counted(@concepts$Int) #230
    │   ├── decls[187] > verb:
    │   │   └── signature: T fromZero(T FromLiteral) #231
    │   ├── decls[188] > type:
    │   │   ├── name: Inn #234
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[189] > verb:
    │   │   └── signature: Inn() #235
    │   ├── decls[190] > verb:
    │   │   └── signature: @primitives$Unit host(this app$Inn, U Type) #236
    │   ├── decls[191] > verb:
    │   │   └── signature: @primitives$Unit lodged(T) #237
    │   ├── decls[192] > verb:
    │   │   └── signature: Inn.cap() #240
    │   ├── decls[193] > verb:
    │   │   └── signature: @primitives$I64 capOf(T Capped) #241
    │   ├── decls[194] > type:
    │   │   ├── name: Saber #250
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[195] > verb:
    │   │   └── signature: Saber() #251
    │   ├── decls[196] > verb:
    │   │   └── signature: @primitives$Unit cut(this app$Saber, U) #252
    │   ├── decls[197] > verb:
    │   │   └── signature: @primitives$Unit slashed(T) #253
    │   ├── decls[198] > verb:
    │   │   └── signature: @primitives$Unit buffedUp(T) #261
    │   ├── decls[199] > verb:
    │   │   └── signature: @primitives$Unit glazed(T) #262
    │   ├── decls[200] > verb:
    │   │   └── signature: @primitives$Unit varnished(T) #265
    │   ├── decls[201] > type:
    │   │   ├── name: Brooch #266
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[202] > verb:
    │   │   └── signature: Brooch() #267
    │   ├── decls[203] > verb:
    │   │   └── signature: @primitives$Unit burnish(this app$Brooch) #268
    │   ├── decls[204] > verb:
    │   │   └── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #269
    │   ├── decls[205] > verb:
    │   │   └── signature: @primitives$Unit combed(T) #274
    │   ├── decls[206] > verb:
    │   │   └── signature: @primitives$Unit grained(T) #275
    │   ├── decls[207] > verb:
    │   │   └── signature: @primitives$I64 tracking(T) #281
    │   ├── decls[208] > verb:
    │   │   └── signature: @primitives$I64 volleying(T) #282
    │   ├── decls[209] > type:
    │   │   ├── name: Plank #283
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[210] > verb:
    │   │   └── signature: Plank() #284
    │   ├── decls[211] > verb:
    │   │   └── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #285
    │   ├── decls[212] > verb:
    │   │   └── signature: Inn.vacancy() #286
    │   ├── decls[213] > type:
    │   │   ├── name: Larder #291
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[214] > verb:
    │   │   └── signature: Larder() #292
    │   ├── decls[215] > verb:
    │   │   └── signature: @primitives$Unit restockFrom(this app$Larder, U Shelving, U.Item) #293
    │   ├── decls[216] > verb:
    │   │   └── signature: @primitives$Unit stockedUp(T) #294
    │   ├── decls[217] > verb:
    │   │   └── signature: @primitives$Unit armed() #295
    │   ├── decls[218] > type:
    │   │   ├── name: Level #296
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[219] > verb:
    │   │   └── signature: Level(@primitives$I64) #297
    │   ├── decls[220] > type:
    │   │   ├── name: Knob #298
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[221] > verb:
    │   │   └── signature: Knob(app$Level) #299
    │   ├── decls[222] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #300
    │   ├── decls[223] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #301
    │   ├── decls[224] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #302
    │   ├── decls[225] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #303
    │   ├── decls[226] > verb:
    │   │   └── signature: @primitives$Unit looped() #304
    │   ├── decls[227] > type:
    │   │   ├── name: Grip #305
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[228] > verb:
    │   │   └── signature: Grip(&app$Knob) #306
    │   ├── decls[229] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #307
    │   ├── decls[230] > verb:
    │   │   └── signature: @primitives$Unit gripped() #308
    │   ├── decls[231] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #309
    │   ├── decls[232] > verb:
    │   │   └── signature: @primitives$Unit felt() #310
    │   ├── decls[233] > type:
    │   │   ├── name: Dock #311
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[234] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #312
    │   ├── decls[235] > verb:
    │   │   └── signature: @primitives$Unit bound() #313
    │   ├── decls[236] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #314
    │   ├── decls[237] > verb:
    │   │   └── signature: @primitives$Unit shared() #315
    │   ├── decls[238] > verb:
    │   │   └── signature: @primitives$Unit arms() #316
    │   ├── decls[239] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #317
    │   └── decls[240] > verb:
    │       └── signature: @primitives$Unit settledFirst() #318
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #319
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #320
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #321
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #322
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #323
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #324
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #325
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #326
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #327
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #328
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #329
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #330
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #331
        ├── decls[13] > type:
        │   ├── name: Shape #332
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #333
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #334
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #335
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #336
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #337
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #338
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #339
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #340
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #341
        └── decls[23] > verb:
            └── signature: implicit @primitives$String(shapes$Vec2) #342
