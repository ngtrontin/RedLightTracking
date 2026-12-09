function isOutside = isCompletelyOutside(bboxObj, redZone)
    xObj = bboxObj(1);
    yObj = bboxObj(2);
    wObj = bboxObj(3);
    hObj = bboxObj(4);

    xZone = redZone(1);
    yZone = redZone(2);
    wZone = redZone(3);
    hZone = redZone(4);

    isOutside = (xObj + wObj < xZone) || ...
                (xObj > xZone + wZone) || ...
                (yObj + hObj < yZone) || ...
                (yObj > yZone + hZone);
end