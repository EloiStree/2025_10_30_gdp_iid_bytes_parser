# File: res://utils/IIDToBytes.gd
# Utility for converting IID-related data to little-endian bytes
# Uses struct iiQ style layouts
#  value:int
#  index:int, value:int
#  value:int, ntp_utc_timestamp_date:ulong
#  index:int, value:int, ntp_utc_timestamp_date:ulong

class_name IIDToBytes
extends Object

static func _pack_int32_le(value: int) -> PackedByteArray:
	var arr := PackedByteArray()
	arr.resize(4)
	arr.encode_s32(0, value)
	return arr

static func _pack_uint64_le(value: int) -> PackedByteArray:
	var arr := PackedByteArray()
	arr.resize(8)
	arr.encode_u64(0, value)  # Always unsigned 64-bit
	return arr

static func value_to_bytes(value: int) -> PackedByteArray:
	# struct iiQ (value:int)
	return _pack_int32_le(value)

static func index_value_to_bytes(index: int, value: int) -> PackedByteArray:
	# struct iiQ (index:int, value:int)
	var arr := PackedByteArray()
	arr.append_array(_pack_int32_le(index))
	arr.append_array(_pack_int32_le(value))
	return arr

static func value_date_to_bytes(value: int, ntp_utc_timestamp_date: int) -> PackedByteArray:
	# struct iiQ (value:int, ntp_utc_timestamp_date:ulong)
	var arr := PackedByteArray()
	arr.append_array(_pack_int32_le(value))
	arr.append_array(_pack_uint64_le(ntp_utc_timestamp_date))
	return arr

static func index_value_date_to_bytes(index: int, value: int, ntp_utc_timestamp_date: int) -> PackedByteArray:
	# struct iiQ (index:int, value:int, ntp_utc_timestamp_date:ulong)
	var arr := PackedByteArray()
	arr.append_array(_pack_int32_le(index))
	arr.append_array(_pack_int32_le(value))
	arr.append_array(_pack_uint64_le(ntp_utc_timestamp_date))
	return arr
