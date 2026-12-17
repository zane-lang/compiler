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
    │   ├── decls[77] > type:
    │   │   ├── name: Score #101
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: held : @primitives$Bool
    │   │   └── struct[1]: tag : T
    │   ├── decls[78] > verb:
    │   │   └── signature: Score(@primitives$Bool, T) #102
    │   ├── decls[79] > verb:
    │   │   └── signature: implicit @primitives$Bool(app$Score[T]) #103
    │   ├── decls[80] > type:
    │   │   ├── name: Tab #104
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[81] > verb:
    │   │   └── signature: Tab(@primitives$I64) #105
    │   ├── decls[82] > verb:
    │   │   └── signature: app$Score[@primitives$I64] ==(app$Tab, app$Tab) #106
    │   ├── decls[83] > type:
    │   │   ├── name: Bag #107
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: item : T
    │   ├── decls[84] > verb:
    │   │   └── signature: Bag(T) #108
    │   ├── decls[85] > verb:
    │   │   └── signature: T ==(app$Bag[T], app$Bag[T]) #109
    │   ├── decls[86] > type:
    │   │   ├── name: Till #112
    │   │   ├── kind: value
    │   │   └── struct[0]: coin : app$Coin
    │   ├── decls[87] > verb:
    │   │   └── signature: Till(app$Coin) #113
    │   ├── decls[88] > alias:
    │   │   ├── name: Till.Item #114
    │   │   └── target: app$Coin
    │   ├── decls[89] > verb:
    │   │   └── signature: @primitives$Bool differ(T, T.Item, T.Item) #115
    │   ├── decls[90] > type:
    │   │   ├── name: Pocket #116
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: slots : @primitives$Array[@primitives$I64, 2]
    │   │   └── struct[1]: probe : T
    │   ├── decls[91] > verb:
    │   │   └── signature: Pocket(T) #117
    │   ├── decls[92] > verb:
    │   │   └── signature: @primitives$I64 pick(@primitives$Bool) #118
    │   ├── decls[93] > subscript:
    │   │   └── signature: (this app$Pocket[T])[T, T] #119
    │   ├── decls[94] > verb:
    │   │   └── signature: @primitives$Unit scored() #120
    │   ├── decls[95] > alias:
    │   │   ├── name: Int #121
    │   │   └── target: @primitives$I64
    │   ├── decls[96] > alias:
    │   │   ├── name: Float #122
    │   │   └── target: @primitives$F64
    │   ├── decls[97] > alias:
    │   │   ├── name: Bool #123
    │   │   └── target: @primitives$Bool
    │   ├── decls[98] > alias:
    │   │   ├── name: Unit #124
    │   │   └── target: @primitives$Unit
    │   ├── decls[99] > alias:
    │   │   ├── name: String #125
    │   │   └── target: @primitives$String
    │   ├── decls[100] > alias:
    │   │   ├── name: Array #126
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[101] > verb:
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #127
    │   ├── decls[102] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #128
    │   ├── decls[103] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #129
    │   ├── decls[104] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #130
    │   ├── decls[105] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #131
    │   ├── decls[106] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #132
    │   ├── decls[107] > type:
    │   │   ├── name: Pair #133
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[108] > verb:
    │   │   └── signature: Pair(T, T) #134
    │   ├── decls[109] > verb:
    │   │   └── signature: T leftHalf(app$Pair[T]) #135
    │   ├── decls[110] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #136
    │   ├── decls[111] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #137
    │   ├── decls[112] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #138
    │   ├── decls[113] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #139
    │   ├── decls[114] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #140
    │   ├── decls[115] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #141
    │   ├── decls[116] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #142
    │   ├── decls[117] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #143
    │   ├── decls[118] > type:
    │   │   ├── name: Crew #144
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[119] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #145
    │   ├── decls[120] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #146
    │   ├── decls[121] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #147
    │   ├── decls[122] > type:
    │   │   ├── name: Holder #148
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[123] > verb:
    │   │   └── signature: Holder(T) #149
    │   ├── decls[124] > verb:
    │   │   └── signature: ^T relayed(^T) #150
    │   ├── decls[125] > verb:
    │   │   └── signature: ^T zeroed(T) #151
    │   ├── decls[126] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #152
    │   ├── decls[127] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #153
    │   ├── decls[128] > verb:
    │   │   └── signature: T twice(T) #156
    │   ├── decls[129] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #157
    │   ├── decls[130] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #158
    │   ├── decls[131] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #159
    │   ├── decls[132] > type:
    │   │   ├── name: Grain #162
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[133] > verb:
    │   │   └── signature: Grain(@concepts$Int) #163
    │   ├── decls[134] > verb:
    │   │   └── signature: Pair.zeros(T Zeroable) #164
    │   ├── decls[135] > type:
    │   │   ├── name: Duo #165
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[136] > type:
    │   │   ├── name: Rack #166
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[137] > type:
    │   │   ├── name: Tally #167
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[138] > verb:
    │   │   └── signature: Rack(T Type) #168
    │   ├── decls[139] > verb:
    │   │   └── signature: Tally(T Either, n @concepts$Int) #169
    │   ├── decls[140] > verb:
    │   │   └── signature: Tally(&T #Type, n @concepts$Int) #170
    │   ├── decls[141] > type:
    │   │   ├── name: Grid #171
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[142] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #172
    │   ├── decls[143] > verb:
    │   │   └── signature: @primitives$Unit racks() #173
    │   ├── decls[144] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #174
    │   ├── decls[145] > verb:
    │   │   └── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #175
    │   ├── decls[146] > verb:
    │   │   └── signature: T zeroOf(T Zeroable) #176
    │   ├── decls[147] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Either) #177
    │   ├── decls[148] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #178
    │   ├── decls[149] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #179
    │   ├── decls[150] > verb:
    │   │   └── signature: T unusedZero(T Zeroable) #180
    │   ├── decls[151] > verb:
    │   │   └── signature: @primitives$Unit takers() #181
    │   ├── decls[152] > type:
    │   │   ├── name: Steps #182
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[153] > verb:
    │   │   └── signature: Steps() #183
    │   ├── decls[154] > verb:
    │   │   └── signature: @primitives$Unit drives() #184
    │   ├── decls[155] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #185
    │   ├── decls[156] > verb:
    │   │   └── signature: @primitives$I64 spun() #186
    │   ├── decls[157] > type:
    │   │   ├── name: Saddlebag #187
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: items : @primitives$List[T]
    │   ├── decls[158] > subscript:
    │   │   └── signature: (this app$Saddlebag[T])[@primitives$I64] #188
    │   ├── decls[159] > verb:
    │   │   └── signature: @primitives$Unit tuckIn(this app$Saddlebag[T], T) mut #189
    │   ├── decls[160] > verb:
    │   │   └── signature: T saddled(this app$Saddlebag[T]) #190
    │   ├── decls[161] > verb:
    │   │   └── signature: @primitives$Unit retuck(this app$Saddlebag[T]) mut #191
    │   ├── decls[162] > type:
    │   │   ├── name: Mark #192
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[163] > verb:
    │   │   └── signature: Mark(@primitives$I64) #193
    │   ├── decls[164] > verb:
    │   │   └── signature: @primitives$I64 markOf(T) #194
    │   ├── decls[165] > verb:
    │   │   └── signature: @primitives$I64 keptOf(&T) #195
    │   ├── decls[166] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(T Either) #196
    │   ├── decls[167] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(^T #Type) #197
    │   ├── decls[168] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(&T #Type) #198
    │   ├── decls[169] > verb:
    │   │   └── signature: @primitives$I64 sided(T, U) #199
    │   ├── decls[170] > verb:
    │   │   └── signature: @primitives$I64 sided(U, T) #200
    │   ├── decls[171] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #201
    │   ├── decls[172] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #202
    │   ├── decls[173] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #203
    │   ├── decls[174] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #204
    │   ├── decls[175] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #205
    │   ├── decls[176] > verb:
    │   │   └── signature: @primitives$Unit modes() #206
    │   ├── decls[177] > type:
    │   │   ├── name: Arrow #207
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[178] > verb:
    │   │   └── signature: Arrow(@primitives$I64) #208
    │   ├── decls[179] > type:
    │   │   ├── name: Armory #209
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[180] > verb:
    │   │   └── signature: Armory(^T #Type) #210
    │   ├── decls[181] > verb:
    │   │   └── signature: Armory(&T #Type) #211
    │   ├── decls[182] > alias:
    │   │   ├── name: Stocked #212
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[183] > alias:
    │   │   ├── name: Lent #213
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[184] > type:
    │   │   ├── name: Vault #214
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[185] > type:
    │   │   ├── name: Quiver #215
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[186] > verb:
    │   │   └── signature: Quiver() #216
    │   ├── decls[187] > type:
    │   │   ├── name: Sheath #217
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[188] > type:
    │   │   ├── name: Pin #218
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[189] > alias:
    │   │   ├── name: Lending #219
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[190] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #220
    │   ├── decls[191] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #221
    │   ├── decls[192] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #222
    │   ├── decls[193] > verb:
    │   │   └── signature: @primitives$Unit ownerLists() #223
    │   ├── decls[194] > type:
    │   │   ├── name: Bow #226
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[195] > verb:
    │   │   └── signature: Bow() #227
    │   ├── decls[196] > verb:
    │   │   └── signature: @primitives$Unit fire(this app$Bow) mut #228
    │   ├── decls[197] > verb:
    │   │   └── signature: @primitives$Unit volley(this T) mut #229
    │   ├── decls[198] > type:
    │   │   ├── name: Gunrack #230
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[199] > alias:
    │   │   ├── name: Arrayed #231
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[200] > alias:
    │   │   ├── name: Pointed #232
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[201] > type:
    │   │   ├── name: Scoreboard #236
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[202] > verb:
    │   │   └── signature: Scoreboard() #237
    │   ├── decls[203] > verb:
    │   │   └── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #238
    │   ├── decls[204] > verb:
    │   │   └── signature: T merged(T) #239
    │   ├── decls[205] > verb:
    │   │   └── signature: @primitives$Unit salvo(this T) mut #241
    │   ├── decls[206] > type:
    │   │   ├── name: Medal #244
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[207] > verb:
    │   │   └── signature: Medal(T) #245
    │   ├── decls[208] > verb:
    │   │   └── signature: @primitives$Unit shine(this app$Medal[T]) #246
    │   ├── decls[209] > verb:
    │   │   └── signature: @primitives$Unit buffed(T) #247
    │   ├── decls[210] > type:
    │   │   ├── name: Stag #252
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[211] > verb:
    │   │   └── signature: Stag() #253
    │   ├── decls[212] > verb:
    │   │   └── signature: @primitives$Unit spotted(this app$Stag) #254
    │   ├── decls[213] > type:
    │   │   ├── name: Longbow #255
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[214] > verb:
    │   │   └── signature: Longbow() #256
    │   ├── decls[215] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Longbow, U) #257
    │   ├── decls[216] > verb:
    │   │   └── signature: @primitives$Unit volleyAt(this T, U) #258
    │   ├── decls[217] > type:
    │   │   ├── name: Javelin #260
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[218] > verb:
    │   │   └── signature: Javelin() #261
    │   ├── decls[219] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Javelin, U) #262
    │   ├── decls[220] > type:
    │   │   ├── name: Ruler #265
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[221] > verb:
    │   │   └── signature: Ruler() #266
    │   ├── decls[222] > verb:
    │   │   └── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #267
    │   ├── decls[223] > verb:
    │   │   └── signature: @primitives$Unit measured(T) #268
    │   ├── decls[224] > type:
    │   │   ├── name: Counted #271
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[225] > verb:
    │   │   └── signature: Counted(@concepts$Int) #272
    │   ├── decls[226] > verb:
    │   │   └── signature: T fromZero(T FromLiteral) #273
    │   ├── decls[227] > type:
    │   │   ├── name: Inn #276
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[228] > verb:
    │   │   └── signature: Inn() #277
    │   ├── decls[229] > verb:
    │   │   └── signature: @primitives$Unit host(this app$Inn, U Type) #278
    │   ├── decls[230] > verb:
    │   │   └── signature: @primitives$Unit lodged(T) #279
    │   ├── decls[231] > verb:
    │   │   └── signature: Inn.cap() #282
    │   ├── decls[232] > verb:
    │   │   └── signature: @primitives$I64 capOf(T Capped) #283
    │   ├── decls[233] > type:
    │   │   ├── name: Saber #292
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[234] > verb:
    │   │   └── signature: Saber() #293
    │   ├── decls[235] > verb:
    │   │   └── signature: @primitives$Unit cut(this app$Saber, U) #294
    │   ├── decls[236] > verb:
    │   │   └── signature: @primitives$Unit slashed(T) #295
    │   ├── decls[237] > verb:
    │   │   └── signature: @primitives$Unit buffedUp(T) #303
    │   ├── decls[238] > verb:
    │   │   └── signature: @primitives$Unit glazed(T) #304
    │   ├── decls[239] > verb:
    │   │   └── signature: @primitives$Unit varnished(T) #307
    │   ├── decls[240] > type:
    │   │   ├── name: Brooch #308
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[241] > verb:
    │   │   └── signature: Brooch() #309
    │   ├── decls[242] > verb:
    │   │   └── signature: @primitives$Unit burnish(this app$Brooch) #310
    │   ├── decls[243] > verb:
    │   │   └── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #311
    │   ├── decls[244] > verb:
    │   │   └── signature: @primitives$Unit combed(T) #316
    │   ├── decls[245] > verb:
    │   │   └── signature: @primitives$Unit grained(T) #317
    │   ├── decls[246] > verb:
    │   │   └── signature: @primitives$I64 tracking(T) #323
    │   ├── decls[247] > verb:
    │   │   └── signature: @primitives$I64 volleying(T) #324
    │   ├── decls[248] > type:
    │   │   ├── name: Plank #325
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[249] > verb:
    │   │   └── signature: Plank() #326
    │   ├── decls[250] > verb:
    │   │   └── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #327
    │   ├── decls[251] > verb:
    │   │   └── signature: Inn.vacancy() #328
    │   ├── decls[252] > type:
    │   │   ├── name: Larder #333
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[253] > verb:
    │   │   └── signature: Larder() #334
    │   ├── decls[254] > verb:
    │   │   └── signature: @primitives$Unit restockFrom(this app$Larder, U Shelving, U.Item) #335
    │   ├── decls[255] > verb:
    │   │   └── signature: @primitives$Unit stockedUp(T) #336
    │   ├── decls[256] > verb:
    │   │   └── signature: @primitives$Unit armed() #337
    │   ├── decls[257] > verb:
    │   │   └── signature: @primitives$F64 weighed(T) #338
    │   ├── decls[258] > type:
    │   │   ├── name: Level #339
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[259] > verb:
    │   │   └── signature: Level(@primitives$I64) #340
    │   ├── decls[260] > type:
    │   │   ├── name: Knob #341
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[261] > verb:
    │   │   └── signature: Knob(app$Level) #342
    │   ├── decls[262] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #343
    │   ├── decls[263] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #344
    │   ├── decls[264] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #345
    │   ├── decls[265] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #346
    │   ├── decls[266] > verb:
    │   │   └── signature: @primitives$Unit looped() #347
    │   ├── decls[267] > type:
    │   │   ├── name: Grip #348
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[268] > verb:
    │   │   └── signature: Grip(&app$Knob) #349
    │   ├── decls[269] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #350
    │   ├── decls[270] > verb:
    │   │   └── signature: @primitives$Unit gripped() #351
    │   ├── decls[271] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #352
    │   ├── decls[272] > verb:
    │   │   └── signature: @primitives$Unit felt() #353
    │   ├── decls[273] > type:
    │   │   ├── name: Dock #354
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[274] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #355
    │   ├── decls[275] > verb:
    │   │   └── signature: @primitives$Unit bound() #356
    │   ├── decls[276] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #357
    │   ├── decls[277] > verb:
    │   │   └── signature: @primitives$Unit shared() #358
    │   ├── decls[278] > verb:
    │   │   └── signature: @primitives$Unit arms() #359
    │   ├── decls[279] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #360
    │   └── decls[280] > verb:
    │       └── signature: @primitives$Unit settledFirst() #361
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #362
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #363
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #364
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #365
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #366
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #367
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #368
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #369
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #370
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #371
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #372
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #373
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #374
        ├── decls[13] > type:
        │   ├── name: Shape #375
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #376
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #377
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #378
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #379
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #380
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #381
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #382
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #383
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #384
        ├── decls[23] > verb:
        │   └── signature: implicit @primitives$String(shapes$Vec2) #385
        └── decls[24] > verb:
            └── signature: @primitives$F64 heft(shapes$Vec2) #388
