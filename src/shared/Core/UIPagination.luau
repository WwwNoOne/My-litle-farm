--!strict
-- Lógica pura de paginación y carruseles de slots fijos (sin Instances, testeable en Lune).

local UIPagination = {}

function UIPagination.GetPageCount(totalItems: number, slotsPerPage: number): number
	local perPage = math.max(1, math.floor(slotsPerPage))
	if totalItems <= 0 then
		return 1
	end
	return math.ceil(totalItems / perPage)
end

function UIPagination.ClampPage(page: number, totalItems: number, slotsPerPage: number): number
	local pageCount = UIPagination.GetPageCount(totalItems, slotsPerPage)
	return math.clamp(math.floor(page), 1, pageCount)
end

function UIPagination.GetPageSlice<T>(items: { T }, page: number, slotsPerPage: number): { T }
	local perPage = math.max(1, math.floor(slotsPerPage))
	local safePage = UIPagination.ClampPage(page, #items, perPage)
	local startIdx = (safePage - 1) * perPage + 1
	local endIdx = math.min(#items, startIdx + perPage - 1)

	local slice: { T } = {}
	for i = startIdx, endIdx do
		table.insert(slice, items[i])
	end
	return slice
end

return UIPagination
