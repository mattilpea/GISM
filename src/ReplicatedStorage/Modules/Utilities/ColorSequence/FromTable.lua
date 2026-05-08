return function(self, color: Color3, colorSequenceData: {any})
	local colorSequenceKeypoints = {}

	for _, colorData in colorSequenceData do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(colorData[1], color:Lerp(colorData[2], colorData[3])))
	end
	
	return ColorSequence.new{unpack(colorSequenceKeypoints)}
end