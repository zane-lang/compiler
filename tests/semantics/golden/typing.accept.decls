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
    │   │   └── signature: @primitives$I64 hafted(T) #47
    │   ├── decls[30] > verb:
    │   │   └── signature: @primitives$I64 poled(T) #48
    │   ├── decls[31] > verb:
    │   │   └── signature: @primitives$I64 thrust(T) #49
    │   ├── decls[32] > verb:
    │   │   └── signature: @primitives$I64 summed(@primitives$I64) #50
    │   ├── decls[33] > type:
    │   │   ├── name: Lamp #51
    │   │   ├── kind: reference
    │   │   └── struct[0]: watts : @primitives$I64
    │   ├── decls[34] > verb:
    │   │   └── signature: Lamp(@primitives$I64) #52
    │   ├── decls[35] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[T], @concepts$Block[T]) #53
    │   ├── decls[36] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[^T], @concepts$Block[T]) #54
    │   ├── decls[37] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef[&T], @concepts$Block[&T]) #55
    │   ├── decls[38] > verb:
    │   │   └── signature: @primitives$I64 lit() #56
    │   ├── decls[39] > verb:
    │   │   └── signature: &app$Lamp brightest(&@primitives$ListRef[&app$Lamp], &app$Lamp) #57
    │   ├── decls[40] > verb:
    │   │   └── signature: @primitives$I64 passedOn(@primitives$I64) #58
    │   ├── decls[41] > verb:
    │   │   └── signature: @primitives$I64 tallied() #59
    │   ├── decls[42] > type:
    │   │   ├── name: Gauge #63
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[43] > verb:
    │   │   └── signature: Gauge(@primitives$I64) #64
    │   ├── decls[44] > type:
    │   │   ├── name: Crate #65
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[45] > verb:
    │   │   └── signature: Crate(^T) #66
    │   ├── decls[46] > type:
    │   │   ├── name: Slot #67
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[47] > verb:
    │   │   └── signature: Slot(T) #68
    │   ├── decls[48] > type:
    │   │   ├── name: Pointer #69
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[49] > verb:
    │   │   └── signature: Pointer(&T) #70
    │   ├── decls[50] > verb:
    │   │   └── signature: ^app$Crate[T] packed(^T) #71
    │   ├── decls[51] > verb:
    │   │   └── signature: app$Slot[T] slotted(T) #72
    │   ├── decls[52] > verb:
    │   │   └── signature: @primitives$I64 touched(&T) #73
    │   ├── decls[53] > verb:
    │   │   └── signature: ^app$Crate[T] widened(T) #74
    │   ├── decls[54] > verb:
    │   │   └── signature: @primitives$I64 forwarded(&T) #75
    │   ├── decls[55] > verb:
    │   │   └── signature: @primitives$I64 anywhere(&T) #76
    │   ├── decls[56] > verb:
    │   │   └── signature: @primitives$I64 counted(T) #77
    │   ├── decls[57] > verb:
    │   │   └── signature: @primitives$I64 weighed(this S) #78
    │   ├── decls[58] > verb:
    │   │   └── signature: @primitives$Unit kinds() #79
    │   ├── decls[59] > alias:
    │   │   ├── name: Int #80
    │   │   └── target: @primitives$I64
    │   ├── decls[60] > alias:
    │   │   ├── name: Float #81
    │   │   └── target: @primitives$F64
    │   ├── decls[61] > alias:
    │   │   ├── name: Bool #82
    │   │   └── target: @primitives$Bool
    │   ├── decls[62] > alias:
    │   │   ├── name: Unit #83
    │   │   └── target: @primitives$Unit
    │   ├── decls[63] > alias:
    │   │   ├── name: String #84
    │   │   └── target: @primitives$String
    │   ├── decls[64] > alias:
    │   │   ├── name: Array #85
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[65] > verb:
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #86
    │   ├── decls[66] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #87
    │   ├── decls[67] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #88
    │   ├── decls[68] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #89
    │   ├── decls[69] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #90
    │   ├── decls[70] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #91
    │   ├── decls[71] > type:
    │   │   ├── name: Pair #92
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[72] > verb:
    │   │   └── signature: Pair(T, T) #93
    │   ├── decls[73] > verb:
    │   │   └── signature: T sum(app$Pair[T]) #94
    │   ├── decls[74] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #95
    │   ├── decls[75] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #96
    │   ├── decls[76] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #97
    │   ├── decls[77] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #98
    │   ├── decls[78] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #99
    │   ├── decls[79] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #100
    │   ├── decls[80] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #101
    │   ├── decls[81] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #102
    │   ├── decls[82] > type:
    │   │   ├── name: Crew #103
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[83] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #104
    │   ├── decls[84] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #105
    │   ├── decls[85] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #106
    │   ├── decls[86] > type:
    │   │   ├── name: Holder #107
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[87] > verb:
    │   │   └── signature: Holder(T) #108
    │   ├── decls[88] > verb:
    │   │   └── signature: ^T relayed(^T) #109
    │   ├── decls[89] > verb:
    │   │   └── signature: ^T zeroed(T) #110
    │   ├── decls[90] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #111
    │   ├── decls[91] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #112
    │   ├── decls[92] > verb:
    │   │   └── signature: T twice(T) #115
    │   ├── decls[93] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #116
    │   ├── decls[94] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #117
    │   ├── decls[95] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #118
    │   ├── decls[96] > type:
    │   │   ├── name: Grain #121
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[97] > verb:
    │   │   └── signature: Grain(@concepts$Int) #122
    │   ├── decls[98] > verb:
    │   │   └── signature: Pair.zeros(T Zeroable) #123
    │   ├── decls[99] > type:
    │   │   ├── name: Duo #124
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[100] > type:
    │   │   ├── name: Rack #125
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[101] > type:
    │   │   ├── name: Tally #126
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[102] > verb:
    │   │   └── signature: Rack(T Type) #127
    │   ├── decls[103] > verb:
    │   │   └── signature: Tally(T Either, n @concepts$Int) #128
    │   ├── decls[104] > verb:
    │   │   └── signature: Tally(&T #Type, n @concepts$Int) #129
    │   ├── decls[105] > type:
    │   │   ├── name: Grid #130
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[106] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #131
    │   ├── decls[107] > verb:
    │   │   └── signature: @primitives$Unit racks() #132
    │   ├── decls[108] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #133
    │   ├── decls[109] > verb:
    │   │   └── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #134
    │   ├── decls[110] > verb:
    │   │   └── signature: T zeroOf(T Zeroable) #135
    │   ├── decls[111] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Either) #136
    │   ├── decls[112] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #137
    │   ├── decls[113] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #138
    │   ├── decls[114] > verb:
    │   │   └── signature: T unusedZero(T Zeroable) #139
    │   ├── decls[115] > verb:
    │   │   └── signature: @primitives$Unit takers() #140
    │   ├── decls[116] > type:
    │   │   ├── name: Steps #141
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[117] > verb:
    │   │   └── signature: Steps() #142
    │   ├── decls[118] > verb:
    │   │   └── signature: @primitives$Unit drives() #143
    │   ├── decls[119] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #144
    │   ├── decls[120] > verb:
    │   │   └── signature: @primitives$I64 spun() #145
    │   ├── decls[121] > type:
    │   │   ├── name: Mark #146
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[122] > verb:
    │   │   └── signature: Mark(@primitives$I64) #147
    │   ├── decls[123] > verb:
    │   │   └── signature: @primitives$I64 markOf(T) #148
    │   ├── decls[124] > verb:
    │   │   └── signature: @primitives$I64 keptOf(&T) #149
    │   ├── decls[125] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(T Either) #150
    │   ├── decls[126] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(^T #Type) #151
    │   ├── decls[127] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(&T #Type) #152
    │   ├── decls[128] > verb:
    │   │   └── signature: @primitives$I64 sided(T, U) #153
    │   ├── decls[129] > verb:
    │   │   └── signature: @primitives$I64 sided(U, T) #154
    │   ├── decls[130] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #155
    │   ├── decls[131] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #156
    │   ├── decls[132] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #157
    │   ├── decls[133] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #158
    │   ├── decls[134] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #159
    │   ├── decls[135] > verb:
    │   │   └── signature: @primitives$Unit modes() #160
    │   ├── decls[136] > type:
    │   │   ├── name: Arrow #161
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[137] > verb:
    │   │   └── signature: Arrow(@primitives$I64) #162
    │   ├── decls[138] > type:
    │   │   ├── name: Armory #163
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[139] > verb:
    │   │   └── signature: Armory(^T #Type) #164
    │   ├── decls[140] > verb:
    │   │   └── signature: Armory(&T #Type) #165
    │   ├── decls[141] > alias:
    │   │   ├── name: Stocked #166
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[142] > alias:
    │   │   ├── name: Lent #167
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[143] > type:
    │   │   ├── name: Vault #168
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[144] > type:
    │   │   ├── name: Quiver #169
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[145] > verb:
    │   │   └── signature: Quiver() #170
    │   ├── decls[146] > type:
    │   │   ├── name: Sheath #171
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[147] > type:
    │   │   ├── name: Pin #172
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[148] > alias:
    │   │   ├── name: Lending #173
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[149] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #174
    │   ├── decls[150] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #175
    │   ├── decls[151] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #176
    │   ├── decls[152] > verb:
    │   │   └── signature: @primitives$Unit ownerLists() #177
    │   ├── decls[153] > type:
    │   │   ├── name: Bow #180
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[154] > verb:
    │   │   └── signature: Bow() #181
    │   ├── decls[155] > verb:
    │   │   └── signature: @primitives$Unit fire(this app$Bow) mut #182
    │   ├── decls[156] > verb:
    │   │   └── signature: @primitives$Unit volley(this T) mut #183
    │   ├── decls[157] > type:
    │   │   ├── name: Gunrack #184
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[158] > alias:
    │   │   ├── name: Arrayed #185
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[159] > alias:
    │   │   ├── name: Pointed #186
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[160] > type:
    │   │   ├── name: Scoreboard #190
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[161] > verb:
    │   │   └── signature: Scoreboard() #191
    │   ├── decls[162] > verb:
    │   │   └── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #192
    │   ├── decls[163] > verb:
    │   │   └── signature: T merged(T) #193
    │   ├── decls[164] > verb:
    │   │   └── signature: @primitives$Unit salvo(this T) mut #195
    │   ├── decls[165] > type:
    │   │   ├── name: Medal #198
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[166] > verb:
    │   │   └── signature: Medal(T) #199
    │   ├── decls[167] > verb:
    │   │   └── signature: @primitives$Unit shine(this app$Medal[T]) #200
    │   ├── decls[168] > verb:
    │   │   └── signature: @primitives$Unit buffed(T) #201
    │   ├── decls[169] > type:
    │   │   ├── name: Stag #206
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[170] > verb:
    │   │   └── signature: Stag() #207
    │   ├── decls[171] > verb:
    │   │   └── signature: @primitives$Unit spotted(this app$Stag) #208
    │   ├── decls[172] > type:
    │   │   ├── name: Longbow #209
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[173] > verb:
    │   │   └── signature: Longbow() #210
    │   ├── decls[174] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Longbow, U) #211
    │   ├── decls[175] > verb:
    │   │   └── signature: @primitives$Unit volleyAt(this T, U) #212
    │   ├── decls[176] > type:
    │   │   ├── name: Javelin #214
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[177] > verb:
    │   │   └── signature: Javelin() #215
    │   ├── decls[178] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Javelin, U) #216
    │   ├── decls[179] > type:
    │   │   ├── name: Ruler #219
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[180] > verb:
    │   │   └── signature: Ruler() #220
    │   ├── decls[181] > verb:
    │   │   └── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #221
    │   ├── decls[182] > verb:
    │   │   └── signature: @primitives$Unit measured(T) #222
    │   ├── decls[183] > type:
    │   │   ├── name: Counted #225
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[184] > verb:
    │   │   └── signature: Counted(@concepts$Int) #226
    │   ├── decls[185] > verb:
    │   │   └── signature: T fromZero(T FromLiteral) #227
    │   ├── decls[186] > type:
    │   │   ├── name: Inn #230
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[187] > verb:
    │   │   └── signature: Inn() #231
    │   ├── decls[188] > verb:
    │   │   └── signature: @primitives$Unit host(this app$Inn, U Type) #232
    │   ├── decls[189] > verb:
    │   │   └── signature: @primitives$Unit lodged(T) #233
    │   ├── decls[190] > verb:
    │   │   └── signature: Inn.cap() #236
    │   ├── decls[191] > verb:
    │   │   └── signature: @primitives$I64 capOf(T Capped) #237
    │   ├── decls[192] > type:
    │   │   ├── name: Saber #246
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[193] > verb:
    │   │   └── signature: Saber() #247
    │   ├── decls[194] > verb:
    │   │   └── signature: @primitives$Unit cut(this app$Saber, U) #248
    │   ├── decls[195] > verb:
    │   │   └── signature: @primitives$Unit slashed(T) #249
    │   ├── decls[196] > verb:
    │   │   └── signature: @primitives$Unit buffedUp(T) #257
    │   ├── decls[197] > verb:
    │   │   └── signature: @primitives$Unit glazed(T) #258
    │   ├── decls[198] > verb:
    │   │   └── signature: @primitives$Unit varnished(T) #261
    │   ├── decls[199] > type:
    │   │   ├── name: Brooch #262
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[200] > verb:
    │   │   └── signature: Brooch() #263
    │   ├── decls[201] > verb:
    │   │   └── signature: @primitives$Unit burnish(this app$Brooch) #264
    │   ├── decls[202] > verb:
    │   │   └── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #265
    │   ├── decls[203] > verb:
    │   │   └── signature: @primitives$Unit combed(T) #270
    │   ├── decls[204] > verb:
    │   │   └── signature: @primitives$Unit grained(T) #271
    │   ├── decls[205] > verb:
    │   │   └── signature: @primitives$I64 tracking(T) #277
    │   ├── decls[206] > verb:
    │   │   └── signature: @primitives$I64 volleying(T) #278
    │   ├── decls[207] > type:
    │   │   ├── name: Plank #279
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[208] > verb:
    │   │   └── signature: Plank() #280
    │   ├── decls[209] > verb:
    │   │   └── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #281
    │   ├── decls[210] > verb:
    │   │   └── signature: Inn.vacancy() #282
    │   ├── decls[211] > verb:
    │   │   └── signature: @primitives$Unit armed() #283
    │   ├── decls[212] > type:
    │   │   ├── name: Level #284
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[213] > verb:
    │   │   └── signature: Level(@primitives$I64) #285
    │   ├── decls[214] > type:
    │   │   ├── name: Knob #286
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[215] > verb:
    │   │   └── signature: Knob(app$Level) #287
    │   ├── decls[216] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #288
    │   ├── decls[217] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #289
    │   ├── decls[218] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #290
    │   ├── decls[219] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #291
    │   ├── decls[220] > verb:
    │   │   └── signature: @primitives$Unit looped() #292
    │   ├── decls[221] > type:
    │   │   ├── name: Grip #293
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[222] > verb:
    │   │   └── signature: Grip(&app$Knob) #294
    │   ├── decls[223] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #295
    │   ├── decls[224] > verb:
    │   │   └── signature: @primitives$Unit gripped() #296
    │   ├── decls[225] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #297
    │   ├── decls[226] > verb:
    │   │   └── signature: @primitives$Unit felt() #298
    │   ├── decls[227] > type:
    │   │   ├── name: Dock #299
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[228] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #300
    │   ├── decls[229] > verb:
    │   │   └── signature: @primitives$Unit bound() #301
    │   ├── decls[230] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #302
    │   ├── decls[231] > verb:
    │   │   └── signature: @primitives$Unit shared() #303
    │   ├── decls[232] > verb:
    │   │   └── signature: @primitives$Unit arms() #304
    │   ├── decls[233] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #305
    │   └── decls[234] > verb:
    │       └── signature: @primitives$Unit settledFirst() #306
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #307
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #308
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #309
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #310
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #311
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #312
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #313
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #314
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #315
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #316
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #317
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #318
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #319
        ├── decls[13] > type:
        │   ├── name: Shape #320
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #321
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #322
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #323
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #324
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #325
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #326
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #327
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #328
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #329
        └── decls[23] > verb:
            └── signature: implicit @primitives$String(shapes$Vec2) #330
