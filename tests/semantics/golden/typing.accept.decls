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
    │   ├── decls[5] > alias:
    │   │   ├── name: Int #6
    │   │   └── target: @primitives$I64
    │   ├── decls[6] > alias:
    │   │   ├── name: Float #7
    │   │   └── target: @primitives$F64
    │   ├── decls[7] > alias:
    │   │   ├── name: Bool #8
    │   │   └── target: @primitives$Bool
    │   ├── decls[8] > alias:
    │   │   ├── name: Unit #9
    │   │   └── target: @primitives$Unit
    │   ├── decls[9] > alias:
    │   │   ├── name: String #10
    │   │   └── target: @primitives$String
    │   ├── decls[10] > alias:
    │   │   ├── name: Array #11
    │   │   ├── params: T Type, n @concepts$Int
    │   │   └── target: @primitives$Array<T, n>
    │   ├── decls[11] > verb:
    │   │   └── signature: @primitives$Bool if(@primitives$Bool, @concepts$Block<@primitives$Unit>) #12
    │   ├── decls[12] > verb:
    │   │   └── signature: @primitives$Unit elif(this @primitives$Bool, @primitives$Bool, @concepts$Block<@primitives$Unit>) mut #13
    │   ├── decls[13] > verb:
    │   │   └── signature: @primitives$Unit else(this @primitives$Bool, @concepts$Block<@primitives$Unit>) #14
    │   ├── decls[14] > verb:
    │   │   └── signature: @primitives$Unit to(this @primitives$I64, @primitives$I64, @concepts$Block<@primitives$Unit>) mut #15
    │   ├── decls[15] > verb:
    │   │   └── signature: @primitives$Unit say(@primitives$String) #16
    │   ├── decls[16] > verb:
    │   │   └── signature: T pick(T, T, @primitives$Bool) #17
    │   ├── decls[17] > type:
    │   │   ├── name: Pair #18
    │   │   ├── params: T Type
    │   │   ├── kind: value
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[18] > verb:
    │   │   └── signature: Pair(T, T) #19
    │   ├── decls[19] > verb:
    │   │   └── signature: T sum(app$Pair<T>) #20
    │   ├── decls[20] > verb:
    │   │   └── signature: @primitives$I64 elementCount(@primitives$Array<T, n>) #21
    │   ├── decls[21] > verb:
    │   │   └── signature: @primitives$I64 measured(@primitives$Array<@primitives$I64, n>, n @concepts$Int) #22
    │   ├── decls[22] > verb:
    │   │   └── signature: @primitives$I64 relayed(@primitives$Array<@primitives$I64, 3>, n @concepts$Int) #23
    │   ├── decls[23] > verb:
    │   │   └── signature: @primitives$I64 forwarded(@primitives$Array<@primitives$I64, 3>, count @concepts$Int) #24
    │   ├── decls[24] > verb:
    │   │   └── signature: @primitives$I64 sizedLike(@primitives$Array<@primitives$I64, 3>, n @concepts$Int) #25
    │   ├── decls[25] > verb:
    │   │   └── signature: app$Pair<@primitives$I64> pairOf(@concepts$Int, @concepts$Int) #26
    │   ├── decls[26] > verb:
    │   │   └── signature: app$Pair<@primitives$F64> pairOf(@concepts$Float, @concepts$Float) #27
    │   ├── decls[27] > verb:
    │   │   └── signature: @primitives$F64?@primitives$String safeDivide(@primitives$F64, @primitives$F64) #28
    │   ├── decls[28] > type:
    │   │   ├── name: Crew #29
    │   │   ├── kind: reference
    │   │   ├── struct[0]: lead : shapes$Shape
    │   │   └── struct[1]: backup : &shapes$Shape
    │   ├── decls[29] > verb:
    │   │   └── signature: Crew(^shapes$Shape, &shapes$Shape) #30
    │   ├── decls[30] > verb:
    │   │   └── signature: ^shapes$Shape grown(^shapes$Shape) #31
    │   ├── decls[31] > verb:
    │   │   └── signature: &shapes$Shape leadOf(&app$Crew) #32
    │   ├── decls[32] > type:
    │   │   ├── name: Holder #33
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: item : T
    │   ├── decls[33] > verb:
    │   │   └── signature: Holder(T) #34
    │   ├── decls[34] > verb:
    │   │   └── signature: ^T relayed(^T) #35
    │   ├── decls[35] > verb:
    │   │   └── signature: ^T zeroed(T) #36
    │   ├── decls[36] > verb:
    │   │   └── signature: @primitives$String describe(shapes$Corner) #37
    │   ├── decls[37] > verb:
    │   │   └── signature: @primitives$Unit?@primitives$String main() #38
    │   ├── decls[38] > verb:
    │   │   └── signature: T twice(T) #39
    │   ├── decls[39] > verb:
    │   │   └── signature: @primitives$I64 lowByte(@primitives$I64) #40
    │   ├── decls[40] > verb:
    │   │   └── signature: @primitives$F64 hypotenuse(@primitives$F64, @primitives$F64) #41
    │   ├── decls[41] > verb:
    │   │   └── signature: @primitives$F64 heading(@primitives$F64, @primitives$F64) #42
    │   ├── decls[42] > verb:
    │   │   └── signature: Pair.zeros(T Type) #43
    │   ├── decls[43] > type:
    │   │   ├── name: Duo #44
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   ├── struct[0]: left : T
    │   │   └── struct[1]: right : T
    │   ├── decls[44] > type:
    │   │   ├── name: Rack #45
    │   │   ├── params: T Type
    │   │   ├── kind: reference
    │   │   └── struct[0]: duos : @primitives$ListRef<app$Duo<T>>
    │   ├── decls[45] > type:
    │   │   ├── name: Tally #46
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: count : @primitives$I64
    │   ├── decls[46] > verb:
    │   │   └── signature: Rack(T Type) #47
    │   ├── decls[47] > verb:
    │   │   └── signature: Tally(T Type, n @concepts$Int) #48
    │   ├── decls[48] > type:
    │   │   ├── name: Grid #49
    │   │   ├── params: T Type, n @concepts$Int
    │   │   ├── kind: reference
    │   │   └── struct[0]: rows : app$Tally<@primitives$Array<T, n>, n>
    │   ├── decls[49] > verb:
    │   │   └── signature: Grid(T Type, n @concepts$Int) #50
    │   ├── decls[50] > verb:
    │   │   └── signature: @primitives$Unit racks() #51
    │   ├── decls[51] > verb:
    │   │   └── signature: ^@primitives$ListRef<T> emptyOf(T Type) #52
    │   ├── decls[52] > verb:
    │   │   └── signature: T zeroOf(T Type) #53
    │   ├── decls[53] > verb:
    │   │   └── signature: @primitives$I64 sized(this @primitives$I64, T Type) #54
    │   ├── decls[54] > verb:
    │   │   └── signature: @primitives$Unit bump(this @primitives$I64, T Type) mut #55
    │   ├── decls[55] > verb:
    │   │   └── signature: T unusedZero(T Type) #56
    │   ├── decls[56] > verb:
    │   │   └── signature: @primitives$Unit takers() #57
    │   ├── decls[57] > type:
    │   │   ├── name: Steps #58
    │   │   ├── kind: value
    │   │   └── struct[0]: n : @primitives$I64
    │   ├── decls[58] > verb:
    │   │   └── signature: Steps() #59
    │   ├── decls[59] > verb:
    │   │   └── signature: @primitives$Unit drives() #60
    │   ├── decls[60] > type:
    │   │   ├── name: Level #61
    │   │   ├── kind: value
    │   │   └── struct[0]: value : @primitives$I64
    │   ├── decls[61] > verb:
    │   │   └── signature: Level(@primitives$I64) #62
    │   ├── decls[62] > type:
    │   │   ├── name: Knob #63
    │   │   ├── kind: reference
    │   │   └── struct[0]: level : app$Level
    │   ├── decls[63] > verb:
    │   │   └── signature: Knob(app$Level) #64
    │   ├── decls[64] > verb:
    │   │   └── signature: @primitives$I64 sense(&app$Knob) #65
    │   ├── decls[65] > verb:
    │   │   └── signature: @primitives$Unit turn(this app$Level) mut #66
    │   ├── decls[66] > verb:
    │   │   └── signature: @primitives$Unit times(@primitives$I64, @concepts$Block<@primitives$I64>) #67
    │   ├── decls[67] > verb:
    │   │   └── signature: @primitives$Unit branched(@primitives$Bool) #68
    │   ├── decls[68] > verb:
    │   │   └── signature: @primitives$Unit looped() #69
    │   ├── decls[69] > type:
    │   │   ├── name: Grip #70
    │   │   ├── kind: reference
    │   │   └── struct[0]: knob : &app$Knob
    │   ├── decls[70] > verb:
    │   │   └── signature: Grip(&app$Knob) #71
    │   ├── decls[71] > verb:
    │   │   └── signature: @primitives$Unit squeeze(this app$Grip) mut #72
    │   ├── decls[72] > verb:
    │   │   └── signature: @primitives$Unit gripped() #73
    │   ├── decls[73] > verb:
    │   │   └── signature: @primitives$I64 feel(app$Grip) #74
    │   ├── decls[74] > verb:
    │   │   └── signature: @primitives$Unit felt() #75
    │   ├── decls[75] > type:
    │   │   ├── name: Dock #76
    │   │   ├── kind: reference
    │   │   ├── variant[0]: full : app$Level
    │   │   └── variant[1]: empty : @primitives$I64
    │   ├── decls[76] > verb:
    │   │   └── signature: @primitives$I64 docked(&app$Dock) #77
    │   ├── decls[77] > verb:
    │   │   └── signature: @primitives$Unit bound() #78
    │   ├── decls[78] > verb:
    │   │   └── signature: @primitives$Unit share(this app$Knob, &app$Knob) mut #79
    │   ├── decls[79] > verb:
    │   │   └── signature: @primitives$Unit shared() #80
    │   ├── decls[80] > verb:
    │   │   └── signature: @primitives$Unit arms() #81
    │   ├── decls[81] > verb:
    │   │   └── signature: @primitives$I64?@primitives$String halving(@primitives$I64) #82
    │   └── decls[82] > verb:
    │       └── signature: @primitives$Unit settledFirst() #83
    └── packages[1] > package:
        ├── name: shapes
        ├── decls[0] > alias:
        │   ├── name: Float #84
        │   └── target: @primitives$F64
        ├── decls[1] > alias:
        │   ├── name: Unit #85
        │   └── target: @primitives$Unit
        ├── decls[2] > alias:
        │   ├── name: String #86
        │   └── target: @primitives$String
        ├── decls[3] > type:
        │   ├── name: Vec2 #87
        │   ├── kind: value
        │   ├── struct[0]: x : @primitives$F64
        │   └── struct[1]: y : @primitives$F64
        ├── decls[4] > verb:
        │   └── signature: Vec2(@primitives$F64, @primitives$F64) #88
        ├── decls[5] > verb:
        │   └── signature: Vec2.zero() #89
        ├── decls[6] > verb:
        │   └── signature: Vec2{x @primitives$F64; y @primitives$F64 = ...} #90
        ├── decls[7] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, shapes$Vec2) #91
        ├── decls[8] > verb:
        │   └── signature: shapes$Vec2 ~(shapes$Vec2) #92
        ├── decls[9] > verb:
        │   └── signature: shapes$Vec2 +(shapes$Vec2, @concepts$Float) #93
        ├── decls[10] > verb:
        │   └── signature: @primitives$F64 length(this shapes$Vec2) #94
        ├── decls[11] > verb:
        │   └── signature: @primitives$Unit scale(this shapes$Vec2, @primitives$F64) mut #95
        ├── decls[12] > verb:
        │   └── signature: implicit Vec2(@concepts$Float) #96
        ├── decls[13] > type:
        │   ├── name: Shape #97
        │   ├── kind: reference
        │   ├── variant[0]: circle : @primitives$F64
        │   ├── variant[1]: square : @primitives$F64
        │   └── variant[2]: point : shapes$Vec2
        ├── decls[14] > type:
        │   ├── name: Corner #98
        │   ├── kind: value
        │   ├── enum[0]: topLeft
        │   ├── enum[1]: topRight
        │   ├── enum[2]: bottomLeft
        │   └── enum[3]: bottomRight
        ├── decls[15] > enum_map:
        │   ├── map: shapes$Corner.label #99
        │   └── type: @primitives$String
        ├── decls[16] > type:
        │   ├── name: Meters #100
        │   ├── kind: value
        │   └── struct[0]: _value : @primitives$F64
        ├── decls[17] > verb:
        │   └── signature: Meters(@primitives$F64) #101
        ├── decls[18] > verb:
        │   └── signature: shapes$Meters +(shapes$Meters, shapes$Meters) #102
        ├── decls[19] > verb:
        │   └── signature: @primitives$F64 inFeet(shapes$Meters) #103
        ├── decls[20] > verb:
        │   └── signature: @primitives$F64 _half(@primitives$F64) #104
        ├── decls[21] > verb:
        │   └── signature: @primitives$F64 area(&shapes$Shape) #105
        ├── decls[22] > verb:
        │   └── signature: @primitives$Unit drive(this S, @primitives$Bool[this S] mut) mut #106
        └── decls[23] > verb:
            └── signature: implicit @primitives$String(shapes$Vec2) #107
