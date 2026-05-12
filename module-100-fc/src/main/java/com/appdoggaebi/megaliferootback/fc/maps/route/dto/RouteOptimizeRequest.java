package com.appdoggaebi.megaliferootback.fc.maps.route.dto;

import java.util.List;

public class RouteOptimizeRequest {

    /** 출발지 (필수) */
    private Coord start;
    /** 도착지 (선택, null 이면 start 와 동일 = 왕복) */
    private Coord end;
    /** 경유지 1~20개 */
    private List<Waypoint> waypoints;
    /** 경유지 일괄 체류시간(초). 미지정 시 0 */
    private Integer stopoverSeconds;

    public Coord getStart() { return start; }
    public void setStart(Coord start) { this.start = start; }

    public Coord getEnd() { return end; }
    public void setEnd(Coord end) { this.end = end; }

    public List<Waypoint> getWaypoints() { return waypoints; }
    public void setWaypoints(List<Waypoint> waypoints) { this.waypoints = waypoints; }

    public Integer getStopoverSeconds() { return stopoverSeconds; }
    public void setStopoverSeconds(Integer stopoverSeconds) { this.stopoverSeconds = stopoverSeconds; }
}
