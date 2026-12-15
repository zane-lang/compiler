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
    │   │   └── signature: @primitives$I64 thrust(T) #45
    │   ├── decls[30] > verb:
    │   │   └── signature: @primitives$I64 summed(@primitives$I64) #46
    │   ├── decls[31] > type:
    │   │   ├── name: Lamp #47
    │   │   ├── kind: reference
    │   │   └── struct[0]: watts : @primitives$I64
    │   ├── decls[32] > verb:
    │   │   └── signature: Lamp(@primitives$I64) #48
    │   ├── decls[33] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[T], @concepts$Block[T]) #49
    │   ├── decls[34] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[^T], @concepts$Block[T]) #50
    │   ├── decls[35] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[&T], @concepts$Block[&T]) #51
    │   ├── decls[36] > verb:
    │   │   └── signature: @primitives$I64 lit() #52
    │   ├── decls[37] > verb:
    │   │   └── signature: &app$Lamp brightest(&@primitives$ListRef[&app$Lamp], &app$Lamp) #53
    │   ├── decls[38] > verb:
    │   │   └── signature: @primitives$I64 passedOn(@primitives$I64) #54
    │   ├── decls[39] > verb:
    │   │   └── signature: @primitives$I64 tallied() #55
    │   ├── decls[40] > type:
    │   │   ├── name: Gauge #59
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[41] > verb:
    │   │   └── signature: Gauge(@primitives$I64) #60
    │   ├── decls[42] > type:
    │   │   ├── name: Crate #61
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[43] > verb:
    │   │   └── signature: Crate(^T) #62
    │   ├── decls[44] > type:
    │   │   ├── name: Slot #63
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[45] > verb:
    │   │   └── signature: Slot(T) #64
    │   ├── decls[46] > type:
    │   │   ├── name: Pointer #65
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[47] > verb:
    │   │   └── signature: Pointer(&T) #66
    │   ├── decls[48] > verb:
    │   │   └── signature: ^app$Crate[T] packed(^T) #67
    │   ├── decls[49] > verb:
    │   │   └── signature: app$Slot[T] slotted(T) #68
    │   ├── decls[50] > verb:
    │   │   └── signature: @primitives$I64 touched(&T) #69
    │   ├── decls[51] > verb:
    │   │   └── signature: ^app$Crate[T] widened(T) #70
    │   ├── decls[52] > verb:
    │   │   └── signature: @primitives$I64 forwarded(&T) #71
    │   ├── decls[53] > verb:
    │   │   └── signature: @primitives$I64 anywhere(&T) #72
    │   ├── decls[54] > verb:
    │   │   └── signature: @primitives$I64 counted(T) #73
    │   ├── decls[55] > verb:
    │   │   └── signature: @primitives$I64 weighed(this S) #74
    │   ├── decls[56] > verb:
    │   │   └── signature: @primitives$Unit kinds() #75
    │   ├── decls[57] > alias:
    │   │   ├── name: Int #76
    │   │   └── target: @primitives$I64
    │   ├── decls[58] > alias:
    │   │   ├── name: Float #77
    │   │   └── target: @primitives$F64
    │   ├── decls[59] > alias:
    │   │   ├── name: Bool #78
    │   │   └── target: @primitives$Bool
    │   ├── decls[60] > alias:
    │   │   ├── name: Unit #79
    │   │   └── target: @primitives$Unit
    │   ├── decls[61] > alias:
    │   │   ├── name: String #80
    │   │   └── target: @primitives$String
    │   ├── decls[62] > alias:
    │   │   ├── name: Array #81
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[63] > verb:
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #82
    │   ├── decls[64] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #83
    │   ├── decls[65] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #84
    │   ├── decls[66] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #85
    │   ├── decls[67] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #86
    │   ├── decls[68] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #87
    │   ├── decls[69] > type:
    │   │   ├── name: Pair #88
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[70] > verb:
    │   │   └── signature: Pair(T, T) #89
    │   ├── decls[71] > verb:
    │   │   └── signature: T sum(app$Pair[T]) #90
    │   ├── decls[72] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #91
    │   ├── decls[73] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #92
    │   ├── decls[74] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #93
    │   ├── decls[75] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #94
    │   ├── decls[76] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #95
    │   ├── decls[77] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #96
    │   ├── decls[78] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #97
    │   ├── decls[79] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #98
    │   ├── decls[80] > type:
    │   │   ├── name: Crew #99
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[81] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #100
    │   ├── decls[82] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #101
    │   ├── decls[83] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #102
    │   ├── decls[84] > type:
    │   │   ├── name: Holder #103
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[85] > verb:
    │   │   └── signature: Holder(T) #104
    │   ├── decls[86] > verb:
    │   │   └── signature: ^T relayed(^T) #105
    │   ├── decls[87] > verb:
    │   │   └── signature: ^T zeroed(T) #106
    │   ├── decls[88] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #107
    │   ├── decls[89] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #108
    │   ├── decls[90] > verb:
    │   │   └── signature: T twice(T) #111
    │   ├── decls[91] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #112
    │   ├── decls[92] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #113
    │   ├── decls[93] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #114
    │   ├── decls[94] > type:
    │   │   ├── name: Grain #117
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[95] > verb:
    │   │   └── signature: Grain(@concepts$Int) #118
    │   ├── decls[96] > verb:
    │   │   └── signature: Pair.zeros(T Zeroable) #119
    │   ├── decls[97] > type:
    │   │   ├── name: Duo #120
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[98] > type:
    │   │   ├── name: Rack #121
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[99] > type:
    │   │   ├── name: Tally #122
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[100] > verb:
    │   │   └── signature: Rack(T Type) #123
    │   ├── decls[101] > verb:
    │   │   └── signature: Tally(T Either, n @concepts$Int) #124
    │   ├── decls[102] > verb:
    │   │   └── signature: Tally(&T #Type, n @concepts$Int) #125
    │   ├── decls[103] > type:
    │   │   ├── name: Grid #126
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[104] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #127
    │   ├── decls[105] > verb:
    │   │   └── signature: @primitives$Unit racks() #128
    │   ├── decls[106] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #129
    │   ├── decls[107] > verb:
    │   │   └── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #130
    │   ├── decls[108] > verb:
    │   │   └── signature: T zeroOf(T Zeroable) #131
    │   ├── decls[109] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Either) #132
    │   ├── decls[110] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #133
    │   ├── decls[111] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #134
    │   ├── decls[112] > verb:
    │   │   └── signature: T unusedZero(T Zeroable) #135
    │   ├── decls[113] > verb:
    │   │   └── signature: @primitives$Unit takers() #136
    │   ├── decls[114] > type:
    │   │   ├── name: Steps #137
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[115] > verb:
    │   │   └── signature: Steps() #138
    │   ├── decls[116] > verb:
    │   │   └── signature: @primitives$Unit drives() #139
    │   ├── decls[117] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #140
    │   ├── decls[118] > verb:
    │   │   └── signature: @primitives$I64 spun() #141
    │   ├── decls[119] > type:
    │   │   ├── name: Mark #142
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[120] > verb:
    │   │   └── signature: Mark(@primitives$I64) #143
    │   ├── decls[121] > verb:
    │   │   └── signature: @primitives$I64 markOf(T) #144
    │   ├── decls[122] > verb:
    │   │   └── signature: @primitives$I64 keptOf(&T) #145
    │   ├── decls[123] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(T Either) #146
    │   ├── decls[124] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(^T #Type) #147
    │   ├── decls[125] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(&T #Type) #148
    │   ├── decls[126] > verb:
    │   │   └── signature: @primitives$I64 sided(T, U) #149
    │   ├── decls[127] > verb:
    │   │   └── signature: @primitives$I64 sided(U, T) #150
    │   ├── decls[128] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #151
    │   ├── decls[129] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #152
    │   ├── decls[130] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #153
    │   ├── decls[131] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #154
    │   ├── decls[132] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #155
    │   ├── decls[133] > verb:
    │   │   └── signature: @primitives$Unit modes() #156
    │   ├── decls[134] > type:
    │   │   ├── name: Arrow #157
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[135] > verb:
    │   │   └── signature: Arrow(@primitives$I64) #158
    │   ├── decls[136] > type:
    │   │   ├── name: Armory #159
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[137] > verb:
    │   │   └── signature: Armory(^T #Type) #160
    │   ├── decls[138] > verb:
    │   │   └── signature: Armory(&T #Type) #161
    │   ├── decls[139] > alias:
    │   │   ├── name: Stocked #162
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[140] > alias:
    │   │   ├── name: Lent #163
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[141] > type:
    │   │   ├── name: Vault #164
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[142] > type:
    │   │   ├── name: Quiver #165
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[143] > verb:
    │   │   └── signature: Quiver() #166
    │   ├── decls[144] > type:
    │   │   ├── name: Sheath #167
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[145] > type:
    │   │   ├── name: Pin #168
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[146] > alias:
    │   │   ├── name: Lending #169
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[147] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #170
    │   ├── decls[148] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #171
    │   ├── decls[149] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #172
    │   ├── decls[150] > verb:
    │   │   └── signature: @primitives$Unit ownerLists() #173
    │   ├── decls[151] > type:
    │   │   ├── name: Bow #176
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[152] > verb:
    │   │   └── signature: Bow() #177
    │   ├── decls[153] > verb:
    │   │   └── signature: @primitives$Unit fire(this app$Bow) mut #178
    │   ├── decls[154] > verb:
    │   │   └── signature: @primitives$Unit volley(this T) mut #179
    │   ├── decls[155] > type:
    │   │   ├── name: Gunrack #180
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[156] > alias:
    │   │   ├── name: Arrayed #181
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[157] > alias:
    │   │   ├── name: Pointed #182
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[158] > type:
    │   │   ├── name: Scoreboard #186
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[159] > verb:
    │   │   └── signature: Scoreboard() #187
    │   ├── decls[160] > verb:
    │   │   └── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #188
    │   ├── decls[161] > verb:
    │   │   └── signature: T merged(T) #189
    │   ├── decls[162] > verb:
    │   │   └── signature: @primitives$Unit salvo(this T) mut #191
    │   ├── decls[163] > type:
    │   │   ├── name: Medal #194
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[164] > verb:
    │   │   └── signature: Medal(T) #195
    │   ├── decls[165] > verb:
    │   │   └── signature: @primitives$Unit shine(this app$Medal[T]) #196
    │   ├── decls[166] > verb:
    │   │   └── signature: @primitives$Unit buffed(T) #197
    │   ├── decls[167] > type:
    │   │   ├── name: Stag #202
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[168] > verb:
    │   │   └── signature: Stag() #203
    │   ├── decls[169] > verb:
    │   │   └── signature: @primitives$Unit spotted(this app$Stag) #204
    │   ├── decls[170] > type:
    │   │   ├── name: Longbow #205
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[171] > verb:
    │   │   └── signature: Longbow() #206
    │   ├── decls[172] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Longbow, U) #207
    │   ├── decls[173] > verb:
    │   │   └── signature: @primitives$Unit volleyAt(this T, U) #208
    │   ├── decls[174] > type:
    │   │   ├── name: Javelin #210
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[175] > verb:
    │   │   └── signature: Javelin() #211
    │   ├── decls[176] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Javelin, U) #212
    │   ├── decls[177] > type:
    │   │   ├── name: Ruler #215
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[178] > verb:
    │   │   └── signature: Ruler() #216
    │   ├── decls[179] > verb:
    │   │   └── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #217
    │   ├── decls[180] > verb:
    │   │   └── signature: @primitives$Unit measured(T) #218
    │   ├── decls[181] > type:
    │   │   ├── name: Counted #221
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[182] > verb:
    │   │   └── signature: Counted(@concepts$Int) #222
    │   ├── decls[183] > verb:
    │   │   └── signature: T fromZero(T FromLiteral) #223
    │   ├── decls[184] > type:
    │   │   ├── name: Inn #226
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[185] > verb:
    │   │   └── signature: Inn() #227
    │   ├── decls[186] > verb:
    │   │   └── signature: @primitives$Unit host(this app$Inn, U Type) #228
    │   ├── decls[187] > verb:
    │   │   └── signature: @primitives$Unit lodged(T) #229
    │   ├── decls[188] > verb:
    │   │   └── signature: Inn.cap() #232
    │   ├── decls[189] > verb:
    │   │   └── signature: @primitives$I64 capOf(T Capped) #233
    │   ├── decls[190] > type:
    │   │   ├── name: Saber #242
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[191] > verb:
    │   │   └── signature: Saber() #243
    │   ├── decls[192] > verb:
    │   │   └── signature: @primitives$Unit cut(this app$Saber, U) #244
    │   ├── decls[193] > verb:
    │   │   └── signature: @primitives$Unit slashed(T) #245
    │   ├── decls[194] > verb:
    │   │   └── signature: @primitives$Unit buffedUp(T) #253
    │   ├── decls[195] > verb:
    │   │   └── signature: @primitives$Unit glazed(T) #254
    │   ├── decls[196] > verb:
    │   │   └── signature: @primitives$Unit varnished(T) #257
    │   ├── decls[197] > type:
    │   │   ├── name: Brooch #258
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[198] > verb:
    │   │   └── signature: Brooch() #259
    │   ├── decls[199] > verb:
    │   │   └── signature: @primitives$Unit burnish(this app$Brooch) #260
    │   ├── decls[200] > verb:
    │   │   └── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #261
    │   ├── decls[201] > verb:
    │   │   └── signature: @primitives$Unit combed(T) #266
    │   ├── decls[202] > verb:
    │   │   └── signature: @primitives$Unit grained(T) #267
    │   ├── decls[203] > type:
    │   │   ├── name: Plank #268
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[204] > verb:
    │   │   └── signature: Plank() #269
    │   ├── decls[205] > verb:
    │   │   └── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #270
    │   ├── decls[206] > verb:
    │   │   └── signature: Inn.vacancy() #271
    │   ├── decls[207] > verb:
    │   │   └── signature: @primitives$Unit armed() #272
    │   ├── decls[208] > type:
    │   │   ├── name: Level #273
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[209] > verb:
    │   │   └── signature: Level(@primitives$I64) #274
    │   ├── decls[210] > type:
    │   │   ├── name: Knob #275
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[211] > verb:
    │   │   └── signature: Knob(app$Level) #276
    │   ├── decls[212] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #277
    │   ├── decls[213] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #278
    │   ├── decls[214] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #279
    │   ├── decls[215] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #280
    │   ├── decls[216] > verb:
    │   │   └── signature: @primitives$Unit looped() #281
    │   ├── decls[217] > type:
    │   │   ├── name: Grip #282
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[218] > verb:
    │   │   └── signature: Grip(&app$Knob) #283
    │   ├── decls[219] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #284
    │   ├── decls[220] > verb:
    │   │   └── signature: @primitives$Unit gripped() #285
    │   ├── decls[221] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #286
    │   ├── decls[222] > verb:
    │   │   └── signature: @primitives$Unit felt() #287
    │   ├── decls[223] > type:
    │   │   ├── name: Dock #288
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[224] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #289
    │   ├── decls[225] > verb:
    │   │   └── signature: @primitives$Unit bound() #290
    │   ├── decls[226] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #291
    │   ├── decls[227] > verb:
    │   │   └── signature: @primitives$Unit shared() #292
    │   ├── decls[228] > verb:
    │   │   └── signature: @primitives$Unit arms() #293
    │   ├── decls[229] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #294
    │   └── decls[230] > verb:
    │       └── signature: @primitives$Unit settledFirst() #295
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #296
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #297
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #298
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #299
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #300
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #301
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #302
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #303
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #304
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #305
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #306
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #307
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #308
        ├── decls[13] > type:
        │   ├── name: Shape #309
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #310
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #311
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #312
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #313
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #314
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #315
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #316
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #317
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #318
        └── decls[23] > verb:
            └── signature: implicit @primitives$String(shapes$Vec2) #319
