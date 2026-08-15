--the 256-entry crc32 table used by nfsu (reversed from pcsx2, see
--nfsuextractcrc32table.lua) is exactly the standard crc32 table
--(non-reflected, polynomial 0x04c11db7), so instead of storing the
--table it is computed on the fly, 8 bit steps per byte
local function crc_byte(x)
	x = x << 24
	for i = 1, 8 do
		if x & 0x80000000 ~= 0 then
			x = (x << 1) ~ 0x04c11db7
		else
			x = x << 1
		end
		x = x & 0xffffffff
	end
	return x
end

--crc32 algorithm reversed from pcsx2 debugger disassembly, see z_un_002bdef8 in nfsu_re.txt
--calculates crc32 of nbytes bytes from file and the bytes of nbytes itself
--x is the crc32 seed
local function checksum(file, nbytes, x)
	for i = 1, nbytes do
		local data = assert(file:read(1))
		data = data:byte()
		local x1 = x >> 24
		x1 = x1 ~ data
		x = x << 8
		x = x ~ crc_byte(x1)
		x = x & 0xffffffff
	end
	
	local a3 = nbytes
	repeat
		local data = a3 & 0xff
		local x1 = x >> 24
		x1 = x1 ~ data
		local a1 = x << 8
		a3 = a3 // 256
		x = a1 ~ crc_byte(x1)
		x = x & 0xffffffff
	until a3 <= 0
	
	return ~x & 0xffffffff
end

--calculates and prints crc32 of nfsu save file from a pcsx2 memory card set to save as a folder
--also prints crc32 stored as last 4 bytes in file
--does not modify file
local function test(filename)
	local file = assert(io.open(filename, 'rb'))
	
	local newcsum = checksum(file, 63929, 0xffffffff)
	print(("calculated checksum: 0x%08x"):format(newcsum))
	
	local oldcsum = assert(file:read(4))
	oldcsum = ('<I4'):unpack(oldcsum)
	print(("  existing checksum: 0x%08x"):format(oldcsum))

	file:close()
end

test([[test.nfs]])
