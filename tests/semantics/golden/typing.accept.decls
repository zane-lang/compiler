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
    │   │   └── signature: @primitives$Bool matched(T, T) #94
    │   ├── decls[72] > verb:
    │   │   └── signature: @primitives$Bool unmatched(T, T) #95
    │   ├── decls[73] > verb:
    │   │   └── signature: @primitives$Bool alike(T, T) #97
    │   ├── decls[74] > verb:
    │   │   └── signature: @primitives$Unit compared() #98
    │   ├── decls[75] > alias:
    │   │   ├── name: Int #99
    │   │   └── target: @primitives$I64
    │   ├── decls[76] > alias:
    │   │   ├── name: Float #100
    │   │   └── target: @primitives$F64
    │   ├── decls[77] > alias:
    │   │   ├── name: Bool #101
    │   │   └── target: @primitives$Bool
    │   ├── decls[78] > alias:
    │   │   ├── name: Unit #102
    │   │   └── target: @primitives$Unit
    │   ├── decls[79] > alias:
    │   │   ├── name: String #103
    │   │   └── target: @primitives$String
    │   ├── decls[80] > alias:
    │   │   ├── name: Array #104
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[81] > verb:
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #105
    │   ├── decls[82] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #106
    │   ├── decls[83] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #107
    │   ├── decls[84] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #108
    │   ├── decls[85] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #109
    │   ├── decls[86] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #110
    │   ├── decls[87] > type:
    │   │   ├── name: Pair #111
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[88] > verb:
    │   │   └── signature: Pair(T, T) #112
    │   ├── decls[89] > verb:
    │   │   └── signature: T leftHalf(app$Pair[T]) #113
    │   ├── decls[90] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #114
    │   ├── decls[91] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #115
    │   ├── decls[92] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #116
    │   ├── decls[93] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #117
    │   ├── decls[94] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #118
    │   ├── decls[95] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #119
    │   ├── decls[96] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #120
    │   ├── decls[97] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #121
    │   ├── decls[98] > type:
    │   │   ├── name: Crew #122
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[99] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #123
    │   ├── decls[100] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #124
    │   ├── decls[101] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #125
    │   ├── decls[102] > type:
    │   │   ├── name: Holder #126
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[103] > verb:
    │   │   └── signature: Holder(T) #127
    │   ├── decls[104] > verb:
    │   │   └── signature: ^T relayed(^T) #128
    │   ├── decls[105] > verb:
    │   │   └── signature: ^T zeroed(T) #129
    │   ├── decls[106] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #130
    │   ├── decls[107] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #131
    │   ├── decls[108] > verb:
    │   │   └── signature: T twice(T) #134
    │   ├── decls[109] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #135
    │   ├── decls[110] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #136
    │   ├── decls[111] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #137
    │   ├── decls[112] > type:
    │   │   ├── name: Grain #140
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[113] > verb:
    │   │   └── signature: Grain(@concepts$Int) #141
    │   ├── decls[114] > verb:
    │   │   └── signature: Pair.zeros(T Zeroable) #142
    │   ├── decls[115] > type:
    │   │   ├── name: Duo #143
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[116] > type:
    │   │   ├── name: Rack #144
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[117] > type:
    │   │   ├── name: Tally #145
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[118] > verb:
    │   │   └── signature: Rack(T Type) #146
    │   ├── decls[119] > verb:
    │   │   └── signature: Tally(T Either, n @concepts$Int) #147
    │   ├── decls[120] > verb:
    │   │   └── signature: Tally(&T #Type, n @concepts$Int) #148
    │   ├── decls[121] > type:
    │   │   ├── name: Grid #149
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[122] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #150
    │   ├── decls[123] > verb:
    │   │   └── signature: @primitives$Unit racks() #151
    │   ├── decls[124] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #152
    │   ├── decls[125] > verb:
    │   │   └── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #153
    │   ├── decls[126] > verb:
    │   │   └── signature: T zeroOf(T Zeroable) #154
    │   ├── decls[127] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Either) #155
    │   ├── decls[128] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #156
    │   ├── decls[129] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #157
    │   ├── decls[130] > verb:
    │   │   └── signature: T unusedZero(T Zeroable) #158
    │   ├── decls[131] > verb:
    │   │   └── signature: @primitives$Unit takers() #159
    │   ├── decls[132] > type:
    │   │   ├── name: Steps #160
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[133] > verb:
    │   │   └── signature: Steps() #161
    │   ├── decls[134] > verb:
    │   │   └── signature: @primitives$Unit drives() #162
    │   ├── decls[135] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #163
    │   ├── decls[136] > verb:
    │   │   └── signature: @primitives$I64 spun() #164
    │   ├── decls[137] > type:
    │   │   ├── name: Saddlebag #165
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: items : @primitives$List[T]
    │   ├── decls[138] > subscript:
    │   │   └── signature: (this app$Saddlebag[T])[@primitives$I64] #166
    │   ├── decls[139] > verb:
    │   │   └── signature: @primitives$Unit tuckIn(this app$Saddlebag[T], T) mut #167
    │   ├── decls[140] > verb:
    │   │   └── signature: T saddled(this app$Saddlebag[T]) #168
    │   ├── decls[141] > verb:
    │   │   └── signature: @primitives$Unit retuck(this app$Saddlebag[T]) mut #169
    │   ├── decls[142] > type:
    │   │   ├── name: Mark #170
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[143] > verb:
    │   │   └── signature: Mark(@primitives$I64) #171
    │   ├── decls[144] > verb:
    │   │   └── signature: @primitives$I64 markOf(T) #172
    │   ├── decls[145] > verb:
    │   │   └── signature: @primitives$I64 keptOf(&T) #173
    │   ├── decls[146] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(T Either) #174
    │   ├── decls[147] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(^T #Type) #175
    │   ├── decls[148] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(&T #Type) #176
    │   ├── decls[149] > verb:
    │   │   └── signature: @primitives$I64 sided(T, U) #177
    │   ├── decls[150] > verb:
    │   │   └── signature: @primitives$I64 sided(U, T) #178
    │   ├── decls[151] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #179
    │   ├── decls[152] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #180
    │   ├── decls[153] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #181
    │   ├── decls[154] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #182
    │   ├── decls[155] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #183
    │   ├── decls[156] > verb:
    │   │   └── signature: @primitives$Unit modes() #184
    │   ├── decls[157] > type:
    │   │   ├── name: Arrow #185
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[158] > verb:
    │   │   └── signature: Arrow(@primitives$I64) #186
    │   ├── decls[159] > type:
    │   │   ├── name: Armory #187
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[160] > verb:
    │   │   └── signature: Armory(^T #Type) #188
    │   ├── decls[161] > verb:
    │   │   └── signature: Armory(&T #Type) #189
    │   ├── decls[162] > alias:
    │   │   ├── name: Stocked #190
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[163] > alias:
    │   │   ├── name: Lent #191
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[164] > type:
    │   │   ├── name: Vault #192
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[165] > type:
    │   │   ├── name: Quiver #193
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[166] > verb:
    │   │   └── signature: Quiver() #194
    │   ├── decls[167] > type:
    │   │   ├── name: Sheath #195
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[168] > type:
    │   │   ├── name: Pin #196
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[169] > alias:
    │   │   ├── name: Lending #197
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[170] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #198
    │   ├── decls[171] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #199
    │   ├── decls[172] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #200
    │   ├── decls[173] > verb:
    │   │   └── signature: @primitives$Unit ownerLists() #201
    │   ├── decls[174] > type:
    │   │   ├── name: Bow #204
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[175] > verb:
    │   │   └── signature: Bow() #205
    │   ├── decls[176] > verb:
    │   │   └── signature: @primitives$Unit fire(this app$Bow) mut #206
    │   ├── decls[177] > verb:
    │   │   └── signature: @primitives$Unit volley(this T) mut #207
    │   ├── decls[178] > type:
    │   │   ├── name: Gunrack #208
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[179] > alias:
    │   │   ├── name: Arrayed #209
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[180] > alias:
    │   │   ├── name: Pointed #210
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[181] > type:
    │   │   ├── name: Scoreboard #214
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[182] > verb:
    │   │   └── signature: Scoreboard() #215
    │   ├── decls[183] > verb:
    │   │   └── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #216
    │   ├── decls[184] > verb:
    │   │   └── signature: T merged(T) #217
    │   ├── decls[185] > verb:
    │   │   └── signature: @primitives$Unit salvo(this T) mut #219
    │   ├── decls[186] > type:
    │   │   ├── name: Medal #222
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[187] > verb:
    │   │   └── signature: Medal(T) #223
    │   ├── decls[188] > verb:
    │   │   └── signature: @primitives$Unit shine(this app$Medal[T]) #224
    │   ├── decls[189] > verb:
    │   │   └── signature: @primitives$Unit buffed(T) #225
    │   ├── decls[190] > type:
    │   │   ├── name: Stag #230
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[191] > verb:
    │   │   └── signature: Stag() #231
    │   ├── decls[192] > verb:
    │   │   └── signature: @primitives$Unit spotted(this app$Stag) #232
    │   ├── decls[193] > type:
    │   │   ├── name: Longbow #233
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[194] > verb:
    │   │   └── signature: Longbow() #234
    │   ├── decls[195] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Longbow, U) #235
    │   ├── decls[196] > verb:
    │   │   └── signature: @primitives$Unit volleyAt(this T, U) #236
    │   ├── decls[197] > type:
    │   │   ├── name: Javelin #238
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[198] > verb:
    │   │   └── signature: Javelin() #239
    │   ├── decls[199] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Javelin, U) #240
    │   ├── decls[200] > type:
    │   │   ├── name: Ruler #243
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[201] > verb:
    │   │   └── signature: Ruler() #244
    │   ├── decls[202] > verb:
    │   │   └── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #245
    │   ├── decls[203] > verb:
    │   │   └── signature: @primitives$Unit measured(T) #246
    │   ├── decls[204] > type:
    │   │   ├── name: Counted #249
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[205] > verb:
    │   │   └── signature: Counted(@concepts$Int) #250
    │   ├── decls[206] > verb:
    │   │   └── signature: T fromZero(T FromLiteral) #251
    │   ├── decls[207] > type:
    │   │   ├── name: Inn #254
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[208] > verb:
    │   │   └── signature: Inn() #255
    │   ├── decls[209] > verb:
    │   │   └── signature: @primitives$Unit host(this app$Inn, U Type) #256
    │   ├── decls[210] > verb:
    │   │   └── signature: @primitives$Unit lodged(T) #257
    │   ├── decls[211] > verb:
    │   │   └── signature: Inn.cap() #260
    │   ├── decls[212] > verb:
    │   │   └── signature: @primitives$I64 capOf(T Capped) #261
    │   ├── decls[213] > type:
    │   │   ├── name: Saber #270
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[214] > verb:
    │   │   └── signature: Saber() #271
    │   ├── decls[215] > verb:
    │   │   └── signature: @primitives$Unit cut(this app$Saber, U) #272
    │   ├── decls[216] > verb:
    │   │   └── signature: @primitives$Unit slashed(T) #273
    │   ├── decls[217] > verb:
    │   │   └── signature: @primitives$Unit buffedUp(T) #281
    │   ├── decls[218] > verb:
    │   │   └── signature: @primitives$Unit glazed(T) #282
    │   ├── decls[219] > verb:
    │   │   └── signature: @primitives$Unit varnished(T) #285
    │   ├── decls[220] > type:
    │   │   ├── name: Brooch #286
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[221] > verb:
    │   │   └── signature: Brooch() #287
    │   ├── decls[222] > verb:
    │   │   └── signature: @primitives$Unit burnish(this app$Brooch) #288
    │   ├── decls[223] > verb:
    │   │   └── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #289
    │   ├── decls[224] > verb:
    │   │   └── signature: @primitives$Unit combed(T) #294
    │   ├── decls[225] > verb:
    │   │   └── signature: @primitives$Unit grained(T) #295
    │   ├── decls[226] > verb:
    │   │   └── signature: @primitives$I64 tracking(T) #301
    │   ├── decls[227] > verb:
    │   │   └── signature: @primitives$I64 volleying(T) #302
    │   ├── decls[228] > type:
    │   │   ├── name: Plank #303
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[229] > verb:
    │   │   └── signature: Plank() #304
    │   ├── decls[230] > verb:
    │   │   └── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #305
    │   ├── decls[231] > verb:
    │   │   └── signature: Inn.vacancy() #306
    │   ├── decls[232] > type:
    │   │   ├── name: Larder #311
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[233] > verb:
    │   │   └── signature: Larder() #312
    │   ├── decls[234] > verb:
    │   │   └── signature: @primitives$Unit restockFrom(this app$Larder, U Shelving, U.Item) #313
    │   ├── decls[235] > verb:
    │   │   └── signature: @primitives$Unit stockedUp(T) #314
    │   ├── decls[236] > verb:
    │   │   └── signature: @primitives$Unit armed() #315
    │   ├── decls[237] > verb:
    │   │   └── signature: @primitives$F64 weighed(T) #316
    │   ├── decls[238] > type:
    │   │   ├── name: Level #317
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[239] > verb:
    │   │   └── signature: Level(@primitives$I64) #318
    │   ├── decls[240] > type:
    │   │   ├── name: Knob #319
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[241] > verb:
    │   │   └── signature: Knob(app$Level) #320
    │   ├── decls[242] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #321
    │   ├── decls[243] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #322
    │   ├── decls[244] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #323
    │   ├── decls[245] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #324
    │   ├── decls[246] > verb:
    │   │   └── signature: @primitives$Unit looped() #325
    │   ├── decls[247] > type:
    │   │   ├── name: Grip #326
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[248] > verb:
    │   │   └── signature: Grip(&app$Knob) #327
    │   ├── decls[249] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #328
    │   ├── decls[250] > verb:
    │   │   └── signature: @primitives$Unit gripped() #329
    │   ├── decls[251] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #330
    │   ├── decls[252] > verb:
    │   │   └── signature: @primitives$Unit felt() #331
    │   ├── decls[253] > type:
    │   │   ├── name: Dock #332
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[254] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #333
    │   ├── decls[255] > verb:
    │   │   └── signature: @primitives$Unit bound() #334
    │   ├── decls[256] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #335
    │   ├── decls[257] > verb:
    │   │   └── signature: @primitives$Unit shared() #336
    │   ├── decls[258] > verb:
    │   │   └── signature: @primitives$Unit arms() #337
    │   ├── decls[259] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #338
    │   └── decls[260] > verb:
    │       └── signature: @primitives$Unit settledFirst() #339
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #340
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #341
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #342
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #343
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #344
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #345
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #346
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #347
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #348
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #349
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #350
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #351
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #352
        ├── decls[13] > type:
        │   ├── name: Shape #353
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #354
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #355
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #356
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #357
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #358
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #359
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #360
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #361
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #362
        ├── decls[23] > verb:
        │   └── signature: implicit @primitives$String(shapes$Vec2) #363
        └── decls[24] > verb:
            └── signature: @primitives$F64 heft(shapes$Vec2) #366
