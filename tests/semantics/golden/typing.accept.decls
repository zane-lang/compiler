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
    │   ├── decls[44] > verb:
    │   │   └── signature: @primitives$F64 hefted(T) #64
    │   ├── decls[45] > type:
    │   │   ├── name: Gauge #68
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : @primitives$I64
    │   ├── decls[46] > verb:
    │   │   └── signature: Gauge(@primitives$I64) #69
    │   ├── decls[47] > type:
    │   │   ├── name: Crate #70
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[48] > verb:
    │   │   └── signature: Crate(^T) #71
    │   ├── decls[49] > type:
    │   │   ├── name: Slot #72
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[50] > verb:
    │   │   └── signature: Slot(T) #73
    │   ├── decls[51] > type:
    │   │   ├── name: Pointer #74
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[52] > verb:
    │   │   └── signature: Pointer(&T) #75
    │   ├── decls[53] > verb:
    │   │   └── signature: ^app$Crate[T] packed(^T) #76
    │   ├── decls[54] > verb:
    │   │   └── signature: app$Slot[T] slotted(T) #77
    │   ├── decls[55] > verb:
    │   │   └── signature: @primitives$I64 touched(&T) #78
    │   ├── decls[56] > verb:
    │   │   └── signature: ^app$Crate[T] widened(T) #79
    │   ├── decls[57] > verb:
    │   │   └── signature: @primitives$I64 forwarded(&T) #80
    │   ├── decls[58] > verb:
    │   │   └── signature: @primitives$I64 anywhere(&T) #81
    │   ├── decls[59] > verb:
    │   │   └── signature: @primitives$I64 counted(T) #82
    │   ├── decls[60] > verb:
    │   │   └── signature: @primitives$I64 weighed(this S) #83
    │   ├── decls[61] > verb:
    │   │   └── signature: @primitives$Unit kinds() #84
    │   ├── decls[62] > type:
    │   │   ├── name: Verdict #85
    │   │   ├── kind: value
    │   │   └── struct[0]: held : @primitives$Bool
    │   ├── decls[63] > verb:
    │   │   └── signature: implicit Verdict(@primitives$Bool) #86
    │   ├── decls[64] > verb:
    │   │   └── signature: implicit @primitives$Bool(app$Verdict) #87
    │   ├── decls[65] > type:
    │   │   ├── name: Coin #88
    │   │   ├── kind: value
    │   │   └── struct[0]: face : @primitives$I64
    │   ├── decls[66] > verb:
    │   │   └── signature: Coin(@primitives$I64) #89
    │   ├── decls[67] > verb:
    │   │   └── signature: app$Verdict ==(app$Coin, app$Coin) #90
    │   ├── decls[68] > type:
    │   │   ├── name: Dial #91
    │   │   ├── kind: value
    │   │   └── struct[0]: notch : @primitives$I64
    │   ├── decls[69] > verb:
    │   │   └── signature: Dial(@primitives$I64) #92
    │   ├── decls[70] > verb:
    │   │   └── signature: @primitives$Bool ==(app$Dial, app$Dial) #93
    │   ├── decls[71] > verb:
    │   │   └── signature: @primitives$Bool <(app$Dial, app$Dial) #94
    │   ├── decls[72] > verb:
    │   │   └── signature: @primitives$Bool matched(T, T) #95
    │   ├── decls[73] > verb:
    │   │   └── signature: @primitives$Bool unmatched(T, T) #96
    │   ├── decls[74] > verb:
    │   │   └── signature: @primitives$Bool reversed(T, T) #97
    │   ├── decls[75] > verb:
    │   │   └── signature: @primitives$Bool alike(T, T) #99
    │   ├── decls[76] > verb:
    │   │   └── signature: @primitives$Unit compared() #100
    │   ├── decls[77] > alias:
    │   │   ├── name: Int #101
    │   │   └── target: @primitives$I64
    │   ├── decls[78] > alias:
    │   │   ├── name: Float #102
    │   │   └── target: @primitives$F64
    │   ├── decls[79] > alias:
    │   │   ├── name: Bool #103
    │   │   └── target: @primitives$Bool
    │   ├── decls[80] > alias:
    │   │   ├── name: Unit #104
    │   │   └── target: @primitives$Unit
    │   ├── decls[81] > alias:
    │   │   ├── name: String #105
    │   │   └── target: @primitives$String
    │   ├── decls[82] > alias:
    │   │   ├── name: Array #106
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[83] > verb:
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #107
    │   ├── decls[84] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #108
    │   ├── decls[85] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #109
    │   ├── decls[86] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #110
    │   ├── decls[87] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #111
    │   ├── decls[88] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #112
    │   ├── decls[89] > type:
    │   │   ├── name: Pair #113
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[90] > verb:
    │   │   └── signature: Pair(T, T) #114
    │   ├── decls[91] > verb:
    │   │   └── signature: T leftHalf(app$Pair[T]) #115
    │   ├── decls[92] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #116
    │   ├── decls[93] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #117
    │   ├── decls[94] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #118
    │   ├── decls[95] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #119
    │   ├── decls[96] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #120
    │   ├── decls[97] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #121
    │   ├── decls[98] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #122
    │   ├── decls[99] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #123
    │   ├── decls[100] > type:
    │   │   ├── name: Crew #124
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[101] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #125
    │   ├── decls[102] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #126
    │   ├── decls[103] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #127
    │   ├── decls[104] > type:
    │   │   ├── name: Holder #128
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[105] > verb:
    │   │   └── signature: Holder(T) #129
    │   ├── decls[106] > verb:
    │   │   └── signature: ^T relayed(^T) #130
    │   ├── decls[107] > verb:
    │   │   └── signature: ^T zeroed(T) #131
    │   ├── decls[108] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #132
    │   ├── decls[109] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #133
    │   ├── decls[110] > verb:
    │   │   └── signature: T twice(T) #136
    │   ├── decls[111] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #137
    │   ├── decls[112] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #138
    │   ├── decls[113] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #139
    │   ├── decls[114] > type:
    │   │   ├── name: Grain #142
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[115] > verb:
    │   │   └── signature: Grain(@concepts$Int) #143
    │   ├── decls[116] > verb:
    │   │   └── signature: Pair.zeros(T Zeroable) #144
    │   ├── decls[117] > type:
    │   │   ├── name: Duo #145
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[118] > type:
    │   │   ├── name: Rack #146
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[119] > type:
    │   │   ├── name: Tally #147
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[120] > verb:
    │   │   └── signature: Rack(T Type) #148
    │   ├── decls[121] > verb:
    │   │   └── signature: Tally(T Either, n @concepts$Int) #149
    │   ├── decls[122] > verb:
    │   │   └── signature: Tally(&T #Type, n @concepts$Int) #150
    │   ├── decls[123] > type:
    │   │   ├── name: Grid #151
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[124] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #152
    │   ├── decls[125] > verb:
    │   │   └── signature: @primitives$Unit racks() #153
    │   ├── decls[126] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #154
    │   ├── decls[127] > verb:
    │   │   └── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #155
    │   ├── decls[128] > verb:
    │   │   └── signature: T zeroOf(T Zeroable) #156
    │   ├── decls[129] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Either) #157
    │   ├── decls[130] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #158
    │   ├── decls[131] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #159
    │   ├── decls[132] > verb:
    │   │   └── signature: T unusedZero(T Zeroable) #160
    │   ├── decls[133] > verb:
    │   │   └── signature: @primitives$Unit takers() #161
    │   ├── decls[134] > type:
    │   │   ├── name: Steps #162
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[135] > verb:
    │   │   └── signature: Steps() #163
    │   ├── decls[136] > verb:
    │   │   └── signature: @primitives$Unit drives() #164
    │   ├── decls[137] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #165
    │   ├── decls[138] > verb:
    │   │   └── signature: @primitives$I64 spun() #166
    │   ├── decls[139] > type:
    │   │   ├── name: Saddlebag #167
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: items : @primitives$List[T]
    │   ├── decls[140] > subscript:
    │   │   └── signature: (this app$Saddlebag[T])[@primitives$I64] #168
    │   ├── decls[141] > verb:
    │   │   └── signature: @primitives$Unit tuckIn(this app$Saddlebag[T], T) mut #169
    │   ├── decls[142] > verb:
    │   │   └── signature: T saddled(this app$Saddlebag[T]) #170
    │   ├── decls[143] > verb:
    │   │   └── signature: @primitives$Unit retuck(this app$Saddlebag[T]) mut #171
    │   ├── decls[144] > type:
    │   │   ├── name: Mark #172
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[145] > verb:
    │   │   └── signature: Mark(@primitives$I64) #173
    │   ├── decls[146] > verb:
    │   │   └── signature: @primitives$I64 markOf(T) #174
    │   ├── decls[147] > verb:
    │   │   └── signature: @primitives$I64 keptOf(&T) #175
    │   ├── decls[148] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(T Either) #176
    │   ├── decls[149] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(^T #Type) #177
    │   ├── decls[150] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(&T #Type) #178
    │   ├── decls[151] > verb:
    │   │   └── signature: @primitives$I64 sided(T, U) #179
    │   ├── decls[152] > verb:
    │   │   └── signature: @primitives$I64 sided(U, T) #180
    │   ├── decls[153] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #181
    │   ├── decls[154] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #182
    │   ├── decls[155] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #183
    │   ├── decls[156] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #184
    │   ├── decls[157] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #185
    │   ├── decls[158] > verb:
    │   │   └── signature: @primitives$Unit modes() #186
    │   ├── decls[159] > type:
    │   │   ├── name: Arrow #187
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[160] > verb:
    │   │   └── signature: Arrow(@primitives$I64) #188
    │   ├── decls[161] > type:
    │   │   ├── name: Armory #189
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[162] > verb:
    │   │   └── signature: Armory(^T #Type) #190
    │   ├── decls[163] > verb:
    │   │   └── signature: Armory(&T #Type) #191
    │   ├── decls[164] > alias:
    │   │   ├── name: Stocked #192
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[165] > alias:
    │   │   ├── name: Lent #193
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[166] > type:
    │   │   ├── name: Vault #194
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[167] > type:
    │   │   ├── name: Quiver #195
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[168] > verb:
    │   │   └── signature: Quiver() #196
    │   ├── decls[169] > type:
    │   │   ├── name: Sheath #197
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[170] > type:
    │   │   ├── name: Pin #198
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[171] > alias:
    │   │   ├── name: Lending #199
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[172] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #200
    │   ├── decls[173] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #201
    │   ├── decls[174] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #202
    │   ├── decls[175] > verb:
    │   │   └── signature: @primitives$Unit ownerLists() #203
    │   ├── decls[176] > type:
    │   │   ├── name: Bow #206
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[177] > verb:
    │   │   └── signature: Bow() #207
    │   ├── decls[178] > verb:
    │   │   └── signature: @primitives$Unit fire(this app$Bow) mut #208
    │   ├── decls[179] > verb:
    │   │   └── signature: @primitives$Unit volley(this T) mut #209
    │   ├── decls[180] > type:
    │   │   ├── name: Gunrack #210
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[181] > alias:
    │   │   ├── name: Arrayed #211
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[182] > alias:
    │   │   ├── name: Pointed #212
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[183] > type:
    │   │   ├── name: Scoreboard #216
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[184] > verb:
    │   │   └── signature: Scoreboard() #217
    │   ├── decls[185] > verb:
    │   │   └── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #218
    │   ├── decls[186] > verb:
    │   │   └── signature: T merged(T) #219
    │   ├── decls[187] > verb:
    │   │   └── signature: @primitives$Unit salvo(this T) mut #221
    │   ├── decls[188] > type:
    │   │   ├── name: Medal #224
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[189] > verb:
    │   │   └── signature: Medal(T) #225
    │   ├── decls[190] > verb:
    │   │   └── signature: @primitives$Unit shine(this app$Medal[T]) #226
    │   ├── decls[191] > verb:
    │   │   └── signature: @primitives$Unit buffed(T) #227
    │   ├── decls[192] > type:
    │   │   ├── name: Stag #232
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[193] > verb:
    │   │   └── signature: Stag() #233
    │   ├── decls[194] > verb:
    │   │   └── signature: @primitives$Unit spotted(this app$Stag) #234
    │   ├── decls[195] > type:
    │   │   ├── name: Longbow #235
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[196] > verb:
    │   │   └── signature: Longbow() #236
    │   ├── decls[197] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Longbow, U) #237
    │   ├── decls[198] > verb:
    │   │   └── signature: @primitives$Unit volleyAt(this T, U) #238
    │   ├── decls[199] > type:
    │   │   ├── name: Javelin #240
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[200] > verb:
    │   │   └── signature: Javelin() #241
    │   ├── decls[201] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Javelin, U) #242
    │   ├── decls[202] > type:
    │   │   ├── name: Ruler #245
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[203] > verb:
    │   │   └── signature: Ruler() #246
    │   ├── decls[204] > verb:
    │   │   └── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #247
    │   ├── decls[205] > verb:
    │   │   └── signature: @primitives$Unit measured(T) #248
    │   ├── decls[206] > type:
    │   │   ├── name: Counted #251
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[207] > verb:
    │   │   └── signature: Counted(@concepts$Int) #252
    │   ├── decls[208] > verb:
    │   │   └── signature: T fromZero(T FromLiteral) #253
    │   ├── decls[209] > type:
    │   │   ├── name: Inn #256
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[210] > verb:
    │   │   └── signature: Inn() #257
    │   ├── decls[211] > verb:
    │   │   └── signature: @primitives$Unit host(this app$Inn, U Type) #258
    │   ├── decls[212] > verb:
    │   │   └── signature: @primitives$Unit lodged(T) #259
    │   ├── decls[213] > verb:
    │   │   └── signature: Inn.cap() #262
    │   ├── decls[214] > verb:
    │   │   └── signature: @primitives$I64 capOf(T Capped) #263
    │   ├── decls[215] > type:
    │   │   ├── name: Saber #272
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[216] > verb:
    │   │   └── signature: Saber() #273
    │   ├── decls[217] > verb:
    │   │   └── signature: @primitives$Unit cut(this app$Saber, U) #274
    │   ├── decls[218] > verb:
    │   │   └── signature: @primitives$Unit slashed(T) #275
    │   ├── decls[219] > verb:
    │   │   └── signature: @primitives$Unit buffedUp(T) #283
    │   ├── decls[220] > verb:
    │   │   └── signature: @primitives$Unit glazed(T) #284
    │   ├── decls[221] > verb:
    │   │   └── signature: @primitives$Unit varnished(T) #287
    │   ├── decls[222] > type:
    │   │   ├── name: Brooch #288
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[223] > verb:
    │   │   └── signature: Brooch() #289
    │   ├── decls[224] > verb:
    │   │   └── signature: @primitives$Unit burnish(this app$Brooch) #290
    │   ├── decls[225] > verb:
    │   │   └── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #291
    │   ├── decls[226] > verb:
    │   │   └── signature: @primitives$Unit combed(T) #296
    │   ├── decls[227] > verb:
    │   │   └── signature: @primitives$Unit grained(T) #297
    │   ├── decls[228] > verb:
    │   │   └── signature: @primitives$I64 tracking(T) #303
    │   ├── decls[229] > verb:
    │   │   └── signature: @primitives$I64 volleying(T) #304
    │   ├── decls[230] > type:
    │   │   ├── name: Plank #305
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[231] > verb:
    │   │   └── signature: Plank() #306
    │   ├── decls[232] > verb:
    │   │   └── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #307
    │   ├── decls[233] > verb:
    │   │   └── signature: Inn.vacancy() #308
    │   ├── decls[234] > type:
    │   │   ├── name: Larder #313
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[235] > verb:
    │   │   └── signature: Larder() #314
    │   ├── decls[236] > verb:
    │   │   └── signature: @primitives$Unit restockFrom(this app$Larder, U Shelving, U.Item) #315
    │   ├── decls[237] > verb:
    │   │   └── signature: @primitives$Unit stockedUp(T) #316
    │   ├── decls[238] > verb:
    │   │   └── signature: @primitives$Unit armed() #317
    │   ├── decls[239] > verb:
    │   │   └── signature: @primitives$F64 weighed(T) #318
    │   ├── decls[240] > type:
    │   │   ├── name: Level #319
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[241] > verb:
    │   │   └── signature: Level(@primitives$I64) #320
    │   ├── decls[242] > type:
    │   │   ├── name: Knob #321
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[243] > verb:
    │   │   └── signature: Knob(app$Level) #322
    │   ├── decls[244] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #323
    │   ├── decls[245] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #324
    │   ├── decls[246] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #325
    │   ├── decls[247] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #326
    │   ├── decls[248] > verb:
    │   │   └── signature: @primitives$Unit looped() #327
    │   ├── decls[249] > type:
    │   │   ├── name: Grip #328
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[250] > verb:
    │   │   └── signature: Grip(&app$Knob) #329
    │   ├── decls[251] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #330
    │   ├── decls[252] > verb:
    │   │   └── signature: @primitives$Unit gripped() #331
    │   ├── decls[253] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #332
    │   ├── decls[254] > verb:
    │   │   └── signature: @primitives$Unit felt() #333
    │   ├── decls[255] > type:
    │   │   ├── name: Dock #334
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[256] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #335
    │   ├── decls[257] > verb:
    │   │   └── signature: @primitives$Unit bound() #336
    │   ├── decls[258] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #337
    │   ├── decls[259] > verb:
    │   │   └── signature: @primitives$Unit shared() #338
    │   ├── decls[260] > verb:
    │   │   └── signature: @primitives$Unit arms() #339
    │   ├── decls[261] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #340
    │   └── decls[262] > verb:
    │       └── signature: @primitives$Unit settledFirst() #341
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #342
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #343
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #344
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #345
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #346
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #347
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #348
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #349
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #350
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #351
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #352
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #353
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #354
        ├── decls[13] > type:
        │   ├── name: Shape #355
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #356
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #357
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #358
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #359
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #360
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #361
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #362
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #363
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #364
        ├── decls[23] > verb:
        │   └── signature: implicit @primitives$String(shapes$Vec2) #365
        └── decls[24] > verb:
            └── signature: @primitives$F64 heft(shapes$Vec2) #368
