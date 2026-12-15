using Toybox.Graphics;
using Toybox.Math;
import Toybox.Lang;

module WeatherGlyph {
    const NONE = 0;
    const CLEAR = 1;
    const CLOUD = 2;
    const RAIN = 3;
    const SNOW = 4;
    const THUNDER = 5;
    const FOG = 6;
    const MIXED = 7;
    const MIN_HEIGHT = 11;

    // Indices match the Garmin conditions used by WeatherDisplayHelper.
    const KINDS = [1,2,2,3,4,2,5,7,6,6,7,3,5,0,3,3,4,4,7,7,2,7,1,1,3,3,3,3,5,6,6,3,5,6,7,6,3,6,6,6,1,5,5,4,7,3,4,7,4,7,7,7,2];
    const CLOUD_OUTLINE = [46,24, 49,22, 50,19, 49,15, 46,12, 41,11, 37,12, 35,7, 31,4, 26,3, 21,4, 17,7, 15,11, 10,11, 6,13, 4,17, 4,20, 6,23, 10,24];

    function kind(condition as Number?) as Number {
        if (condition == null || condition < 0 || condition >= KINDS.size()) { return NONE; }
        return KINDS[condition];
    }

    function rowLeft(center as Number, iconWidth as Number, gap as Number, textWidth as Number) as Number {
        return center - (iconWidth + gap + textWidth) / 2;
    }

    function safeRowWidth(width as Number, height as Number, y as Number, rowHeight as Number, round as Boolean) as Number {
        if(!round) { return width - 12; }
        var radius = height / 2;
        var dy = (y < radius ? radius - y : y - radius) + (rowHeight + 1) / 2;
        if(dy >= radius) { return 0; }
        return (width * Math.sqrt(1.0f - (dy * dy) / (radius * radius * 1.0f))).toNumber() - 12;
    }

    function fittedHeight(preferred as Number, available as Number) as Number {
        var fit = available * 40 / 54;
        if(fit > preferred) { fit = preferred; }
        return fit < MIN_HEIGHT ? 0 : fit;
    }

    function rowBounds(moonCenter as Number, moonHeight as Number, detailsTop as Number) as Array<Number> {
        return [moonCenter + (moonHeight + 1) / 2 + 2, detailsTop - 3];
    }

    function strokeWidth(h as Number) as Number {
        return (h < 25) ? 1 : (h + 10) / 20;
    }

    // Shared 54 x 40 drawing grid; short diagonals soften corners without losing the segmented style.
    function path(dc as Graphics.Dc, x as Number, y as Number, h as Number, points as Array<Number>) as Void {
        for (var i = 0; i < points.size() - 2; i += 2) {
            dc.drawLine(x + points[i]*h/40, y + points[i+1]*h/40, x + points[i+2]*h/40, y + points[i+3]*h/40);
        }
    }

    function flake(dc as Graphics.Dc, x as Number, y as Number, h as Number) as Void {
        path(dc,x,y,h,[0,0, 0,12]);
        path(dc,x,y,h,[-5,3, 5,9]);
        path(dc,x,y,h,[-5,9, 5,3]);
    }

    function draw(dc as Graphics.Dc, center as Number, y as Number, h as Number, icon as Number) as Void {
        if (icon == NONE || h < MIN_HEIGHT) { return; }
        var x = center - 27*h/40;
        dc.setPenWidth(strokeWidth(h));
        if (icon == CLEAR) {
            dc.drawCircle(center, y + h/2, 10*h/40);
            path(dc,x,y,h,[27,2, 27,6]);
            path(dc,x,y,h,[27,34, 27,38]);
            path(dc,x,y,h,[9,20, 13,20]);
            path(dc,x,y,h,[41,20, 45,20]);
            path(dc,x,y,h,[14,7, 17,10]);
            path(dc,x,y,h,[37,10, 40,7]);
            path(dc,x,y,h,[14,33, 17,30]);
            path(dc,x,y,h,[37,30, 40,33]);
        } else if (icon == FOG) {
            path(dc,x,y,h,[12,12, 33,12]);
            path(dc,x,y,h,[38,12, 45,12]);
            path(dc,x,y,h,[6,20, 15,20]);
            path(dc,x,y,h,[20,20, 49,20]);
            path(dc,x,y,h,[12,28, 37,28]);
        } else if (icon == CLOUD) {
            var cloudY = y + 6*h/40;
            path(dc,x,cloudY,h,CLOUD_OUTLINE);
            path(dc,x,cloudY,h,[10,24, 46,24]);
        } else {
            path(dc,x,y,h,CLOUD_OUTLINE);
            if (icon == THUNDER) {
                path(dc,x,y,h,[10,24, 20,24]);
                path(dc,x,y,h,[36,24, 46,24]);
                var bolt = [29,18, 36,18, 29,28, 34,28, 22,39, 25,30, 20,30];
                var points = [];
                for (var i = 0; i < bolt.size(); i += 2) {
                    points.add([x + bolt[i]*h/40, y + bolt[i+1]*h/40]);
                }
                dc.fillPolygon(points);
            } else {
                path(dc,x,y,h,[10,24, 46,24]);
                if (icon == SNOW || icon == MIXED) {
                    flake(dc,x + 17*h/40,y + 27*h/40,h);
                    if (icon == SNOW) { flake(dc,x + 36*h/40,y + 27*h/40,h); }
                }
                if (icon == RAIN || icon == MIXED) {
                    path(dc,x,y,h,[39,29, 34,37]);
                    if (icon == RAIN) {
                        path(dc,x,y,h,[17,29, 12,37]);
                        path(dc,x,y,h,[28,31, 23,39]);
                    }
                }
            }
        }
        dc.setPenWidth(1);
    }
}
