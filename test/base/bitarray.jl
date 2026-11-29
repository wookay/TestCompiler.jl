module test_base_bitarray

using Test

@test BitArray{1}([0b0, 0b1]) == BitVector([0, 1])
@test BitArray{2}([0b0  0b1]) == BitMatrix([0  1])

Base.pack8bools
@test Base.pack8bools(UInt64(2^0))  == 0x01
@test Base.pack8bools(UInt64(2^1))  == 0x02
@test Base.pack8bools(UInt64(2^2))  == 0x04
@test Base.pack8bools(UInt64(2^3))  == 0x08
@test Base.pack8bools(UInt64(2^4))  == 0x10
@test Base.pack8bools(UInt64(2^5))  == 0x20
@test Base.pack8bools(UInt64(2^6))  == 0x40
@test Base.pack8bools(UInt64(2^7))  == 0x81

end # module test_base_bitarray
