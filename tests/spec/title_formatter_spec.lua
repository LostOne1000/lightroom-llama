--- title_formatter_spec.lua — Unit tests for TitleFormatter.
--- Covers title composition, whitespace normalization, duplicate prefix
--- prevention, and recognized-prefix removal for LLM context.

local path = PLUGIN_PATH

describe("TitleFormatter", function()
    local TitleFormatter

    before_each(function()
        TitleFormatter = assert(loadfile(path .. "TitleFormatter.lua"))()
    end)

    ---------------------------------------------------------------
    -- normalize
    ---------------------------------------------------------------
    describe("normalize", function()
        it("trims leading and trailing whitespace", function()
            assert.are_same("Series", TitleFormatter.normalize("  Series  "))
        end)

        it("returns empty string for nil", function()
            assert.are_same("", TitleFormatter.normalize(nil))
        end)

        it("returns empty string for whitespace-only input", function()
            assert.are_same("", TitleFormatter.normalize("   "))
        end)

        it("leaves inner whitespace intact", function()
            assert.are_same("My Series", TitleFormatter.normalize(" My Series "))
        end)
    end)

    ---------------------------------------------------------------
    -- compose
    ---------------------------------------------------------------
    describe("compose", function()
        it("uses an em dash separator with surrounding spaces", function()
            assert.are_same(" — ", TitleFormatter.SEPARATOR)
            assert.are_same("Pedestrian Hours — A fleeting moment",
                TitleFormatter.compose("A fleeting moment", "Pedestrian Hours", true))
        end)

        it("returns the photo title unchanged when series disabled", function()
            assert.are_same("A fleeting moment",
                TitleFormatter.compose("A fleeting moment", "Pedestrian Hours", false))
        end)

        it("returns the photo title unchanged when series is empty", function()
            assert.are_same("A fleeting moment",
                TitleFormatter.compose("A fleeting moment", "", true))
        end)

        it("returns the photo title unchanged when series is whitespace-only", function()
            assert.are_same("A fleeting moment",
                TitleFormatter.compose("A fleeting moment", "   ", true))
        end)

        it("trims whitespace around the series title", function()
            assert.are_same("Pedestrian Hours — A fleeting moment",
                TitleFormatter.compose("A fleeting moment", "  Pedestrian Hours  ", true))
        end)

        it("passes nil photo title through as nil", function()
            assert.is_nil(TitleFormatter.compose(nil, "Pedestrian Hours", true))
            assert.is_nil(TitleFormatter.compose(nil, "Pedestrian Hours", false))
        end)

        it("does not duplicate a recognized series prefix", function()
            assert.are_same("Pedestrian Hours — A fleeting moment",
                TitleFormatter.compose("Pedestrian Hours — A fleeting moment",
                    "Pedestrian Hours", true))
        end)

        it("prepends in front of an unrecognized prefix", function()
            assert.are_same("Pedestrian Hours — Other — A fleeting moment",
                TitleFormatter.compose("Other — A fleeting moment",
                    "Pedestrian Hours", true))
        end)

        it("returns only the series title when the photo title is empty", function()
            assert.are_same("Pedestrian Hours",
                TitleFormatter.compose("", "Pedestrian Hours", true))
        end)

        it("returns only the series title when the photo title is whitespace", function()
            assert.are_same("Pedestrian Hours",
                TitleFormatter.compose("   ", "Pedestrian Hours", true))
        end)

        it("does not treat a different series prefix as a duplicate", function()
            assert.are_same("New Series — Old Series — Title",
                TitleFormatter.compose("Old Series — Title", "New Series", true))
        end)
    end)

    ---------------------------------------------------------------
    -- stripSeriesPrefix
    ---------------------------------------------------------------
    describe("stripSeriesPrefix", function()
        it("removes a recognized series prefix", function()
            assert.are_same("A fleeting moment",
                TitleFormatter.stripSeriesPrefix("Pedestrian Hours — A fleeting moment",
                    "Pedestrian Hours", true))
        end)

        it("returns the title unchanged when series disabled", function()
            assert.are_same("Pedestrian Hours — A fleeting moment",
                TitleFormatter.stripSeriesPrefix("Pedestrian Hours — A fleeting moment",
                    "Pedestrian Hours", false))
        end)

        it("returns the title unchanged when it lacks the prefix", function()
            assert.are_same("A fleeting moment",
                TitleFormatter.stripSeriesPrefix("A fleeting moment",
                    "Pedestrian Hours", true))
        end)

        it("preserves titles with unrecognized prefixes", function()
            assert.are_same("Other — A fleeting moment",
                TitleFormatter.stripSeriesPrefix("Other — A fleeting moment",
                    "Pedestrian Hours", true))
        end)

        it("returns the title unchanged when the series is empty", function()
            assert.are_same("Pedestrian Hours — A fleeting moment",
                TitleFormatter.stripSeriesPrefix("Pedestrian Hours — A fleeting moment",
                    "", true))
        end)

        it("passes nil through as nil", function()
            assert.is_nil(TitleFormatter.stripSeriesPrefix(nil, "Pedestrian Hours", true))
        end)

        it("trims whitespace left after prefix removal", function()
            assert.are_same("A fleeting moment",
                TitleFormatter.stripSeriesPrefix("Pedestrian Hours —  A fleeting moment ",
                    "Pedestrian Hours", true))
        end)

        it("only strips a prefix at the start of the title", function()
            assert.are_same("Trailer Pedestrian Hours — Title",
                TitleFormatter.stripSeriesPrefix("Trailer Pedestrian Hours — Title",
                    "Pedestrian Hours", true))
        end)
    end)

    ---------------------------------------------------------------
    -- Round-trip consistency
    ---------------------------------------------------------------
    describe("round trip", function()
        it("stripSeriesPrefix(compose(t)) returns the original title", function()
            local composed = TitleFormatter.compose("A fleeting moment", "Pedestrian Hours", true)
            assert.are_same("A fleeting moment",
                TitleFormatter.stripSeriesPrefix(composed, "Pedestrian Hours", true))
        end)

        it("compose is idempotent on an already-composed title", function()
            local once = TitleFormatter.compose("Title", "Series", true)
            local twice = TitleFormatter.compose(once, "Series", true)
            assert.are_same(once, twice)
        end)
    end)
end)