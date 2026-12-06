└── program:
    ├── packages[0] > package:
    │   ├── name: app
    │   ├── decls[0] > verb:
    │   │   └── signature: @primitives$I64 summed(@primitives$I64) #1
    │   ├── decls[1] > type:
    │   │   ├── name: Lamp #2
    │   │   ├── kind: reference
    │   │   └── struct[0]: watts : @primitives$I64
    │   ├── decls[2] > verb:
    │   │   └── signature: Lamp(@primitives$I64) #3
    │   ├── decls[3] > verb:
    │   │   └── signature: @primitives$Unit each(&@primitives$ListRef<T>, @concepts$Block<T>) #4
    │   ├── decls[4] > verb:
    │   │   └── signature: @primitives$I64 lit() #5
    │   ├── decls[5] > verb:
    │   │   └── signature: &app$Lamp brightest(&@primitives$ListRef<&app$Lamp>, &app$Lamp) #6
    │   ├── decls[6] > alias:
    │   │   ├── name: Int #7
    │   │   └── target: @primitives$I64
    │   ├── decls[7] > alias:
    │   │   ├── name: Float #8
    │   │   └── target: @primitives$F64
    │   ├── decls[8] > alias:
    │   │   ├── name: Bool #9
    │   │   └── target: @primitives$Bool
    │   ├── decls[9] > alias:
    │   │   ├── name: Unit #10
    │   │   └── target: @primitives$Unit
    │   ├── decls[10] > alias:
    │   │   ├── name: String #11
    │   │   └── target: @primitives$String
    │   ├── decls[11] > alias:
    │   │   ├── name: Array #12
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array<T, n>
    │   ├── decls[12] > verb:
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block<@primitives$Unit>) #13
    │   ├── decls[13] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block<@primitives$Unit>) mut #14
    │   ├── decls[14] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block<@primitives$Unit>) #15
    │   ├── decls[15] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block<@primitives$Unit>) mut #16
    │   ├── decls[16] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #17
    │   ├── decls[17] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #18
    │   ├── decls[18] > type:
    │   │   ├── name: Pair #19
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[19] > verb:
    │   │   └── signature: Pair(T, T) #20
    │   ├── decls[20] > verb:
    │   │   └── signature: T sum(app$Pair<T>) #21
    │   ├── decls[21] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array<T, n>) #22
    │   ├── decls[22] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array<@primitives$I64, n>, n @concepts$Int) #23
    │   ├── decls[23] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array<@primitives$I64, 3>, n @concepts$Int) #24
    │   ├── decls[24] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array<@primitives$I64, 3>, count @concepts$Int) #25
    │   ├── decls[25] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array<@primitives$I64, 3>, n @concepts$Int) #26
    │   ├── decls[26] > verb:
    │   │   └── signature: app$Pair<@primitives$I64> pairOf(@concepts$Int, @concepts$Int) #27
    │   ├── decls[27] > verb:
    │   │   └── signature: app$Pair<@primitives$F64> pairOf(@concepts$Float, @concepts$Float) #28
    │   ├── decls[28] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #29
    │   ├── decls[29] > type:
    │   │   ├── name: Crew #30
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[30] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #31
    │   ├── decls[31] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #32
    │   ├── decls[32] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #33
    │   ├── decls[33] > type:
    │   │   ├── name: Holder #34
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[34] > verb:
    │   │   └── signature: Holder(T) #35
    │   ├── decls[35] > verb:
    │   │   └── signature: ^T relayed(^T) #36
    │   ├── decls[36] > verb:
    │   │   └── signature: ^T zeroed(T) #37
    │   ├── decls[37] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #38
    │   ├── decls[38] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #39
    │   ├── decls[39] > verb:
    │   │   └── signature: T twice(T) #40
    │   ├── decls[40] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #41
    │   ├── decls[41] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #42
    │   ├── decls[42] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #43
    │   ├── decls[43] > verb:
    │   │   └── signature: Pair.zeros(T Type) #44
    │   ├── decls[44] > type:
    │   │   ├── name: Duo #45
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[45] > type:
    │   │   ├── name: Rack #46
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef<app$Duo<T>>
    │   ├── decls[46] > type:
    │   │   ├── name: Tally #47
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[47] > verb:
    │   │   └── signature: Rack(T Type) #48
    │   ├── decls[48] > verb:
    │   │   └── signature: Tally(T Type, n @concepts$Int) #49
    │   ├── decls[49] > type:
    │   │   ├── name: Grid #50
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally<@primitives$Array<T, n>, n>
    │   ├── decls[50] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #51
    │   ├── decls[51] > verb:
    │   │   └── signature: @primitives$Unit racks() #52
    │   ├── decls[52] > verb:
    │   │   └── signature: ^@primitives$ListRef<T> emptyOf(T Type) #53
    │   ├── decls[53] > verb:
    │   │   └── signature: T zeroOf(T Type) #54
    │   ├── decls[54] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Type) #55
    │   ├── decls[55] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Type) mut #56
    │   ├── decls[56] > verb:
    │   │   └── signature: T unusedZero(T Type) #57
    │   ├── decls[57] > verb:
    │   │   └── signature: @primitives$Unit takers() #58
    │   ├── decls[58] > type:
    │   │   ├── name: Steps #59
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[59] > verb:
    │   │   └── signature: Steps() #60
    │   ├── decls[60] > verb:
    │   │   └── signature: @primitives$Unit drives() #61
    │   ├── decls[61] > type:
    │   │   ├── name: Level #62
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[62] > verb:
    │   │   └── signature: Level(@primitives$I64) #63
    │   ├── decls[63] > type:
    │   │   ├── name: Knob #64
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[64] > verb:
    │   │   └── signature: Knob(app$Level) #65
    │   ├── decls[65] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #66
    │   ├── decls[66] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #67
    │   ├── decls[67] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block<@primitives$I64>) #68
    │   ├── decls[68] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #69
    │   ├── decls[69] > verb:
    │   │   └── signature: @primitives$Unit looped() #70
    │   ├── decls[70] > type:
    │   │   ├── name: Grip #71
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[71] > verb:
    │   │   └── signature: Grip(&app$Knob) #72
    │   ├── decls[72] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #73
    │   ├── decls[73] > verb:
    │   │   └── signature: @primitives$Unit gripped() #74
    │   ├── decls[74] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #75
    │   ├── decls[75] > verb:
    │   │   └── signature: @primitives$Unit felt() #76
    │   ├── decls[76] > type:
    │   │   ├── name: Dock #77
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[77] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #78
    │   ├── decls[78] > verb:
    │   │   └── signature: @primitives$Unit bound() #79
    │   ├── decls[79] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #80
    │   ├── decls[80] > verb:
    │   │   └── signature: @primitives$Unit shared() #81
    │   ├── decls[81] > verb:
    │   │   └── signature: @primitives$Unit arms() #82
    │   ├── decls[82] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #83
    │   └── decls[83] > verb:
    │       └── signature: @primitives$Unit settledFirst() #84
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #85
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #86
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #87
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #88
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #89
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #90
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #91
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #92
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #93
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #94
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #95
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #96
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #97
        ├── decls[13] > type:
        │   ├── name: Shape #98
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #99
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #100
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #101
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #102
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #103
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #104
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #105
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #106
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, @primitives$Bool[this S] mut) mut #107
        └── decls[23] > verb:
            └── signature: implicit @primitives$String(shapes$Vec2) #108
