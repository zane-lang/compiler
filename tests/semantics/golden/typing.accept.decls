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
    │   ├── decls[105] > type:
    │   │   ├── name: Out #131
    │   │   ├── kind: reference
    │   │   └── struct[0]: console : &@capabilities$Console
    │   ├── decls[106] > verb:
    │   │   └── signature: Out(&@capabilities$Console) #132
    │   ├── decls[107] > verb:
    │   │   └── signature: @primitives$Unit say(this app$Out, @primitives$String) mut #133
    │   ├── decls[108] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #134
    │   ├── decls[109] > type:
    │   │   ├── name: Pair #135
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[110] > verb:
    │   │   └── signature: Pair(T, T) #136
    │   ├── decls[111] > verb:
    │   │   └── signature: T leftHalf(app$Pair[T]) #137
    │   ├── decls[112] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #138
    │   ├── decls[113] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #139
    │   ├── decls[114] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #140
    │   ├── decls[115] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #141
    │   ├── decls[116] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #142
    │   ├── decls[117] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #143
    │   ├── decls[118] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #144
    │   ├── decls[119] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #145
    │   ├── decls[120] > type:
    │   │   ├── name: Crew #146
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[121] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #147
    │   ├── decls[122] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #148
    │   ├── decls[123] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #149
    │   ├── decls[124] > type:
    │   │   ├── name: Holder #150
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[125] > verb:
    │   │   └── signature: Holder(T) #151
    │   ├── decls[126] > verb:
    │   │   └── signature: ^T relayed(^T) #152
    │   ├── decls[127] > verb:
    │   │   └── signature: ^T zeroed(T) #153
    │   ├── decls[128] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #154
    │   ├── decls[129] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #155
    │   ├── decls[130] > verb:
    │   │   └── signature: T twice(T) #158
    │   ├── decls[131] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #159
    │   ├── decls[132] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #160
    │   ├── decls[133] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #161
    │   ├── decls[134] > type:
    │   │   ├── name: Grain #164
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[135] > verb:
    │   │   └── signature: Grain(@concepts$Int) #165
    │   ├── decls[136] > verb:
    │   │   └── signature: Pair.zeros(T Zeroable) #166
    │   ├── decls[137] > type:
    │   │   ├── name: Duo #167
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[138] > type:
    │   │   ├── name: Rack #168
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[139] > type:
    │   │   ├── name: Tally #169
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[140] > verb:
    │   │   └── signature: Rack(T Type) #170
    │   ├── decls[141] > verb:
    │   │   └── signature: Tally(T Either, n @concepts$Int) #171
    │   ├── decls[142] > verb:
    │   │   └── signature: Tally(&T #Type, n @concepts$Int) #172
    │   ├── decls[143] > type:
    │   │   ├── name: Grid #173
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[144] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #174
    │   ├── decls[145] > verb:
    │   │   └── signature: @primitives$Unit racks() #175
    │   ├── decls[146] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #176
    │   ├── decls[147] > verb:
    │   │   └── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #177
    │   ├── decls[148] > verb:
    │   │   └── signature: T zeroOf(T Zeroable) #178
    │   ├── decls[149] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Either) #179
    │   ├── decls[150] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #180
    │   ├── decls[151] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #181
    │   ├── decls[152] > verb:
    │   │   └── signature: T unusedZero(T Zeroable) #182
    │   ├── decls[153] > verb:
    │   │   └── signature: @primitives$Unit takers() #183
    │   ├── decls[154] > type:
    │   │   ├── name: Steps #184
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[155] > verb:
    │   │   └── signature: Steps() #185
    │   ├── decls[156] > verb:
    │   │   └── signature: @primitives$Unit drives() #186
    │   ├── decls[157] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #187
    │   ├── decls[158] > verb:
    │   │   └── signature: @primitives$I64 spun() #188
    │   ├── decls[159] > type:
    │   │   ├── name: Saddlebag #189
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: items : @primitives$List[T]
    │   ├── decls[160] > subscript:
    │   │   └── signature: (this app$Saddlebag[T])[@primitives$I64] #190
    │   ├── decls[161] > verb:
    │   │   └── signature: @primitives$Unit tuckIn(this app$Saddlebag[T], T) mut #191
    │   ├── decls[162] > verb:
    │   │   └── signature: T saddled(this app$Saddlebag[T]) #192
    │   ├── decls[163] > verb:
    │   │   └── signature: @primitives$Unit retuck(this app$Saddlebag[T]) mut #193
    │   ├── decls[164] > type:
    │   │   ├── name: Mark #194
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[165] > verb:
    │   │   └── signature: Mark(@primitives$I64) #195
    │   ├── decls[166] > verb:
    │   │   └── signature: @primitives$I64 markOf(T) #196
    │   ├── decls[167] > verb:
    │   │   └── signature: @primitives$I64 keptOf(&T) #197
    │   ├── decls[168] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(T Either) #198
    │   ├── decls[169] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(^T #Type) #199
    │   ├── decls[170] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(&T #Type) #200
    │   ├── decls[171] > verb:
    │   │   └── signature: @primitives$I64 sided(T, U) #201
    │   ├── decls[172] > verb:
    │   │   └── signature: @primitives$I64 sided(U, T) #202
    │   ├── decls[173] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #203
    │   ├── decls[174] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #204
    │   ├── decls[175] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #205
    │   ├── decls[176] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #206
    │   ├── decls[177] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #207
    │   ├── decls[178] > verb:
    │   │   └── signature: @primitives$Unit modes() #208
    │   ├── decls[179] > type:
    │   │   ├── name: Arrow #209
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[180] > verb:
    │   │   └── signature: Arrow(@primitives$I64) #210
    │   ├── decls[181] > type:
    │   │   ├── name: Armory #211
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[182] > verb:
    │   │   └── signature: Armory(^T #Type) #212
    │   ├── decls[183] > verb:
    │   │   └── signature: Armory(&T #Type) #213
    │   ├── decls[184] > alias:
    │   │   ├── name: Stocked #214
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[185] > alias:
    │   │   ├── name: Lent #215
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[186] > type:
    │   │   ├── name: Vault #216
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[187] > type:
    │   │   ├── name: Quiver #217
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[188] > verb:
    │   │   └── signature: Quiver() #218
    │   ├── decls[189] > type:
    │   │   ├── name: Sheath #219
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[190] > type:
    │   │   ├── name: Pin #220
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[191] > alias:
    │   │   ├── name: Lending #221
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[192] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #222
    │   ├── decls[193] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #223
    │   ├── decls[194] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #224
    │   ├── decls[195] > verb:
    │   │   └── signature: @primitives$Unit ownerLists() #225
    │   ├── decls[196] > type:
    │   │   ├── name: Bow #228
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[197] > verb:
    │   │   └── signature: Bow() #229
    │   ├── decls[198] > verb:
    │   │   └── signature: @primitives$Unit fire(this app$Bow) mut #230
    │   ├── decls[199] > verb:
    │   │   └── signature: @primitives$Unit volley(this T) mut #231
    │   ├── decls[200] > type:
    │   │   ├── name: Gunrack #232
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[201] > alias:
    │   │   ├── name: Arrayed #233
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[202] > alias:
    │   │   ├── name: Pointed #234
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[203] > type:
    │   │   ├── name: Scoreboard #238
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[204] > verb:
    │   │   └── signature: Scoreboard() #239
    │   ├── decls[205] > verb:
    │   │   └── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #240
    │   ├── decls[206] > verb:
    │   │   └── signature: T merged(T) #241
    │   ├── decls[207] > verb:
    │   │   └── signature: @primitives$Unit salvo(this T) mut #243
    │   ├── decls[208] > type:
    │   │   ├── name: Medal #246
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[209] > verb:
    │   │   └── signature: Medal(T) #247
    │   ├── decls[210] > verb:
    │   │   └── signature: @primitives$Unit shine(this app$Medal[T]) #248
    │   ├── decls[211] > verb:
    │   │   └── signature: @primitives$Unit buffed(T) #249
    │   ├── decls[212] > type:
    │   │   ├── name: Stag #254
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[213] > verb:
    │   │   └── signature: Stag() #255
    │   ├── decls[214] > verb:
    │   │   └── signature: @primitives$Unit spotted(this app$Stag) #256
    │   ├── decls[215] > type:
    │   │   ├── name: Longbow #257
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[216] > verb:
    │   │   └── signature: Longbow() #258
    │   ├── decls[217] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Longbow, U) #259
    │   ├── decls[218] > verb:
    │   │   └── signature: @primitives$Unit volleyAt(this T, U) #260
    │   ├── decls[219] > type:
    │   │   ├── name: Javelin #262
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[220] > verb:
    │   │   └── signature: Javelin() #263
    │   ├── decls[221] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Javelin, U) #264
    │   ├── decls[222] > type:
    │   │   ├── name: Ruler #267
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[223] > verb:
    │   │   └── signature: Ruler() #268
    │   ├── decls[224] > verb:
    │   │   └── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #269
    │   ├── decls[225] > verb:
    │   │   └── signature: @primitives$Unit measured(T) #270
    │   ├── decls[226] > type:
    │   │   ├── name: Counted #273
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[227] > verb:
    │   │   └── signature: Counted(@concepts$Int) #274
    │   ├── decls[228] > verb:
    │   │   └── signature: T fromZero(T FromLiteral) #275
    │   ├── decls[229] > type:
    │   │   ├── name: Inn #278
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[230] > verb:
    │   │   └── signature: Inn() #279
    │   ├── decls[231] > verb:
    │   │   └── signature: @primitives$Unit host(this app$Inn, U Type) #280
    │   ├── decls[232] > verb:
    │   │   └── signature: @primitives$Unit lodged(T) #281
    │   ├── decls[233] > verb:
    │   │   └── signature: Inn.cap() #284
    │   ├── decls[234] > verb:
    │   │   └── signature: @primitives$I64 capOf(T Capped) #285
    │   ├── decls[235] > type:
    │   │   ├── name: Saber #294
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[236] > verb:
    │   │   └── signature: Saber() #295
    │   ├── decls[237] > verb:
    │   │   └── signature: @primitives$Unit cut(this app$Saber, U) #296
    │   ├── decls[238] > verb:
    │   │   └── signature: @primitives$Unit slashed(T) #297
    │   ├── decls[239] > verb:
    │   │   └── signature: @primitives$Unit buffedUp(T) #305
    │   ├── decls[240] > verb:
    │   │   └── signature: @primitives$Unit glazed(T) #306
    │   ├── decls[241] > verb:
    │   │   └── signature: @primitives$Unit varnished(T) #309
    │   ├── decls[242] > type:
    │   │   ├── name: Brooch #310
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[243] > verb:
    │   │   └── signature: Brooch() #311
    │   ├── decls[244] > verb:
    │   │   └── signature: @primitives$Unit burnish(this app$Brooch) #312
    │   ├── decls[245] > verb:
    │   │   └── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #313
    │   ├── decls[246] > verb:
    │   │   └── signature: @primitives$Unit combed(T) #318
    │   ├── decls[247] > verb:
    │   │   └── signature: @primitives$Unit grained(T) #319
    │   ├── decls[248] > verb:
    │   │   └── signature: @primitives$I64 tracking(T) #325
    │   ├── decls[249] > verb:
    │   │   └── signature: @primitives$I64 volleying(T) #326
    │   ├── decls[250] > type:
    │   │   ├── name: Plank #327
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[251] > verb:
    │   │   └── signature: Plank() #328
    │   ├── decls[252] > verb:
    │   │   └── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #329
    │   ├── decls[253] > verb:
    │   │   └── signature: Inn.vacancy() #330
    │   ├── decls[254] > type:
    │   │   ├── name: Larder #335
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[255] > verb:
    │   │   └── signature: Larder() #336
    │   ├── decls[256] > verb:
    │   │   └── signature: @primitives$Unit restockFrom(this app$Larder, U Shelving, U.Item) #337
    │   ├── decls[257] > verb:
    │   │   └── signature: @primitives$Unit stockedUp(T) #338
    │   ├── decls[258] > verb:
    │   │   └── signature: @primitives$Unit armed() #339
    │   ├── decls[259] > verb:
    │   │   └── signature: @primitives$F64 weighed(T) #340
    │   ├── decls[260] > type:
    │   │   ├── name: Level #341
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[261] > verb:
    │   │   └── signature: Level(@primitives$I64) #342
    │   ├── decls[262] > type:
    │   │   ├── name: Knob #343
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[263] > verb:
    │   │   └── signature: Knob(app$Level) #344
    │   ├── decls[264] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #345
    │   ├── decls[265] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #346
    │   ├── decls[266] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #347
    │   ├── decls[267] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #348
    │   ├── decls[268] > verb:
    │   │   └── signature: @primitives$Unit looped() #349
    │   ├── decls[269] > type:
    │   │   ├── name: Grip #350
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[270] > verb:
    │   │   └── signature: Grip(&app$Knob) #351
    │   ├── decls[271] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #352
    │   ├── decls[272] > verb:
    │   │   └── signature: @primitives$Unit gripped() #353
    │   ├── decls[273] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #354
    │   ├── decls[274] > verb:
    │   │   └── signature: @primitives$Unit felt() #355
    │   ├── decls[275] > type:
    │   │   ├── name: Dock #356
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[276] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #357
    │   ├── decls[277] > verb:
    │   │   └── signature: @primitives$Unit bound() #358
    │   ├── decls[278] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #359
    │   ├── decls[279] > verb:
    │   │   └── signature: @primitives$Unit shared() #360
    │   ├── decls[280] > verb:
    │   │   └── signature: @primitives$Unit arms() #361
    │   ├── decls[281] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #362
    │   └── decls[282] > verb:
    │       └── signature: @primitives$Unit settledFirst() #363
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #364
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #365
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #366
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #367
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #368
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #369
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #370
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #371
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #372
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #373
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #374
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #375
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #376
        ├── decls[13] > type:
        │   ├── name: Shape #377
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #378
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #379
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #380
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #381
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #382
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #383
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #384
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #385
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #386
        ├── decls[23] > verb:
        │   └── signature: implicit @primitives$String(shapes$Vec2) #387
        └── decls[24] > verb:
            └── signature: @primitives$F64 heft(shapes$Vec2) #390
