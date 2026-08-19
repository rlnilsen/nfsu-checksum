--[[
NFSU PC save game checksum algorithm by CoDe RiPPeR:

File Offset        Description
-----------------  -------------------------------------------
0...0x2F           Header (saving date/time, type, name, etc.)
0x2F...0xF68F      Binary saved data, length 0xF660
0xF68F...0xF693    4-byte checksum of the above block

int chksum(const unsigned char *savedata)
{
    int i, bt = 0, csum = 0, k = 1;
    if ( savedata != NULL )
    {
        savedata += 0x2F;
        for (i=0; i < 0xF660; i++)
        {
            bt = savedata[i];
            k = (bt + k) % 0xFFF1;
            csum = (csum + k) % 0xFFF1;
        }
        csum = (csum << 16) + k;
    }
    return csum;
}
]]

local HEADER_SIZE = 0x2f
local DATA_SIZE = 0xf660
local CHECKSUM_SIZE = 0x4

local function checksum(data)
	assert(data)
	local csum = 0
	local k = 1
	for i=1, DATA_SIZE do
		local bt = data:byte(i)
		k = (bt + k) % 0xfff1
		csum = (csum + k) % 0xfff1
	end
	csum = (csum << 16) + k
	return csum
end

--calculates and prints checksum of nfsu save file
--also prints checksum stored as last 4 bytes in file
--does not modify file
local function test(filename)
	local file = assert(io.open(filename, 'rb'))
	
	--skip header
	assert(file:read(HEADER_SIZE))
	
	local data = file:read(DATA_SIZE)
	assert(data and #data == DATA_SIZE, 'unexpected end of file')
	local newcsum = checksum(data)
	print(("calculated checksum: 0x%08x"):format(newcsum))
	
	local oldcsum = assert(file:read(CHECKSUM_SIZE))
	oldcsum = ('<I4'):unpack(oldcsum)
	print(("  existing checksum: 0x%08x"):format(oldcsum))
	
	file:close()
end

test [[test.ugd]]
