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
    │   │   └── signature: @primitives$I64 spanned(T) #99
    │   ├── decls[76] > verb:
    │   │   └── signature: @primitives$I64 spannedAgain(T) #100
    │   ├── decls[77] > verb:
    │   │   └── signature: @primitives$I64 spannedBack(T) #101
    │   ├── decls[78] > verb:
    │   │   └── signature: @primitives$Bool equated(T, T) #102
    │   ├── decls[79] > verb:
    │   │   └── signature: @primitives$Bool equatedAgain(T, T) #103
    │   ├── decls[80] > verb:
    │   │   └── signature: @primitives$I64 keyed(@concepts$Map[K, V]) #104
    │   ├── decls[81] > verb:
    │   │   └── signature: @primitives$I64 refKeyed(@concepts$Map[K, &V]) #105
    │   ├── decls[82] > verb:
    │   │   └── signature: @primitives$Bool alike(T, T) #106
    │   ├── decls[83] > verb:
    │   │   └── signature: @primitives$Unit compared() #107
    │   ├── decls[84] > type:
    │   │   ├── name: Score #108
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: held : @primitives$Bool
    │   │   └── struct[1]: tag : T
    │   ├── decls[85] > verb:
    │   │   └── signature: Score(@primitives$Bool, T) #109
    │   ├── decls[86] > verb:
    │   │   └── signature: implicit @primitives$Bool(app$Score[T]) #110
    │   ├── decls[87] > type:
    │   │   ├── name: Tab #111
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[88] > verb:
    │   │   └── signature: Tab(@primitives$I64) #112
    │   ├── decls[89] > verb:
    │   │   └── signature: app$Score[@primitives$I64] ==(app$Tab, app$Tab) #113
    │   ├── decls[90] > type:
    │   │   ├── name: Bag #114
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: item : T
    │   ├── decls[91] > verb:
    │   │   └── signature: Bag(T) #115
    │   ├── decls[92] > verb:
    │   │   └── signature: T ==(app$Bag[T], app$Bag[T]) #116
    │   ├── decls[93] > type:
    │   │   ├── name: Till #119
    │   │   ├── kind: value
    │   │   └── struct[0]: coin : app$Coin
    │   ├── decls[94] > verb:
    │   │   └── signature: Till(app$Coin) #120
    │   ├── decls[95] > alias:
    │   │   ├── name: Till.Item #121
    │   │   └── target: app$Coin
    │   ├── decls[96] > verb:
    │   │   └── signature: @primitives$Bool differ(T, T.Item, T.Item) #122
    │   ├── decls[97] > type:
    │   │   ├── name: Pocket #123
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: slots : @primitives$Array[@primitives$I64, 2]
    │   │   └── struct[1]: probe : T
    │   ├── decls[98] > verb:
    │   │   └── signature: Pocket(T) #124
    │   ├── decls[99] > verb:
    │   │   └── signature: @primitives$I64 pick(@primitives$Bool) #125
    │   ├── decls[100] > subscript:
    │   │   └── signature: (this app$Pocket[T])[T, T] #126
    │   ├── decls[101] > verb:
    │   │   └── signature: @primitives$Unit scored() #127
    │   ├── decls[102] > type:
    │   │   ├── name: Vector #128
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: size : @primitives$I64
    │   ├── decls[103] > verb:
    │   │   └── signature: Vector(T Type) #129
    │   ├── decls[104] > verb:
    │   │   └── signature: @primitives$Unit vectors() #130
    │   ├── decls[105] > alias:
    │   │   ├── name: Int #131
    │   │   └── target: @primitives$I64
    │   ├── decls[106] > alias:
    │   │   ├── name: Float #132
    │   │   └── target: @primitives$F64
    │   ├── decls[107] > alias:
    │   │   ├── name: Bool #133
    │   │   └── target: @primitives$Bool
    │   ├── decls[108] > alias:
    │   │   ├── name: Unit #134
    │   │   └── target: @primitives$Unit
    │   ├── decls[109] > alias:
    │   │   ├── name: String #135
    │   │   └── target: @primitives$String
    │   ├── decls[110] > alias:
    │   │   ├── name: Array #136
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array[T, n]
    │   ├── decls[111] > verb:
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block[@primitives$Unit]) #139
    │   ├── decls[112] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block[@primitives$Unit]) mut #140
    │   ├── decls[113] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block[@primitives$Unit]) #141
    │   ├── decls[114] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block[@primitives$Unit]) mut #142
    │   ├── decls[115] > type:
    │   │   ├── name: Out #143
    │   │   ├── kind: reference
    │   │   └── struct[0]: console : &@capabilities$Console
    │   ├── decls[116] > verb:
    │   │   └── signature: Out(&@capabilities$Console) #144
    │   ├── decls[117] > verb:
    │   │   └── signature: @primitives$Unit say(this app$Out, @primitives$String) mut #145
    │   ├── decls[118] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #146
    │   ├── decls[119] > type:
    │   │   ├── name: Pair #147
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[120] > verb:
    │   │   └── signature: Pair(T, T) #148
    │   ├── decls[121] > verb:
    │   │   └── signature: T leftHalf(app$Pair[T]) #149
    │   ├── decls[122] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array[T, n]) #150
    │   ├── decls[123] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array[@primitives$I64, n], n @concepts$Int) #151
    │   ├── decls[124] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #152
    │   ├── decls[125] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array[@primitives$I64, 3], count @concepts$Int) #153
    │   ├── decls[126] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array[@primitives$I64, 3], n @concepts$Int) #154
    │   ├── decls[127] > verb:
    │   │   └── signature: app$Pair[@primitives$I64] pairOf(@concepts$Int, @concepts$Int) #155
    │   ├── decls[128] > verb:
    │   │   └── signature: app$Pair[@primitives$F64] pairOf(@concepts$Float, @concepts$Float) #156
    │   ├── decls[129] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #157
    │   ├── decls[130] > type:
    │   │   ├── name: Crew #158
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[131] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #159
    │   ├── decls[132] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #160
    │   ├── decls[133] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #161
    │   ├── decls[134] > type:
    │   │   ├── name: Holder #162
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[135] > verb:
    │   │   └── signature: Holder(T) #163
    │   ├── decls[136] > verb:
    │   │   └── signature: ^T relayed(^T) #164
    │   ├── decls[137] > verb:
    │   │   └── signature: ^T zeroed(T) #165
    │   ├── decls[138] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #166
    │   ├── decls[139] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #167
    │   ├── decls[140] > verb:
    │   │   └── signature: T twice(T) #170
    │   ├── decls[141] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #171
    │   ├── decls[142] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #172
    │   ├── decls[143] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #173
    │   ├── decls[144] > type:
    │   │   ├── name: Grain #178
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[145] > verb:
    │   │   └── signature: Grain(@concepts$Int) #179
    │   ├── decls[146] > verb:
    │   │   └── signature: Pair.zeros(T Zeroable) #180
    │   ├── decls[147] > type:
    │   │   ├── name: Duo #181
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[148] > type:
    │   │   ├── name: Rack #182
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef[^app$Duo[T]]
    │   ├── decls[149] > type:
    │   │   ├── name: Tally #183
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[150] > verb:
    │   │   └── signature: Rack(T Type) #184
    │   ├── decls[151] > verb:
    │   │   └── signature: Tally(T Either, n @concepts$Int) #185
    │   ├── decls[152] > verb:
    │   │   └── signature: Tally(&T #Type, n @concepts$Int) #186
    │   ├── decls[153] > type:
    │   │   ├── name: Grid #187
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally[@primitives$Array[T, n], n]
    │   ├── decls[154] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #188
    │   ├── decls[155] > verb:
    │   │   └── signature: @primitives$Unit racks() #189
    │   ├── decls[156] > verb:
    │   │   └── signature: ^@primitives$ListRef[T] emptyOf(T Type) #190
    │   ├── decls[157] > verb:
    │   │   └── signature: ^@primitives$ListRef[^T] emptyOf(^T #Type) #191
    │   ├── decls[158] > verb:
    │   │   └── signature: T zeroOf(T Zeroable) #192
    │   ├── decls[159] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Either) #193
    │   ├── decls[160] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, &T #Type) #194
    │   ├── decls[161] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Either) mut #195
    │   ├── decls[162] > verb:
    │   │   └── signature: T unusedZero(T Zeroable) #196
    │   ├── decls[163] > verb:
    │   │   └── signature: @primitives$Unit takers() #197
    │   ├── decls[164] > type:
    │   │   ├── name: Steps #198
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[165] > verb:
    │   │   └── signature: Steps() #199
    │   ├── decls[166] > verb:
    │   │   └── signature: @primitives$Unit drives() #200
    │   ├── decls[167] > verb:
    │   │   └── signature: @primitives$I64 spin(T Type, @primitives$I64) #201
    │   ├── decls[168] > verb:
    │   │   └── signature: @primitives$I64 spun() #202
    │   ├── decls[169] > type:
    │   │   ├── name: Saddlebag #203
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: items : @primitives$List[T]
    │   ├── decls[170] > subscript:
    │   │   └── signature: (this app$Saddlebag[T])[@primitives$I64] #204
    │   ├── decls[171] > verb:
    │   │   └── signature: @primitives$Unit tuckIn(this app$Saddlebag[T], T) mut #205
    │   ├── decls[172] > verb:
    │   │   └── signature: T saddled(this app$Saddlebag[T]) #206
    │   ├── decls[173] > verb:
    │   │   └── signature: @primitives$Unit retuck(this app$Saddlebag[T]) mut #207
    │   ├── decls[174] > type:
    │   │   ├── name: Mark #208
    │   │   ├── kind: reference
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[175] > verb:
    │   │   └── signature: Mark(@primitives$I64) #209
    │   ├── decls[176] > verb:
    │   │   └── signature: @primitives$I64 markOf(T) #210
    │   ├── decls[177] > verb:
    │   │   └── signature: @primitives$I64 keptOf(&T) #211
    │   ├── decls[178] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(T Either) #212
    │   ├── decls[179] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(^T #Type) #213
    │   ├── decls[180] > verb:
    │   │   └── signature: @primitives$I64 modeNamed(&T #Type) #214
    │   ├── decls[181] > verb:
    │   │   └── signature: @primitives$I64 sided(T, U) #215
    │   ├── decls[182] > verb:
    │   │   └── signature: @primitives$I64 sided(U, T) #216
    │   ├── decls[183] > verb:
    │   │   └── signature: @primitives$I64 storedBy(T) #217
    │   ├── decls[184] > verb:
    │   │   └── signature: @primitives$I64 storedBy(^T) #218
    │   ├── decls[185] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[T]) #219
    │   ├── decls[186] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[^T]) #220
    │   ├── decls[187] > verb:
    │   │   └── signature: @primitives$I64 listed(&@primitives$ListRef[&T]) #221
    │   ├── decls[188] > verb:
    │   │   └── signature: @primitives$Unit modes() #222
    │   ├── decls[189] > type:
    │   │   ├── name: Arrow #223
    │   │   ├── kind: reference
    │   │   └── struct[0]: tip : @primitives$I64
    │   ├── decls[190] > verb:
    │   │   └── signature: Arrow(@primitives$I64) #224
    │   ├── decls[191] > type:
    │   │   ├── name: Armory #225
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: racks : @primitives$ListRef[T]
    │   ├── decls[192] > verb:
    │   │   └── signature: Armory(^T #Type) #226
    │   ├── decls[193] > verb:
    │   │   └── signature: Armory(&T #Type) #227
    │   ├── decls[194] > alias:
    │   │   ├── name: Stocked #228
    │   │   └── target: app$Armory[app$Arrow]
    │   ├── decls[195] > alias:
    │   │   ├── name: Lent #229
    │   │   └── target: app$Armory[&app$Arrow]
    │   ├── decls[196] > type:
    │   │   ├── name: Vault #230
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: inner : app$Armory[T]
    │   ├── decls[197] > type:
    │   │   ├── name: Quiver #231
    │   │   ├── kind: reference
    │   │   └── struct[0]: arrows : @primitives$ArrayRef[app$Arrow, 2]
    │   ├── decls[198] > verb:
    │   │   └── signature: Quiver() #232
    │   ├── decls[199] > type:
    │   │   ├── name: Sheath #233
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : T
    │   ├── decls[200] > type:
    │   │   ├── name: Pin #234
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: at : &T
    │   ├── decls[201] > alias:
    │   │   ├── name: Lending #235
    │   │   └── target: app$Sheath[&app$Arrow]
    │   ├── decls[202] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[T]) #236
    │   ├── decls[203] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[^T]) #237
    │   ├── decls[204] > verb:
    │   │   └── signature: @primitives$I64 tallied(&@primitives$ListRef[&T]) #238
    │   ├── decls[205] > verb:
    │   │   └── signature: @primitives$Unit ownerLists() #239
    │   ├── decls[206] > type:
    │   │   ├── name: Bow #242
    │   │   ├── kind: reference
    │   │   └── struct[0]: _arrows : @primitives$I64
    │   ├── decls[207] > verb:
    │   │   └── signature: Bow() #243
    │   ├── decls[208] > verb:
    │   │   └── signature: @primitives$Unit fire(this app$Bow) mut #244
    │   ├── decls[209] > verb:
    │   │   └── signature: @primitives$Unit volley(this T) mut #245
    │   ├── decls[210] > type:
    │   │   ├── name: Gunrack #246
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: held : @primitives$ListRef[T]
    │   ├── decls[211] > alias:
    │   │   ├── name: Arrayed #247
    │   │   └── target: app$Gunrack[app$Bow]
    │   ├── decls[212] > alias:
    │   │   ├── name: Pointed #248
    │   │   └── target: app$Gunrack[&app$Bow]
    │   ├── decls[213] > type:
    │   │   ├── name: Scoreboard #252
    │   │   ├── kind: value
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[214] > verb:
    │   │   └── signature: Scoreboard() #253
    │   ├── decls[215] > verb:
    │   │   └── signature: app$Scoreboard +(app$Scoreboard, app$Scoreboard) #254
    │   ├── decls[216] > verb:
    │   │   └── signature: T merged(T) #255
    │   ├── decls[217] > verb:
    │   │   └── signature: @primitives$Unit salvo(this T) mut #257
    │   ├── decls[218] > type:
    │   │   ├── name: Medal #260
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   └── struct[0]: held : T
    │   ├── decls[219] > verb:
    │   │   └── signature: Medal(T) #261
    │   ├── decls[220] > verb:
    │   │   └── signature: @primitives$Unit shine(this app$Medal[T]) #262
    │   ├── decls[221] > verb:
    │   │   └── signature: @primitives$Unit buffed(T) #263
    │   ├── decls[222] > type:
    │   │   ├── name: Stag #268
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tines : @primitives$I64
    │   ├── decls[223] > verb:
    │   │   └── signature: Stag() #269
    │   ├── decls[224] > verb:
    │   │   └── signature: @primitives$Unit spotted(this app$Stag) #270
    │   ├── decls[225] > type:
    │   │   ├── name: Longbow #271
    │   │   ├── kind: reference
    │   │   └── struct[0]: _draw : @primitives$I64
    │   ├── decls[226] > verb:
    │   │   └── signature: Longbow() #272
    │   ├── decls[227] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Longbow, U) #273
    │   ├── decls[228] > verb:
    │   │   └── signature: @primitives$Unit volleyAt(this T, U) #274
    │   ├── decls[229] > type:
    │   │   ├── name: Javelin #276
    │   │   ├── kind: reference
    │   │   └── struct[0]: _tips : @primitives$I64
    │   ├── decls[230] > verb:
    │   │   └── signature: Javelin() #277
    │   ├── decls[231] > verb:
    │   │   └── signature: @primitives$Unit hunt(this app$Javelin, U) #278
    │   ├── decls[232] > type:
    │   │   ├── name: Ruler #281
    │   │   ├── kind: value
    │   │   └── struct[0]: _marks : @primitives$I64
    │   ├── decls[233] > verb:
    │   │   └── signature: Ruler() #282
    │   ├── decls[234] > verb:
    │   │   └── signature: @primitives$I64 gauge(this app$Ruler, @primitives$Array[@primitives$I64, m]) #283
    │   ├── decls[235] > verb:
    │   │   └── signature: @primitives$Unit measured(T) #284
    │   ├── decls[236] > type:
    │   │   ├── name: Counted #287
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[237] > verb:
    │   │   └── signature: Counted(@concepts$Int) #288
    │   ├── decls[238] > verb:
    │   │   └── signature: T fromZero(T FromLiteral) #289
    │   ├── decls[239] > type:
    │   │   ├── name: Inn #292
    │   │   ├── kind: value
    │   │   └── struct[0]: rooms : @primitives$I64
    │   ├── decls[240] > verb:
    │   │   └── signature: Inn() #293
    │   ├── decls[241] > verb:
    │   │   └── signature: @primitives$Unit host(this app$Inn, U Type) #294
    │   ├── decls[242] > verb:
    │   │   └── signature: @primitives$Unit lodged(T) #295
    │   ├── decls[243] > verb:
    │   │   └── signature: Inn.cap() #298
    │   ├── decls[244] > verb:
    │   │   └── signature: @primitives$I64 capOf(T Capped) #299
    │   ├── decls[245] > type:
    │   │   ├── name: Saber #308
    │   │   ├── kind: value
    │   │   └── struct[0]: edge : @primitives$I64
    │   ├── decls[246] > verb:
    │   │   └── signature: Saber() #309
    │   ├── decls[247] > verb:
    │   │   └── signature: @primitives$Unit cut(this app$Saber, U) #310
    │   ├── decls[248] > verb:
    │   │   └── signature: @primitives$Unit slashed(T) #311
    │   ├── decls[249] > verb:
    │   │   └── signature: @primitives$Unit buffedUp(T) #319
    │   ├── decls[250] > verb:
    │   │   └── signature: @primitives$Unit glazed(T) #320
    │   ├── decls[251] > verb:
    │   │   └── signature: @primitives$Unit varnished(T) #323
    │   ├── decls[252] > type:
    │   │   ├── name: Brooch #324
    │   │   ├── kind: value
    │   │   └── struct[0]: shine : @primitives$I64
    │   ├── decls[253] > verb:
    │   │   └── signature: Brooch() #325
    │   ├── decls[254] > verb:
    │   │   └── signature: @primitives$Unit burnish(this app$Brooch) #326
    │   ├── decls[255] > verb:
    │   │   └── signature: @primitives$Unit rub(this app$Brooch, @primitives$I64) #327
    │   ├── decls[256] > verb:
    │   │   └── signature: @primitives$Unit combed(T) #332
    │   ├── decls[257] > verb:
    │   │   └── signature: @primitives$Unit grained(T) #333
    │   ├── decls[258] > verb:
    │   │   └── signature: @primitives$I64 tracking(T) #339
    │   ├── decls[259] > verb:
    │   │   └── signature: @primitives$I64 volleying(T) #340
    │   ├── decls[260] > type:
    │   │   ├── name: Plank #341
    │   │   ├── kind: value
    │   │   └── struct[0]: length : @primitives$I64
    │   ├── decls[261] > verb:
    │   │   └── signature: Plank() #342
    │   ├── decls[262] > verb:
    │   │   └── signature: @primitives$Unit sand(this app$Plank, @primitives$I64) #343
    │   ├── decls[263] > verb:
    │   │   └── signature: Inn.vacancy() #344
    │   ├── decls[264] > type:
    │   │   ├── name: Larder #349
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[265] > verb:
    │   │   └── signature: Larder() #350
    │   ├── decls[266] > verb:
    │   │   └── signature: @primitives$Unit restockFrom(this app$Larder, U Shelving, U.Item) #351
    │   ├── decls[267] > verb:
    │   │   └── signature: @primitives$Unit stockedUp(T) #352
    │   ├── decls[268] > verb:
    │   │   └── signature: @primitives$Unit armed() #353
    │   ├── decls[269] > verb:
    │   │   └── signature: @primitives$F64 weighed(T) #354
    │   ├── decls[270] > type:
    │   │   ├── name: Level #355
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[271] > verb:
    │   │   └── signature: Level(@primitives$I64) #356
    │   ├── decls[272] > type:
    │   │   ├── name: Knob #357
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[273] > verb:
    │   │   └── signature: Knob(app$Level) #358
    │   ├── decls[274] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #359
    │   ├── decls[275] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #360
    │   ├── decls[276] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block[@primitives$I64]) #361
    │   ├── decls[277] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #362
    │   ├── decls[278] > verb:
    │   │   └── signature: @primitives$Unit looped() #363
    │   ├── decls[279] > type:
    │   │   ├── name: Grip #364
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[280] > verb:
    │   │   └── signature: Grip(&app$Knob) #365
    │   ├── decls[281] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #366
    │   ├── decls[282] > verb:
    │   │   └── signature: @primitives$Unit gripped() #367
    │   ├── decls[283] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #368
    │   ├── decls[284] > verb:
    │   │   └── signature: @primitives$Unit felt() #369
    │   ├── decls[285] > type:
    │   │   ├── name: Dock #370
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[286] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #371
    │   ├── decls[287] > verb:
    │   │   └── signature: @primitives$Unit bound() #372
    │   ├── decls[288] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #373
    │   ├── decls[289] > verb:
    │   │   └── signature: @primitives$Unit shared() #374
    │   ├── decls[290] > verb:
    │   │   └── signature: @primitives$Unit arms() #375
    │   ├── decls[291] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #376
    │   ├── decls[292] > verb:
    │   │   └── signature: @primitives$Unit settledFirst() #377
    │   ├── decls[293] > type:
    │   │   ├── name: Coffer #378
    │   │   ├── kind: reference
    │   │   └── struct[0]: coins : @primitives$I64
    │   ├── decls[294] > verb:
    │   │   └── signature: Coffer(@primitives$I64) #379
    │   ├── decls[295] > verb:
    │   │   └── signature: ^T takenIn(^T) #380
    │   ├── decls[296] > verb:
    │   │   └── signature: ^T takenOwner(^T) #381
    │   ├── decls[297] > verb:
    │   │   └── signature: @primitives$Unit takenEach(@concepts$Array[^T, n]) #382
    │   ├── decls[298] > verb:
    │   │   └── signature: ^T takenMade([^T|@primitives$I64]) #383
    │   ├── decls[299] > verb:
    │   │   └── signature: T takenOn(T) #384
    │   ├── decls[300] > type:
    │   │   ├── name: Cellar #387
    │   │   ├── kind: value
    │   │   └── struct[0]: depth : @primitives$I64
    │   ├── decls[301] > verb:
    │   │   └── signature: Cellar(@primitives$I64) #388
    │   ├── decls[302] > alias:
    │   │   ├── name: Cellar.Loot #389
    │   │   └── target: @primitives$I64
    │   ├── decls[303] > type:
    │   │   ├── name: Attic #390
    │   │   ├── kind: value
    │   │   └── struct[0]: height : @primitives$I64
    │   ├── decls[304] > verb:
    │   │   └── signature: Attic(@primitives$I64) #391
    │   ├── decls[305] > alias:
    │   │   ├── name: Attic.Loot #392
    │   │   └── target: app$Coffer
    │   ├── decls[306] > verb:
    │   │   └── signature: ^T.Loot looted(T, ^T.Loot) #393
    │   ├── decls[307] > type:
    │   │   ├── name: Crane #396
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: lift : [^app$Boulder|T]
    │   ├── decls[308] > type:
    │   │   ├── name: Boulder #397
    │   │   ├── kind: reference
    │   │   └── struct[0]: weight : @primitives$I64
    │   ├── decls[309] > verb:
    │   │   └── signature: @primitives$Unit takes() #398
    │   ├── decls[310] > type:
    │   │   ├── name: Peg #399
    │   │   ├── kind: reference
    │   │   └── struct[0]: depth : @primitives$I64
    │   ├── decls[311] > verb:
    │   │   └── signature: Peg(@primitives$I64) #400
    │   ├── decls[312] > type:
    │   │   ├── name: Loop #401
    │   │   ├── kind: reference
    │   │   └── struct[0]: peg : &app$Peg
    │   ├── decls[313] > verb:
    │   │   └── signature: Loop(&app$Peg) #402
    │   ├── decls[314] > verb:
    │   │   └── signature: @primitives$Unit mapped(@primitives$Array[@primitives$I64, 2], app$Loop) #403
    │   └── decls[315] > verb:
    │       └── signature: @primitives$Unit counts(app$Loop) #404
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #405
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #406
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #407
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #408
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #409
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #410
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #411
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #412
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #413
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #414
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #415
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #416
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #417
        ├── decls[13] > type:
        │   ├── name: Shape #418
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #419
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #420
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #421
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #422
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #423
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #424
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #425
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #426
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, [@primitives$Bool|this S] mut) mut #427
        ├── decls[23] > verb:
        │   └── signature: implicit @primitives$String(shapes$Vec2) #428
        └── decls[24] > verb:
            └── signature: @primitives$F64 heft(shapes$Vec2) #431
