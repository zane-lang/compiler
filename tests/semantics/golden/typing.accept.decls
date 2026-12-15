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
    │   ├── decls[28] > verb:
    │   │   └── signature: @primitives$Unit mustered() #37
    │   ├── decls[29] > verb:
    │   │   └── signature: @primitives$I64 thrust(T) #47
    │   ├── decls[30] > verb:
    │   │   └── signature: @primitives$I64 summed(@primitives$I64) #48
    │   ├── decls[31] > type:
    │   │   ├── name: Lamp #49
    │   │   ├── kind: reference
    │   │   └── struct[0]: watts : @primitives$I64
    │   ├── decls[32] > verb:
    │   │   └── signature: Lamp(@primitives$I64) #50
    │   ├── decls[33] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[T], @concepts$Block[T]) #51
    │   ├── decls[34] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[^T], @concepts$Block[T]) #52
    │   ├── decls[35] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[&T], @concepts$Block[&T]) #53
    │   ├── decls[36] > verb:
    │   │   └── signature: @primitives$I64 lit() #54
    │   ├── decls[37] > verb:
    │   │   └── signature: &app$Lamp brightest(&@primitives$ListRef[&app$Lamp], &app$Lamp) #55
    │   ├── decls[38] > verb:
    │   │   └── signature: @primitives$I64 passedOn(@primitives$I64) #56
    │   ├── decls[39] > verb:
    │   │   └── signature: @primitives$I64 tallied() #57
    │   ├── decls[40] > type:
    │   │   ├── name: Gauge #61
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[41] > verb:
    │   │   └── signature: Gauge(@primitives$I64) #62
    │   ├── decls[42] > type:
    │   │   ├── name: Crate #63
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[43] > verb:
    │   │   └── signature: Crate(^T) #64
    │   ├── decls[44] > type:
    │   │   ├── name: Slot #65
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[45] > verb:
    │   │   └── signature: Slot(T) #66
    │   ├── decls[46] > type:
    │   │   ├── name: Pointer #67
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[47] > verb:
    │   │   └── signature: Pointer(&T) #68
    │   ├── decls[48] > verb:
    │   │   └── signature: ^app$Crate[T] packed(^T) #69
    │   ├── decls[49] > verb:
    │   │   └── signature: app$Slot[T] slotted(T) #70
    │   ├── decls[50] > verb:
    │   │   └── signature: @primitives$I64 touched(&T) #71
    │   ├── decls[51] > verb:
    │   │   └── signature: ^app$Crate[T] widened(T) #72
    │   ├── decls[52] > verb:
    │   │   └── signature: @primitives$I64 forwarded(&T) #73
    │   ├── decls[53] > verb:
    │   │   └── signature: @primitives$I64 anywhere(&T) #74
    │   ├── decls[54] > verb:
    │   │   └── signature: @primitives$I64 counted(T) #75
    │   ├── decls[55] > verb:
    │   │   └── signature: @primitives$I64 weighed(this S) #76
    │   ├── decls[56] > verb:
    │   │   └── signature: @primitives$Unit kinds() #77
    │   ├── decls[57] > alias:
    │   │   ├── name: Int #78
    │   │   └── target: @primitives$I64
    │   ├── decls[58] > alias:
    │   │   ├── name: Float #79
    │   │   └── target: @primitives$F64
    │   ├── decls[59] > alias:
    │   │   ├── name: Bool #80
    │   │   └── target: @primitives$Bool
    │   ├── decls[60] > alias:
    │   │   ├── name: Unit #81
    │   │   └── target: @primitives$Unit
    │   ├── decls[61] > alias:
    │   │   ├── name: String #82
    │   │   └── target: @primitives$String
    │   ├── decls[62] > alias:
    │   │   ├── name: Array #83
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[63] > verb:
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #84
    │   ├── decls[64] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #85
    │   ├── decls[65] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #86
    │   ├── decls[66] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #87
    │   ├── decls[67] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #88
    │   ├── decls[68] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #89
    │   ├── decls[69] > type:
    │   │   ├── name: Pair #90
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[70] > verb:
    │   │   └── signature: Pair(T, T) #91
    │   ├── decls[71] > verb:
    │   │   └── signature: T sum(app$Pair[T]) #92
    │   ├── decls[72] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #93
    │   ├── decls[73] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #94
    │   ├── decls[74] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #95
    │   ├── decls[75] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #96
    │   ├── decls[76] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #97
    │   ├── decls[77] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #98
    │   ├── decls[78] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #99
    │   ├── decls[79] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #100
    │   ├── decls[80] > type:
    │   │   ├── name: Crew #101
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[81] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #102
    │   ├── decls[82] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #103
    │   ├── decls[83] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #104
    │   ├── decls[84] > type:
    │   │   ├── name: Holder #105
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[85] > verb:
    │   │   └── signature: Holder(T) #106
    │   ├── decls[86] > verb:
    │   │   └── signature: ^T relayed(^T) #107
    │   ├── decls[87] > verb:
    │   │   └── signature: ^T zeroed(T) #108
    │   ├── decls[88] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #109
    │   ├── decls[89] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #110
    │   ├── decls[90] > verb:
    │   │   └── signature: T twice(T) #113
    │   ├── decls[91] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #114
    │   ├── decls[92] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #115
    │   ├── decls[93] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #116
    │   ├── decls[94] > type:
    │   │   ├── name: Grain #119
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[95] > verb:
    │   │   └── signature: Grain(@concepts$Int) #120
    │   ├── decls[96] > verb:
    │   │   └── signature: Pair.zeros(T Zeroable) #121
    │   ├── decls[97] > type:
    │   │   ├── name: Duo #122
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[98] > type:
    │   │   ├── name: Rack #123
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[99] > type:
    │   │   ├── name: Tally #124
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[100] > verb:
    │   │   └── signature: Rack(T Type) #125
    │   ├── decls[101] > verb:
    │   │   └── signature: Tally(T Either, n @concepts$Int) #126
    │   ├── decls[102] > verb:
    │   │   └── signature: Tally(&T #Type, n @concepts$Int) #127
    │   ├── decls[103] > type:
    │   │   ├── name: Grid #128
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[104] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #129
    │   ├── decls[105] > verb:
    │   │   └── signature: @primitives$Unit racks() #130
    │   ├── decls[106] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #131
    │   ├── decls[107] > verb:
    │   │   └── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #132
    │   ├── decls[108] > verb:
    │   │   └── signature: T zeroOf(T Zeroable) #133
    │   ├── decls[109] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Either) #134
    │   ├── decls[110] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #135
    │   ├── decls[111] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #136
    │   ├── decls[112] > verb:
    │   │   └── signature: T unusedZero(T Zeroable) #137
    │   ├── decls[113] > verb:
    │   │   └── signature: @primitives$Unit takers() #138
    │   ├── decls[114] > type:
    │   │   ├── name: Steps #139
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[115] > verb:
    │   │   └── signature: Steps() #140
    │   ├── decls[116] > verb:
    │   │   └── signature: @primitives$Unit drives() #141
    │   ├── decls[117] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #142
    │   ├── decls[118] > verb:
    │   │   └── signature: @primitives$I64 spun() #143
    │   ├── decls[119] > type:
    │   │   ├── name: Mark #144
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[120] > verb:
    │   │   └── signature: Mark(@primitives$I64) #145
    │   ├── decls[121] > verb:
    │   │   └── signature: @primitives$I64 markOf(T) #146
    │   ├── decls[122] > verb:
    │   │   └── signature: @primitives$I64 keptOf(&T) #147
    │   ├── decls[123] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(T Either) #148
    │   ├── decls[124] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(^T #Type) #149
    │   ├── decls[125] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(&T #Type) #150
    │   ├── decls[126] > verb:
    │   │   └── signature: @primitives$I64 sided(T, U) #151
    │   ├── decls[127] > verb:
    │   │   └── signature: @primitives$I64 sided(U, T) #152
    │   ├── decls[128] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #153
    │   ├── decls[129] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #154
    │   ├── decls[130] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #155
    │   ├── decls[131] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #156
    │   ├── decls[132] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #157
    │   ├── decls[133] > verb:
    │   │   └── signature: @primitives$Unit modes() #158
    │   ├── decls[134] > type:
    │   │   ├── name: Arrow #159
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[135] > verb:
    │   │   └── signature: Arrow(@primitives$I64) #160
    │   ├── decls[136] > type:
    │   │   ├── name: Armory #161
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[137] > verb:
    │   │   └── signature: Armory(^T #Type) #162
    │   ├── decls[138] > verb:
    │   │   └── signature: Armory(&T #Type) #163
    │   ├── decls[139] > alias:
    │   │   ├── name: Stocked #164
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[140] > alias:
    │   │   ├── name: Lent #165
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[141] > type:
    │   │   ├── name: Vault #166
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[142] > type:
    │   │   ├── name: Quiver #167
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[143] > verb:
    │   │   └── signature: Quiver() #168
    │   ├── decls[144] > type:
    │   │   ├── name: Sheath #169
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[145] > type:
    │   │   ├── name: Pin #170
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[146] > alias:
    │   │   ├── name: Lending #171
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[147] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #172
    │   ├── decls[148] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #173
    │   ├── decls[149] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #174
    │   ├── decls[150] > verb:
    │   │   └── signature: @primitives$Unit ownerLists() #175
    │   ├── decls[151] > type:
    │   │   ├── name: Bow #178
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[152] > verb:
    │   │   └── signature: Bow() #179
    │   ├── decls[153] > verb:
    │   │   └── signature: @primitives$Unit fire(this app$Bow) mut #180
    │   ├── decls[154] > verb:
    │   │   └── signature: @primitives$Unit volley(this T) mut #181
    │   ├── decls[155] > type:
    │   │   ├── name: Gunrack #182
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[156] > alias:
    │   │   ├── name: Arrayed #183
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[157] > alias:
    │   │   ├── name: Pointed #184
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[158] > type:
    │   │   ├── name: Scoreboard #188
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[159] > verb:
    │   │   └── signature: Scoreboard() #189
    │   ├── decls[160] > verb:
    │   │   └── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #190
    │   ├── decls[161] > verb:
    │   │   └── signature: T merged(T) #191
    │   ├── decls[162] > verb:
    │   │   └── signature: @primitives$Unit salvo(this T) mut #193
    │   ├── decls[163] > type:
    │   │   ├── name: Medal #196
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[164] > verb:
    │   │   └── signature: Medal(T) #197
    │   ├── decls[165] > verb:
    │   │   └── signature: @primitives$Unit shine(this app$Medal[T]) #198
    │   ├── decls[166] > verb:
    │   │   └── signature: @primitives$Unit buffed(T) #199
    │   ├── decls[167] > type:
    │   │   ├── name: Stag #204
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[168] > verb:
    │   │   └── signature: Stag() #205
    │   ├── decls[169] > verb:
    │   │   └── signature: @primitives$Unit spotted(this app$Stag) #206
    │   ├── decls[170] > type:
    │   │   ├── name: Longbow #207
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[171] > verb:
    │   │   └── signature: Longbow() #208
    │   ├── decls[172] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Longbow, U) #209
    │   ├── decls[173] > verb:
    │   │   └── signature: @primitives$Unit volleyAt(this T, U) #210
    │   ├── decls[174] > type:
    │   │   ├── name: Javelin #212
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[175] > verb:
    │   │   └── signature: Javelin() #213
    │   ├── decls[176] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Javelin, U) #214
    │   ├── decls[177] > type:
    │   │   ├── name: Ruler #217
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[178] > verb:
    │   │   └── signature: Ruler() #218
    │   ├── decls[179] > verb:
    │   │   └── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #219
    │   ├── decls[180] > verb:
    │   │   └── signature: @primitives$Unit measured(T) #220
    │   ├── decls[181] > type:
    │   │   ├── name: Counted #223
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[182] > verb:
    │   │   └── signature: Counted(@concepts$Int) #224
    │   ├── decls[183] > verb:
    │   │   └── signature: T fromZero(T FromLiteral) #225
    │   ├── decls[184] > type:
    │   │   ├── name: Inn #228
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[185] > verb:
    │   │   └── signature: Inn() #229
    │   ├── decls[186] > verb:
    │   │   └── signature: @primitives$Unit host(this app$Inn, U Type) #230
    │   ├── decls[187] > verb:
    │   │   └── signature: @primitives$Unit lodged(T) #231
    │   ├── decls[188] > verb:
    │   │   └── signature: Inn.cap() #234
    │   ├── decls[189] > verb:
    │   │   └── signature: @primitives$I64 capOf(T Capped) #235
    │   ├── decls[190] > type:
    │   │   ├── name: Saber #244
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[191] > verb:
    │   │   └── signature: Saber() #245
    │   ├── decls[192] > verb:
    │   │   └── signature: @primitives$Unit cut(this app$Saber, U) #246
    │   ├── decls[193] > verb:
    │   │   └── signature: @primitives$Unit slashed(T) #247
    │   ├── decls[194] > verb:
    │   │   └── signature: @primitives$Unit buffedUp(T) #255
    │   ├── decls[195] > verb:
    │   │   └── signature: @primitives$Unit glazed(T) #256
    │   ├── decls[196] > verb:
    │   │   └── signature: @primitives$Unit varnished(T) #259
    │   ├── decls[197] > type:
    │   │   ├── name: Brooch #260
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[198] > verb:
    │   │   └── signature: Brooch() #261
    │   ├── decls[199] > verb:
    │   │   └── signature: @primitives$Unit burnish(this app$Brooch) #262
    │   ├── decls[200] > verb:
    │   │   └── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #263
    │   ├── decls[201] > verb:
    │   │   └── signature: @primitives$Unit combed(T) #268
    │   ├── decls[202] > verb:
    │   │   └── signature: @primitives$Unit grained(T) #269
    │   ├── decls[203] > verb:
    │   │   └── signature: @primitives$I64 tracking(T) #275
    │   ├── decls[204] > verb:
    │   │   └── signature: @primitives$I64 volleying(T) #276
    │   ├── decls[205] > type:
    │   │   ├── name: Plank #277
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[206] > verb:
    │   │   └── signature: Plank() #278
    │   ├── decls[207] > verb:
    │   │   └── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #279
    │   ├── decls[208] > verb:
    │   │   └── signature: Inn.vacancy() #280
    │   ├── decls[209] > verb:
    │   │   └── signature: @primitives$Unit armed() #281
    │   ├── decls[210] > type:
    │   │   ├── name: Level #282
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[211] > verb:
    │   │   └── signature: Level(@primitives$I64) #283
    │   ├── decls[212] > type:
    │   │   ├── name: Knob #284
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[213] > verb:
    │   │   └── signature: Knob(app$Level) #285
    │   ├── decls[214] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #286
    │   ├── decls[215] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #287
    │   ├── decls[216] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #288
    │   ├── decls[217] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #289
    │   ├── decls[218] > verb:
    │   │   └── signature: @primitives$Unit looped() #290
    │   ├── decls[219] > type:
    │   │   ├── name: Grip #291
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[220] > verb:
    │   │   └── signature: Grip(&app$Knob) #292
    │   ├── decls[221] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #293
    │   ├── decls[222] > verb:
    │   │   └── signature: @primitives$Unit gripped() #294
    │   ├── decls[223] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #295
    │   ├── decls[224] > verb:
    │   │   └── signature: @primitives$Unit felt() #296
    │   ├── decls[225] > type:
    │   │   ├── name: Dock #297
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[226] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #298
    │   ├── decls[227] > verb:
    │   │   └── signature: @primitives$Unit bound() #299
    │   ├── decls[228] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #300
    │   ├── decls[229] > verb:
    │   │   └── signature: @primitives$Unit shared() #301
    │   ├── decls[230] > verb:
    │   │   └── signature: @primitives$Unit arms() #302
    │   ├── decls[231] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #303
    │   └── decls[232] > verb:
    │       └── signature: @primitives$Unit settledFirst() #304
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #305
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #306
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #307
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #308
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #309
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #310
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #311
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #312
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #313
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #314
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #315
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #316
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #317
        ├── decls[13] > type:
        │   ├── name: Shape #318
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #319
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #320
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #321
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #322
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #323
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #324
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #325
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #326
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #327
        └── decls[23] > verb:
            └── signature: implicit @primitives$String(shapes$Vec2) #328
