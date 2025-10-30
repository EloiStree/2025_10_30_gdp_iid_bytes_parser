# File: res://utils/BytesToIID.gd
# Companion class to IIDToBytes
# Decodes little-endian struct iiQ-style byte layouts back into values.

class_name BytesToIID
extends Object

static func _read_int32_le(bytes: PackedByteArray, offset: int = 0) -> int:
	return bytes.decode_s32(offset)

static func _read_uint64_le(bytes: PackedByteArray, offset: int = 0) -> int:
	return bytes.decode_u64(offset)

# ---- Struct definition ----

class STRUCT_IID:
	var index_int: int = 0
	var value_int: int = 0
	var date_ulong: int = 0

	func _to_string() -> String:
		return "STRUCT_IID(index_int=%d, value_int=%d, date_ulong=%d)" % [index_int, value_int, date_ulong]

# ---- Universal decoder ----

static func bytes_to_iid(bytes: PackedByteArray, default_index: int = 0) -> STRUCT_IID:
	var array_size := bytes.size()
	var iid := STRUCT_IID.new()

	match array_size:
		4:
			# struct iiQ (value:int)
			iid.index_int = default_index
			iid.value_int = _read_int32_le(bytes, 0)
			iid.date_ulong = 0

		8:
			# struct iiQ (index:int, value:int)
			iid.index_int = _read_int32_le(bytes, 0)
			iid.value_int = _read_int32_le(bytes, 4)
			iid.date_ulong = 0

		12:
			# struct iiQ (value:int, ntp_utc_timestamp_date:ulong)
			iid.index_int = default_index
			iid.value_int = _read_int32_le(bytes, 0)
			iid.date_ulong = _read_uint64_le(bytes, 4)

		16:
			# struct iiQ (index:int, value:int, ntp_utc_timestamp_date:ulong)
			iid.index_int = _read_int32_le(bytes, 0)
			iid.value_int = _read_int32_le(bytes, 4)
			iid.date_ulong = _read_uint64_le(bytes, 8)

		_:
			push_warning("Unexpected IID byte size: %d" % array_size)

	return iid

static func is_bytes_iid_format(bytes: PackedByteArray) -> bool:
	var size = bytes.size()
	return size==4||size==8||size==12||size==16

static func bytes_to_value(bytes: PackedByteArray) -> STRUCT_IID:
	assert(bytes.size() == 4, "Expected 4 bytes for value:int")
	var iid := STRUCT_IID.new()
	iid.value_int = _read_int32_le(bytes, 0)
	return iid

static func bytes_to_index_value(bytes: PackedByteArray) -> STRUCT_IID:
	assert(bytes.size() == 8, "Expected 8 bytes for index:int + value:int")
	var iid := STRUCT_IID.new()
	iid.index_int = _read_int32_le(bytes, 0)
	iid.value_int = _read_int32_le(bytes, 4)
	return iid

static func bytes_to_value_date(bytes: PackedByteArray) -> STRUCT_IID:
	assert(bytes.size() == 12, "Expected 12 bytes for value:int + ntp_utc_timestamp_date:ulong")
	var iid := STRUCT_IID.new()
	iid.value_int = _read_int32_le(bytes, 0)
	iid.date_ulong = _read_uint64_le(bytes, 4)
	return iid

static func bytes_to_index_value_date(bytes: PackedByteArray) -> STRUCT_IID:
	assert(bytes.size() == 16, "Expected 16 bytes for index:int + value:int + ntp_utc_timestamp_date:ulong")
	var iid := STRUCT_IID.new()
	iid.index_int = _read_int32_le(bytes, 0)
	iid.value_int = _read_int32_le(bytes, 4)
	iid.date_ulong = _read_uint64_le(bytes, 8)
	return iid
