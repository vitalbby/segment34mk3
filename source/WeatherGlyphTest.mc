using Toybox.Test;
import Toybox.Lang;

(:test)
function weatherGlyphForCommonConditions(logger as Test.Logger) as Boolean {
    return WeatherGlyph.kind(0) == 1 && WeatherGlyph.kind(1) == 2
        && WeatherGlyph.kind(14) == 3 && WeatherGlyph.kind(48) == 4
        && WeatherGlyph.kind(null) == 0 && WeatherGlyph.kind(53) == 0;
}

(:test)
function weatherRowCentersIconAndTemperature(logger as Test.Logger) as Boolean {
    return WeatherGlyph.rowLeft(227, 32, 8, 62) == 176
        && WeatherGlyph.rowLeft(227, 0, 0, 62) == 196
        && WeatherGlyph.rowLeft(227, 32, 0, 0) == 211;
}

(:test)
function weatherRowUsesFullSpaceBetweenMoonAndDetails(logger as Test.Logger) as Boolean {
    var row = WeatherGlyph.rowBounds(100, 20, 165);
    return row[0] == 112 && row[1] == 162;
}

(:test)
function weatherIconFitsNarrowRows(logger as Test.Logger) as Boolean {
    return WeatherGlyph.fittedHeight(11, 30) == 11
        && WeatherGlyph.fittedHeight(30, 20) == 14
        && WeatherGlyph.fittedHeight(30, 10) == 0;
}

(:test)
function weatherWidthAccountsForRoundScreenEdge(logger as Test.Logger) as Boolean {
    var width = WeatherGlyph.safeRowWidth(454, 454, 104, 28, true);
    return width == 349 && WeatherGlyph.safeRowWidth(454, 454, 104, 28, false) == 442;
}

(:test)
function weatherGlyphStrokeScalesWithDisplay(logger as Test.Logger) as Boolean {
    return WeatherGlyph.strokeWidth(12) == 1
        && WeatherGlyph.strokeWidth(40) == 2
        && WeatherGlyph.strokeWidth(56) == 3;
}
