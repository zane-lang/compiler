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
    │   │   └── signature: @primitives$Bool alike(T, T) #98
    │   ├── decls[75] > verb:
    │   │   └── signature: @primitives$Unit compared() #99
    │   ├── decls[76] > alias:
    │   │   ├── name: Int #100
    │   │   └── target: @primitives$I64
    │   ├── decls[77] > alias:
    │   │   ├── name: Float #101
    │   │   └── target: @primitives$F64
    │   ├── decls[78] > alias:
    │   │   ├── name: Bool #102
    │   │   └── target: @primitives$Bool
    │   ├── decls[79] > alias:
    │   │   ├── name: Unit #103
    │   │   └── target: @primitives$Unit
    │   ├── decls[80] > alias:
    │   │   ├── name: String #104
    │   │   └── target: @primitives$String
    │   ├── decls[81] > alias:
    │   │   ├── name: Array #105
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[82] > verb:
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #106
    │   ├── decls[83] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #107
    │   ├── decls[84] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #108
    │   ├── decls[85] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #109
    │   ├── decls[86] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #110
    │   ├── decls[87] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #111
    │   ├── decls[88] > type:
    │   │   ├── name: Pair #112
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[89] > verb:
    │   │   └── signature: Pair(T, T) #113
    │   ├── decls[90] > verb:
    │   │   └── signature: T leftHalf(app$Pair[T]) #114
    │   ├── decls[91] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #115
    │   ├── decls[92] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #116
    │   ├── decls[93] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #117
    │   ├── decls[94] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #118
    │   ├── decls[95] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #119
    │   ├── decls[96] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #120
    │   ├── decls[97] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #121
    │   ├── decls[98] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #122
    │   ├── decls[99] > type:
    │   │   ├── name: Crew #123
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[100] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #124
    │   ├── decls[101] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #125
    │   ├── decls[102] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #126
    │   ├── decls[103] > type:
    │   │   ├── name: Holder #127
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[104] > verb:
    │   │   └── signature: Holder(T) #128
    │   ├── decls[105] > verb:
    │   │   └── signature: ^T relayed(^T) #129
    │   ├── decls[106] > verb:
    │   │   └── signature: ^T zeroed(T) #130
    │   ├── decls[107] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #131
    │   ├── decls[108] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #132
    │   ├── decls[109] > verb:
    │   │   └── signature: T twice(T) #135
    │   ├── decls[110] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #136
    │   ├── decls[111] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #137
    │   ├── decls[112] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #138
    │   ├── decls[113] > type:
    │   │   ├── name: Grain #141
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[114] > verb:
    │   │   └── signature: Grain(@concepts$Int) #142
    │   ├── decls[115] > verb:
    │   │   └── signature: Pair.zeros(T Zeroable) #143
    │   ├── decls[116] > type:
    │   │   ├── name: Duo #144
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[117] > type:
    │   │   ├── name: Rack #145
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[118] > type:
    │   │   ├── name: Tally #146
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[119] > verb:
    │   │   └── signature: Rack(T Type) #147
    │   ├── decls[120] > verb:
    │   │   └── signature: Tally(T Either, n @concepts$Int) #148
    │   ├── decls[121] > verb:
    │   │   └── signature: Tally(&T #Type, n @concepts$Int) #149
    │   ├── decls[122] > type:
    │   │   ├── name: Grid #150
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[123] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #151
    │   ├── decls[124] > verb:
    │   │   └── signature: @primitives$Unit racks() #152
    │   ├── decls[125] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #153
    │   ├── decls[126] > verb:
    │   │   └── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #154
    │   ├── decls[127] > verb:
    │   │   └── signature: T zeroOf(T Zeroable) #155
    │   ├── decls[128] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Either) #156
    │   ├── decls[129] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #157
    │   ├── decls[130] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #158
    │   ├── decls[131] > verb:
    │   │   └── signature: T unusedZero(T Zeroable) #159
    │   ├── decls[132] > verb:
    │   │   └── signature: @primitives$Unit takers() #160
    │   ├── decls[133] > type:
    │   │   ├── name: Steps #161
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[134] > verb:
    │   │   └── signature: Steps() #162
    │   ├── decls[135] > verb:
    │   │   └── signature: @primitives$Unit drives() #163
    │   ├── decls[136] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #164
    │   ├── decls[137] > verb:
    │   │   └── signature: @primitives$I64 spun() #165
    │   ├── decls[138] > type:
    │   │   ├── name: Saddlebag #166
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: items : @primitives$List[T]
    │   ├── decls[139] > subscript:
    │   │   └── signature: (this app$Saddlebag[T])[@primitives$I64] #167
    │   ├── decls[140] > verb:
    │   │   └── signature: @primitives$Unit tuckIn(this app$Saddlebag[T], T) mut #168
    │   ├── decls[141] > verb:
    │   │   └── signature: T saddled(this app$Saddlebag[T]) #169
    │   ├── decls[142] > verb:
    │   │   └── signature: @primitives$Unit retuck(this app$Saddlebag[T]) mut #170
    │   ├── decls[143] > type:
    │   │   ├── name: Mark #171
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[144] > verb:
    │   │   └── signature: Mark(@primitives$I64) #172
    │   ├── decls[145] > verb:
    │   │   └── signature: @primitives$I64 markOf(T) #173
    │   ├── decls[146] > verb:
    │   │   └── signature: @primitives$I64 keptOf(&T) #174
    │   ├── decls[147] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(T Either) #175
    │   ├── decls[148] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(^T #Type) #176
    │   ├── decls[149] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(&T #Type) #177
    │   ├── decls[150] > verb:
    │   │   └── signature: @primitives$I64 sided(T, U) #178
    │   ├── decls[151] > verb:
    │   │   └── signature: @primitives$I64 sided(U, T) #179
    │   ├── decls[152] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #180
    │   ├── decls[153] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #181
    │   ├── decls[154] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #182
    │   ├── decls[155] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #183
    │   ├── decls[156] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #184
    │   ├── decls[157] > verb:
    │   │   └── signature: @primitives$Unit modes() #185
    │   ├── decls[158] > type:
    │   │   ├── name: Arrow #186
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[159] > verb:
    │   │   └── signature: Arrow(@primitives$I64) #187
    │   ├── decls[160] > type:
    │   │   ├── name: Armory #188
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[161] > verb:
    │   │   └── signature: Armory(^T #Type) #189
    │   ├── decls[162] > verb:
    │   │   └── signature: Armory(&T #Type) #190
    │   ├── decls[163] > alias:
    │   │   ├── name: Stocked #191
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[164] > alias:
    │   │   ├── name: Lent #192
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[165] > type:
    │   │   ├── name: Vault #193
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[166] > type:
    │   │   ├── name: Quiver #194
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[167] > verb:
    │   │   └── signature: Quiver() #195
    │   ├── decls[168] > type:
    │   │   ├── name: Sheath #196
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[169] > type:
    │   │   ├── name: Pin #197
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[170] > alias:
    │   │   ├── name: Lending #198
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[171] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #199
    │   ├── decls[172] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #200
    │   ├── decls[173] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #201
    │   ├── decls[174] > verb:
    │   │   └── signature: @primitives$Unit ownerLists() #202
    │   ├── decls[175] > type:
    │   │   ├── name: Bow #205
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[176] > verb:
    │   │   └── signature: Bow() #206
    │   ├── decls[177] > verb:
    │   │   └── signature: @primitives$Unit fire(this app$Bow) mut #207
    │   ├── decls[178] > verb:
    │   │   └── signature: @primitives$Unit volley(this T) mut #208
    │   ├── decls[179] > type:
    │   │   ├── name: Gunrack #209
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[180] > alias:
    │   │   ├── name: Arrayed #210
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[181] > alias:
    │   │   ├── name: Pointed #211
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[182] > type:
    │   │   ├── name: Scoreboard #215
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[183] > verb:
    │   │   └── signature: Scoreboard() #216
    │   ├── decls[184] > verb:
    │   │   └── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #217
    │   ├── decls[185] > verb:
    │   │   └── signature: T merged(T) #218
    │   ├── decls[186] > verb:
    │   │   └── signature: @primitives$Unit salvo(this T) mut #220
    │   ├── decls[187] > type:
    │   │   ├── name: Medal #223
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[188] > verb:
    │   │   └── signature: Medal(T) #224
    │   ├── decls[189] > verb:
    │   │   └── signature: @primitives$Unit shine(this app$Medal[T]) #225
    │   ├── decls[190] > verb:
    │   │   └── signature: @primitives$Unit buffed(T) #226
    │   ├── decls[191] > type:
    │   │   ├── name: Stag #231
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[192] > verb:
    │   │   └── signature: Stag() #232
    │   ├── decls[193] > verb:
    │   │   └── signature: @primitives$Unit spotted(this app$Stag) #233
    │   ├── decls[194] > type:
    │   │   ├── name: Longbow #234
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[195] > verb:
    │   │   └── signature: Longbow() #235
    │   ├── decls[196] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Longbow, U) #236
    │   ├── decls[197] > verb:
    │   │   └── signature: @primitives$Unit volleyAt(this T, U) #237
    │   ├── decls[198] > type:
    │   │   ├── name: Javelin #239
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[199] > verb:
    │   │   └── signature: Javelin() #240
    │   ├── decls[200] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Javelin, U) #241
    │   ├── decls[201] > type:
    │   │   ├── name: Ruler #244
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[202] > verb:
    │   │   └── signature: Ruler() #245
    │   ├── decls[203] > verb:
    │   │   └── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #246
    │   ├── decls[204] > verb:
    │   │   └── signature: @primitives$Unit measured(T) #247
    │   ├── decls[205] > type:
    │   │   ├── name: Counted #250
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[206] > verb:
    │   │   └── signature: Counted(@concepts$Int) #251
    │   ├── decls[207] > verb:
    │   │   └── signature: T fromZero(T FromLiteral) #252
    │   ├── decls[208] > type:
    │   │   ├── name: Inn #255
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[209] > verb:
    │   │   └── signature: Inn() #256
    │   ├── decls[210] > verb:
    │   │   └── signature: @primitives$Unit host(this app$Inn, U Type) #257
    │   ├── decls[211] > verb:
    │   │   └── signature: @primitives$Unit lodged(T) #258
    │   ├── decls[212] > verb:
    │   │   └── signature: Inn.cap() #261
    │   ├── decls[213] > verb:
    │   │   └── signature: @primitives$I64 capOf(T Capped) #262
    │   ├── decls[214] > type:
    │   │   ├── name: Saber #271
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[215] > verb:
    │   │   └── signature: Saber() #272
    │   ├── decls[216] > verb:
    │   │   └── signature: @primitives$Unit cut(this app$Saber, U) #273
    │   ├── decls[217] > verb:
    │   │   └── signature: @primitives$Unit slashed(T) #274
    │   ├── decls[218] > verb:
    │   │   └── signature: @primitives$Unit buffedUp(T) #282
    │   ├── decls[219] > verb:
    │   │   └── signature: @primitives$Unit glazed(T) #283
    │   ├── decls[220] > verb:
    │   │   └── signature: @primitives$Unit varnished(T) #286
    │   ├── decls[221] > type:
    │   │   ├── name: Brooch #287
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[222] > verb:
    │   │   └── signature: Brooch() #288
    │   ├── decls[223] > verb:
    │   │   └── signature: @primitives$Unit burnish(this app$Brooch) #289
    │   ├── decls[224] > verb:
    │   │   └── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #290
    │   ├── decls[225] > verb:
    │   │   └── signature: @primitives$Unit combed(T) #295
    │   ├── decls[226] > verb:
    │   │   └── signature: @primitives$Unit grained(T) #296
    │   ├── decls[227] > verb:
    │   │   └── signature: @primitives$I64 tracking(T) #302
    │   ├── decls[228] > verb:
    │   │   └── signature: @primitives$I64 volleying(T) #303
    │   ├── decls[229] > type:
    │   │   ├── name: Plank #304
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[230] > verb:
    │   │   └── signature: Plank() #305
    │   ├── decls[231] > verb:
    │   │   └── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #306
    │   ├── decls[232] > verb:
    │   │   └── signature: Inn.vacancy() #307
    │   ├── decls[233] > type:
    │   │   ├── name: Larder #312
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[234] > verb:
    │   │   └── signature: Larder() #313
    │   ├── decls[235] > verb:
    │   │   └── signature: @primitives$Unit restockFrom(this app$Larder, U Shelving, U.Item) #314
    │   ├── decls[236] > verb:
    │   │   └── signature: @primitives$Unit stockedUp(T) #315
    │   ├── decls[237] > verb:
    │   │   └── signature: @primitives$Unit armed() #316
    │   ├── decls[238] > verb:
    │   │   └── signature: @primitives$F64 weighed(T) #317
    │   ├── decls[239] > type:
    │   │   ├── name: Level #318
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[240] > verb:
    │   │   └── signature: Level(@primitives$I64) #319
    │   ├── decls[241] > type:
    │   │   ├── name: Knob #320
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[242] > verb:
    │   │   └── signature: Knob(app$Level) #321
    │   ├── decls[243] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #322
    │   ├── decls[244] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #323
    │   ├── decls[245] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #324
    │   ├── decls[246] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #325
    │   ├── decls[247] > verb:
    │   │   └── signature: @primitives$Unit looped() #326
    │   ├── decls[248] > type:
    │   │   ├── name: Grip #327
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[249] > verb:
    │   │   └── signature: Grip(&app$Knob) #328
    │   ├── decls[250] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #329
    │   ├── decls[251] > verb:
    │   │   └── signature: @primitives$Unit gripped() #330
    │   ├── decls[252] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #331
    │   ├── decls[253] > verb:
    │   │   └── signature: @primitives$Unit felt() #332
    │   ├── decls[254] > type:
    │   │   ├── name: Dock #333
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[255] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #334
    │   ├── decls[256] > verb:
    │   │   └── signature: @primitives$Unit bound() #335
    │   ├── decls[257] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #336
    │   ├── decls[258] > verb:
    │   │   └── signature: @primitives$Unit shared() #337
    │   ├── decls[259] > verb:
    │   │   └── signature: @primitives$Unit arms() #338
    │   ├── decls[260] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #339
    │   └── decls[261] > verb:
    │       └── signature: @primitives$Unit settledFirst() #340
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #341
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #342
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #343
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #344
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #345
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #346
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #347
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #348
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #349
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #350
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #351
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #352
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #353
        ├── decls[13] > type:
        │   ├── name: Shape #354
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #355
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #356
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #357
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #358
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #359
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #360
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #361
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #362
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #363
        ├── decls[23] > verb:
        │   └── signature: implicit @primitives$String(shapes$Vec2) #364
        └── decls[24] > verb:
            └── signature: @primitives$F64 heft(shapes$Vec2) #367
