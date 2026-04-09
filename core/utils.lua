-- core/utils.lua — Funzioni pure, zero side effects
-- Usato ovunque. Mai stato mutabile qui dentro.

local Utils = {}

function Utils.clamp(val, min, max)
    return math.max(min, math.min(max, val))
end

function Utils.lerp(a, b, t)
    return a + (b - a) * t
end

function Utils.round(x)
    return math.floor(x + 0.5)
end

function Utils.deepcopy(orig)
    if type(orig) ~= "table" then return orig end
    local copy = {}
    for k, v in pairs(orig) do
        copy[Utils.deepcopy(k)] = Utils.deepcopy(v)
    end
    return setmetatable(copy, getmetatable(orig))
end

function Utils.shuffle(t)
    local n = #t
    for i = n, 2, -1 do
        local j = math.random(i)
        t[i], t[j] = t[j], t[i]
    end
    return t
end

function Utils.weighted_random(items, weight_fn)
    local total = 0
    for _, item in ipairs(items) do
        total = total + weight_fn(item)
    end
    local r = math.random() * total
    for _, item in ipairs(items) do
        r = r - weight_fn(item)
        if r <= 0 then return item end
    end
    return items[#items]
end

function Utils.contains(t, val)
    for _, v in ipairs(t) do
        if v == val then return true end
    end
    return false
end

function Utils.filter(t, fn)
    local out = {}
    for _, v in ipairs(t) do
        if fn(v) then out[#out + 1] = v end
    end
    return out
end

function Utils.map(t, fn)
    local out = {}
    for i, v in ipairs(t) do
        out[i] = fn(v, i)
    end
    return out
end

function Utils.sum(t, fn)
    local s = 0
    for _, v in ipairs(t) do
        s = s + (fn and fn(v) or v)
    end
    return s
end

function Utils.random_element(t)
    if #t == 0 then return nil end
    return t[math.random(#t)]
end

--- Genera un ID unico corto
function Utils.uid()
    local chars = "abcdefghijklmnopqrstuvwxyz0123456789"
    local out = {}
    for i = 1, 8 do
        local idx = math.random(#chars)
        out[i] = chars:sub(idx, idx)
    end
    return table.concat(out)
end

--- Merge due tabelle (shallow). t2 sovrascrive t1.
function Utils.merge(t1, t2)
    local out = {}
    for k, v in pairs(t1) do out[k] = v end
    for k, v in pairs(t2) do out[k] = v end
    return out
end

return Utils
