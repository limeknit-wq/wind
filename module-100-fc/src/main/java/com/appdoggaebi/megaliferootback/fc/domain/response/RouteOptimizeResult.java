package com.appdoggaebi.megaliferootback.fc.domain.response;

import java.util.List;
import com.appdoggaebi.megaliferootback.fc.domain.dto.Coord;

public class RouteOptimizeResult {

    private int totalDistance;       // meter
    private int totalTime;            // second
    private List<Coord> points;       // 경로 폴리라인 좌표 (마지막 좌표 = 도착지)
    private List<OrderedWaypoint> orderedWaypoints;  // 최적화된 순서

    public int getTotalDistance() { return totalDistance; }
    public void setTotalDistance(int totalDistance) { this.totalDistance = totalDistance; }

    public int getTotalTime() { return totalTime; }
    public void setTotalTime(int totalTime) { this.totalTime = totalTime; }

    public List<Coord> getPoints() { return points; }
    public void setPoints(List<Coord> points) { this.points = points; }

    public List<OrderedWaypoint> getOrderedWaypoints() { return orderedWaypoints; }
    public void setOrderedWaypoints(List<OrderedWaypoint> orderedWaypoints) { this.orderedWaypoints = orderedWaypoints; }

    public static class OrderedWaypoint {
        private int orderIndex;   // 0 부터 (출발지 다음 첫 경유지가 0)
        private String id;
        private String name;
        private double lng;
        private double lat;

        public int getOrderIndex() { return orderIndex; }
        public void setOrderIndex(int orderIndex) { this.orderIndex = orderIndex; }

        public String getId() { return id; }
        public void setId(String id) { this.id = id; }

        public String getName() { return name; }
        public void setName(String name) { this.name = name; }

        public double getLng() { return lng; }
        public void setLng(double lng) { this.lng = lng; }

        public double getLat() { return lat; }
        public void setLat(double lat) { this.lat = lat; }
    }
}
