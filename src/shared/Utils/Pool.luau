--! strict

type Pool = {
	Template: any,
	Active: { any? },
	Inactive: { any? },
}

local Pool = {}
Pool.__index = Pool

function Pool.new(template: any): Pool
	local self = setmetatable({}, Pool)
	
	self.Template = template
	self.Active = {}
	self.Inactive = {}
	
	return self
end

function Pool:BulkCreate(count: number)
	for _ = 1, count do
		table.insert(self.Inactive, self.Template:Clone())
	end
end

function Pool:Fetch()
	local element = table.remove(self.Inactive)
	if not element then
		element = self.Template:Clone()
	end
	
	table.insert(self.Active, element)
	
	return element
end

function Pool:Restore(element: Instance)
    element.Parent = nil

	local index = table.find(self.Active, element)
	if not index then
		return
	end
	
	table.remove(self.Active, index)
	table.insert(self.Inactive, element)
end

return Pool
