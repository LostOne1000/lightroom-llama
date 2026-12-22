--- TitleFormatter.lua — Compose final photo titles from an optional series title.
--- Pure Lua module with no Lightroom SDK dependencies. Shared by the
--- single-photo dialog and batch processing so title composition behaves
--- identically in both flows. The series prefix is applied programmatically;
--- the LLM is never asked to reproduce it.

local formatter = {}

--------------------------------------------------------------------------------
-- Constants
--------------------------------------------------------------------------------

--- Separator placed between the series title and the individual photo title.
formatter.SEPARATOR = " — "

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

--- Trim leading and trailing whitespace from a string.
---@param value string|nil Value to trim
---@return string Trimmed string; "" when the input is nil
local function trim(value)
    if not value then
        return ""
    end
    return value:match("^%s*(.-)%s*$") or ""
end

--------------------------------------------------------------------------------
-- Public API
--------------------------------------------------------------------------------

--- Normalize a user-supplied series title by trimming whitespace.
---@param seriesTitle string|nil Raw series title
---@return string Trimmed series title; "" when nil or whitespace-only
function formatter.normalize(seriesTitle)
    return trim(seriesTitle)
end

--- Compose the final title to save to the catalog.
--- When the series title is disabled or empty, the photo title is returned
--- unchanged. When enabled, the trimmed series title is prepended using the
--- em dash separator. A photo title that already carries the recognized series
--- prefix is returned as-is, so regenerating never duplicates the prefix.
---@param photoTitle string|nil Individual (AI-generated) photo title
---@param seriesTitle string|nil User-supplied series title (whitespace-trimmed)
---@param useSeries boolean Whether series composition is enabled
---@return string|nil finalTitle Title to save; nil only when photoTitle is nil
function formatter.compose(photoTitle, seriesTitle, useSeries)
    if not useSeries or photoTitle == nil then
        return photoTitle
    end

    local series = trim(seriesTitle)
    if series == "" then
        return photoTitle
    end

    local prefix = series .. formatter.SEPARATOR
    if photoTitle:sub(1, #prefix) == prefix then
        return photoTitle
    end

    -- Avoid a dangling separator when there is no photo title to prepend to.
    if trim(photoTitle) == "" then
        return series
    end

    return prefix .. photoTitle
end

--- Remove a recognized series prefix from an existing photo title.
--- Used when supplying current metadata to the LLM so a stale series prefix
--- is not echoed back into the generated title. Titles without the recognized
--- prefix — including titles carrying unrecognized prefixes — are returned
--- unchanged; series are never inferred from unknown prefixes.
---@param photoTitle string|nil Existing photo title
---@param seriesTitle string|nil Configured series title
---@param useSeries boolean Whether series composition is enabled
---@return string|nil title Title without the recognized prefix, or unchanged input
function formatter.stripSeriesPrefix(photoTitle, seriesTitle, useSeries)
    if not useSeries or photoTitle == nil then
        return photoTitle
    end

    local series = trim(seriesTitle)
    if series == "" then
        return photoTitle
    end

    local prefix = series .. formatter.SEPARATOR
    if photoTitle:sub(1, #prefix) ~= prefix then
        return photoTitle
    end

    return trim(photoTitle:sub(#prefix + 1))
end

return formatter