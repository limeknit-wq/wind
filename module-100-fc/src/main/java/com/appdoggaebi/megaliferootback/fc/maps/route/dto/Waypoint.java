package com.appdoggaebi.megaliferootback.fc.maps.route.dto;

public class Waypoint {
    /** 클라이언트가 식별용으로 부여한 id (UUID 등) */
    private String id;
    /** 표시명 (고객명, 메모 등) */
    private String name;
    private double lng;
    private double lat;

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public double getLng() { return lng; }
    public void setLng(double lng) { this.lng = lng; }

    public double getLat() { return lat; }
    public void setLat(double lat) { this.lat = lat; }
}
